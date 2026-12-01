-- ============================================================
-- DADOS DE DEMONSTRAÇÃO (opcional) — rode depois do schema.sql
-- Pode ser executado mais de uma vez sem duplicar dados.
-- Logins (senha de todos: senha123):
--   admin@agenda.demo      -> admin
--   professor@agenda.demo  -> professor
--   aluno@agenda.demo      -> aluno
-- Troque as senhas antes de usar em produção.
-- ============================================================

-- Turma e matérias
INSERT INTO turmas (nome_turma, serie, ano, turno)
SELECT '9º A', '9º Ano', '2026', 'Matutino'
WHERE NOT EXISTS (SELECT 1 FROM turmas WHERE nome_turma = '9º A' AND ano = '2026');

INSERT INTO materias (nome_materia)
SELECT m FROM (VALUES ('Matemática'), ('Português'), ('Ciências')) v(m)
WHERE NOT EXISTS (SELECT 1 FROM materias WHERE nome_materia = v.m);

-- Usuários
INSERT INTO usuarios (nome_completo, email, senha, tipo_usuario, id_turma) VALUES
  ('Administrador Demo', 'admin@agenda.demo',     '$2a$10$UqY9RgBaw5Dw4eQZdylsA.DW5Ulsi6IwKp21.xeV97RnczYbeV/xq', 'admin',     NULL),
  ('Helena Duarte', 'professor@agenda.demo', '$2a$10$UqY9RgBaw5Dw4eQZdylsA.DW5Ulsi6IwKp21.xeV97RnczYbeV/xq', 'professor', NULL),
  ('Lucas Andrade',       'aluno@agenda.demo',     '$2a$10$UqY9RgBaw5Dw4eQZdylsA.DW5Ulsi6IwKp21.xeV97RnczYbeV/xq', 'aluno',
     (SELECT id_turma FROM turmas WHERE nome_turma = '9º A' AND ano = '2026' LIMIT 1))
ON CONFLICT (email) DO NOTHING;

-- Professora vinculada à turma em Matemática e Ciências
INSERT INTO professores_turmas_materias (id_professor, id_turma, id_materia)
SELECT p.id_usuario, t.id_turma, m.id_materia
FROM usuarios p, turmas t, materias m
WHERE p.email = 'professor@agenda.demo' AND t.nome_turma = '9º A' AND t.ano = '2026'
  AND m.nome_materia IN ('Matemática', 'Ciências')
ON CONFLICT DO NOTHING;

-- Aulas da semana
INSERT INTO aulas (id_turma, id_professor, id_materia, data, hora, assunto)
SELECT t.id_turma, p.id_usuario, m.id_materia, CURRENT_DATE + v.dias, v.hora::time, v.assunto
FROM (VALUES (0, '08:00', 'Matemática', 'Equações do 2º grau'),
             (1, '10:00', 'Ciências',   'Sistema solar'),
             (2, '08:00', 'Matemática', 'Fórmula de Bhaskara')) v(dias, hora, materia, assunto)
JOIN materias m ON m.nome_materia = v.materia
CROSS JOIN (SELECT id_turma FROM turmas WHERE nome_turma = '9º A' AND ano = '2026' LIMIT 1) t
CROSS JOIN (SELECT id_usuario FROM usuarios WHERE email = 'professor@agenda.demo') p
WHERE NOT EXISTS (SELECT 1 FROM aulas a WHERE a.assunto = v.assunto AND a.id_turma = t.id_turma);

-- Atividade da aula de Matemática
INSERT INTO atividades (id_aula, descricao, data_entrega, valor_pontos, permite_reenvio, unidade, id_turma)
SELECT a.id_aula, 'Lista de exercícios: equações do 2º grau', CURRENT_DATE + 7, 100, true, 1, a.id_turma
FROM aulas a WHERE a.assunto = 'Equações do 2º grau'
  AND NOT EXISTS (SELECT 1 FROM atividades x WHERE x.id_aula = a.id_aula);

-- Configuração de avaliação (unidade 1 de Matemática)
INSERT INTO configuracao_avaliacao (id_professor, id_turma, id_materia, unidade, tipo_avaliacao, peso)
SELECT p.id_usuario, t.id_turma, m.id_materia, 1, v.tipo::tipo_avaliacao_enum, v.peso
FROM (VALUES ('prova', 60), ('trabalho', 40)) v(tipo, peso)
CROSS JOIN (SELECT id_usuario FROM usuarios WHERE email = 'professor@agenda.demo') p
CROSS JOIN (SELECT id_turma FROM turmas WHERE nome_turma = '9º A' AND ano = '2026' LIMIT 1) t
CROSS JOIN (SELECT id_materia FROM materias WHERE nome_materia = 'Matemática') m
WHERE NOT EXISTS (SELECT 1 FROM configuracao_avaliacao c WHERE c.id_professor = p.id_usuario
                  AND c.id_turma = t.id_turma AND c.id_materia = m.id_materia AND c.unidade = 1 AND c.tipo_avaliacao = v.tipo::tipo_avaliacao_enum);

-- Notas da 1ª unidade de Matemática (prova e trabalho)
INSERT INTO notas_avaliacao (id_aluno, id_professor, id_turma, id_materia, unidade, tipo_avaliacao, nota, data_lancamento)
SELECT a.id_usuario, p.id_usuario, a.id_turma, m.id_materia, 1, v.tipo::tipo_avaliacao_enum, v.nota, CURRENT_DATE
FROM (VALUES ('prova', 8.5), ('trabalho', 9.0)) v(tipo, nota)
CROSS JOIN (SELECT id_usuario, id_turma FROM usuarios WHERE email = 'aluno@agenda.demo') a
CROSS JOIN (SELECT id_usuario FROM usuarios WHERE email = 'professor@agenda.demo') p
CROSS JOIN (SELECT id_materia FROM materias WHERE nome_materia = 'Matemática') m
ON CONFLICT (id_aluno, id_turma, id_materia, unidade, tipo_avaliacao) DO NOTHING;
