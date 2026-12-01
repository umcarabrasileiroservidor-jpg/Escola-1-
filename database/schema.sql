-- Schema do banco da Agenda Escolar Interativa (PostgreSQL)
-- Gerado a partir do banco em uso. Rode este arquivo em um banco vazio.

-- Tipos enumerados
DO $$ BEGIN CREATE TYPE tipo_aula AS ENUM ('teórica', 'prática', 'atividade'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE tipo_avaliacao_enum AS ENUM ('prova', 'teste', 'trabalho', 'atividade', 'caderno', 'outro'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE tipo_material AS ENUM ('pdf', 'vídeo', 'texto', 'link'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE tipo_turno AS ENUM ('Matutino', 'Vespertino', 'Noturno'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE tipo_usuario AS ENUM ('aluno', 'professor', 'admin'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS turmas (
  id_turma SERIAL NOT NULL,
  nome_turma VARCHAR(50) NOT NULL,
  serie VARCHAR(100) NOT NULL,
  ano VARCHAR(10) NOT NULL,
  turno tipo_turno NOT NULL,
  CONSTRAINT turmas_pkey PRIMARY KEY (id_turma)
);

CREATE TABLE IF NOT EXISTS usuarios (
  id_usuario SERIAL NOT NULL,
  nome_completo VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  senha VARCHAR(255) NOT NULL,
  tipo_usuario tipo_usuario NOT NULL,
  id_turma INTEGER,
  data_cadastro TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT usuarios_email_key UNIQUE (email),
  CONSTRAINT usuarios_pkey PRIMARY KEY (id_usuario),
  CONSTRAINT usuarios_id_turma_fkey FOREIGN KEY (id_turma) REFERENCES turmas(id_turma) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS conquista (
  id_conquista SERIAL NOT NULL,
  nome VARCHAR(100) NOT NULL,
  descricao VARCHAR(255) NOT NULL,
  pontos_necessarios INTEGER NOT NULL,
  icone VARCHAR(50),
  CONSTRAINT conquista_pkey PRIMARY KEY (id_conquista)
);

CREATE TABLE IF NOT EXISTS aluno_conquista (
  id_aluno INTEGER NOT NULL,
  id_conquista INTEGER NOT NULL,
  data_conquista TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT aluno_conquista_pkey PRIMARY KEY (id_aluno, id_conquista),
  CONSTRAINT aluno_conquista_id_aluno_fkey FOREIGN KEY (id_aluno) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
  CONSTRAINT aluno_conquista_id_conquista_fkey FOREIGN KEY (id_conquista) REFERENCES conquista(id_conquista) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS materias (
  id_materia SERIAL NOT NULL,
  nome_materia VARCHAR(100) NOT NULL,
  CONSTRAINT materias_pkey PRIMARY KEY (id_materia)
);

CREATE TABLE IF NOT EXISTS aulas (
  id_aula SERIAL NOT NULL,
  id_turma INTEGER NOT NULL,
  id_professor INTEGER NOT NULL,
  id_materia INTEGER NOT NULL,
  data DATE NOT NULL,
  hora TIME WITHOUT TIME ZONE NOT NULL,
  assunto TEXT NOT NULL,
  CONSTRAINT aulas_pkey PRIMARY KEY (id_aula),
  CONSTRAINT aulas_id_materia_fkey FOREIGN KEY (id_materia) REFERENCES materias(id_materia) ON DELETE CASCADE,
  CONSTRAINT aulas_id_professor_fkey FOREIGN KEY (id_professor) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
  CONSTRAINT aulas_id_turma_fkey FOREIGN KEY (id_turma) REFERENCES turmas(id_turma) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS atividades (
  id_atividade SERIAL NOT NULL,
  id_aula INTEGER,
  descricao TEXT NOT NULL,
  data_entrega TIMESTAMPTZ NOT NULL,
  valor_pontos INTEGER DEFAULT 100 NOT NULL,
  permite_reenvio BOOLEAN DEFAULT true,
  data_limite_acesso TIMESTAMPTZ,
  unidade INTEGER,
  id_turma INTEGER,
  CONSTRAINT atividades_pkey PRIMARY KEY (id_atividade),
  CONSTRAINT atividades_id_aula_fkey FOREIGN KEY (id_aula) REFERENCES aulas(id_aula) ON DELETE CASCADE,
  CONSTRAINT atividades_id_turma_fkey FOREIGN KEY (id_turma) REFERENCES turmas(id_turma)
);

CREATE TABLE IF NOT EXISTS configuracao_avaliacao (
  id_config SERIAL NOT NULL,
  id_professor INTEGER NOT NULL,
  id_turma INTEGER NOT NULL,
  id_materia INTEGER NOT NULL,
  unidade INTEGER NOT NULL,
  tipo_avaliacao tipo_avaliacao_enum NOT NULL,
  peso INTEGER NOT NULL,
  ativo BOOLEAN DEFAULT true,
  CONSTRAINT configuracao_avaliacao_pkey PRIMARY KEY (id_config),
  CONSTRAINT configuracao_avaliacao_id_materia_fkey FOREIGN KEY (id_materia) REFERENCES materias(id_materia) ON DELETE CASCADE,
  CONSTRAINT configuracao_avaliacao_id_professor_fkey FOREIGN KEY (id_professor) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
  CONSTRAINT configuracao_avaliacao_id_turma_fkey FOREIGN KEY (id_turma) REFERENCES turmas(id_turma) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS envios_atividades (
  id_envio SERIAL NOT NULL,
  id_atividade INTEGER NOT NULL,
  id_aluno INTEGER NOT NULL,
  arquivo_enviado TEXT,
  data_envio TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  data_atualizacao TIMESTAMPTZ,
  nota NUMERIC(5,2),
  comentario_professor TEXT,
  resposta TEXT,
  CONSTRAINT envios_atividades_pkey PRIMARY KEY (id_envio),
  CONSTRAINT envios_atividades_id_aluno_fkey FOREIGN KEY (id_aluno) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
  CONSTRAINT envios_atividades_id_atividade_fkey FOREIGN KEY (id_atividade) REFERENCES atividades(id_atividade) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS envio_anexo (
  id_anexo SERIAL NOT NULL,
  id_envio INTEGER NOT NULL,
  caminho_arquivo VARCHAR(255) NOT NULL,
  tipo_arquivo VARCHAR(100),
  data_upload TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT envio_anexo_pkey PRIMARY KEY (id_anexo),
  CONSTRAINT envio_anexo_id_envio_fkey FOREIGN KEY (id_envio) REFERENCES envios_atividades(id_envio) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS materiais (
  id_material SERIAL NOT NULL,
  id_aula INTEGER NOT NULL,
  tipo_material tipo_material NOT NULL,
  caminho_arquivo TEXT NOT NULL,
  descricao TEXT,
  CONSTRAINT materiais_pkey PRIMARY KEY (id_material),
  CONSTRAINT materiais_id_aula_fkey FOREIGN KEY (id_aula) REFERENCES aulas(id_aula) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS notas_avaliacao (
  id_nota SERIAL NOT NULL,
  id_aluno INTEGER NOT NULL,
  id_professor INTEGER NOT NULL,
  id_turma INTEGER NOT NULL,
  id_materia INTEGER NOT NULL,
  unidade INTEGER NOT NULL,
  tipo_avaliacao tipo_avaliacao_enum NOT NULL,
  nota NUMERIC(4,2) NOT NULL,
  data_lancamento DATE NOT NULL,
  observacao TEXT,
  CONSTRAINT nota_unica_por_aluno_materia_unidade_tipo UNIQUE (id_aluno, id_turma, id_materia, unidade, tipo_avaliacao),
  CONSTRAINT notas_avaliacao_pkey PRIMARY KEY (id_nota),
  CONSTRAINT notas_avaliacao_id_aluno_fkey FOREIGN KEY (id_aluno) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
  CONSTRAINT notas_avaliacao_id_materia_fkey FOREIGN KEY (id_materia) REFERENCES materias(id_materia) ON DELETE CASCADE,
  CONSTRAINT notas_avaliacao_id_professor_fkey FOREIGN KEY (id_professor) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
  CONSTRAINT notas_avaliacao_id_turma_fkey FOREIGN KEY (id_turma) REFERENCES turmas(id_turma) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS pontuacao (
  id_pontuacao SERIAL NOT NULL,
  id_aluno INTEGER NOT NULL,
  pontos_totais INTEGER DEFAULT 0,
  medalhas INTEGER DEFAULT 0,
  nivel INTEGER DEFAULT 1,
  CONSTRAINT pontuacao_id_aluno_key UNIQUE (id_aluno),
  CONSTRAINT pontuacao_pkey PRIMARY KEY (id_pontuacao),
  CONSTRAINT pontuacao_id_aluno_fkey FOREIGN KEY (id_aluno) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS professores_turmas_materias (
  id_ptm SERIAL NOT NULL,
  id_professor INTEGER NOT NULL,
  id_turma INTEGER NOT NULL,
  id_materia INTEGER NOT NULL,
  CONSTRAINT professores_turmas_materias_id_professor_id_turma_id_materi_key UNIQUE (id_professor, id_turma, id_materia),
  CONSTRAINT professores_turmas_materias_pkey PRIMARY KEY (id_ptm),
  CONSTRAINT professores_turmas_materias_id_materia_fkey FOREIGN KEY (id_materia) REFERENCES materias(id_materia) ON DELETE CASCADE,
  CONSTRAINT professores_turmas_materias_id_professor_fkey FOREIGN KEY (id_professor) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
  CONSTRAINT professores_turmas_materias_id_turma_fkey FOREIGN KEY (id_turma) REFERENCES turmas(id_turma) ON DELETE CASCADE
);

