# 📚 Agenda Escolar Interativa

Sistema web de gestão escolar com três perfis de acesso — **administrador, professor e aluno** — cobrindo turmas, matérias, agenda de aulas, materiais, atividades com entrega e correção, lançamento de notas com pesos configuráveis e boletim.
🔗 **Demo online:** https://agenda-escolar-eight-rouge.vercel.app (logins de demonstração no fim desta página)

![Agenda semanal](docs/screenshots/agenda-semanal.jpg)

## ✨ Funcionalidades

**Administrador**
- Cadastro de usuários (alunos, professores, administradores), incluindo redefinição de senha.
- Gestão de turmas/séries e matérias; alocação de alunos nas turmas.
- Vínculo de professores às turmas e matérias que lecionam.

**Professor**
- Agenda semanal e criação de aulas, com materiais de apoio (upload de arquivos).
- Criação de atividades por aula, correção dos envios dos alunos com nota e comentário.
- Configuração do sistema de avaliação por unidade (ex.: prova 60% + trabalho 40%) e lançamento de notas.

**Aluno**
- Agenda da semana e materiais das aulas.
- Envio de atividades e acompanhamento das correções.
- Boletim com média ponderada por unidade e desempenho nas atividades.

**Para todos:** login com JWT, perfil e troca de senha, sessão mantida ao recarregar a página e atalhos de pesquisa de temas (Google Acadêmico, YouTube, PDFs).

| Boletim do aluno | Vínculos professor × turma (admin) |
|---|---|
| ![Boletim](docs/screenshots/boletim.jpg) | ![Admin](docs/screenshots/admin-vinculos.jpg) |

## 🛠️ Tecnologias

| Camada | Stack |
|---|---|
| Frontend | React 18, TypeScript, Vite, Tailwind CSS, shadcn/ui (Radix) |
| Backend | Node.js, Express (ESM), JWT, bcrypt |
| Banco de dados | PostgreSQL (Neon) — 14 tabelas e tipos enumerados |
| Arquivos | Vercel Blob (upload de materiais) |

## 🔐 Segurança e permissões

- Senhas com hash bcrypt; rotas protegidas por token JWT.
- Middlewares de papel (`isAdmin`, `isProfessor`) em todas as rotas de escrita: aluno não cria aulas, professor não altera vínculos, etc.
- Não existe cadastro público: contas são criadas pelo administrador.

## 📂 Estrutura

```
├── backend/
│   ├── routes/            # auth, users, turmas, materias, vinculos, aulas, atividades,
│   │                      # materiais, configuracoes, notas, boletim, desempenho, upload
│   ├── authMiddleware.js  # verificação do token e dos papéis
│   ├── db.js              # conexão com o PostgreSQL
│   └── index.js           # servidor Express (exporta o app para a Vercel)
├── database/
│   ├── schema.sql         # criação das tabelas e tipos
│   └── seed_demo.sql      # dados de demonstração (opcional)
├── src/
│   ├── components/        # telas por perfil
│   ├── contexts/          # autenticação (sessão)
│   └── lib/, types/
└── docs/
```

## 🚀 Como rodar localmente

**Pré-requisitos:** Node.js 18+ e um banco PostgreSQL (local ou gratuito no [Neon](https://neon.tech)).

1. **Banco** — rode os scripts no seu banco:
   ```bash
   psql "$POSTGRES_URL" -f database/schema.sql
   psql "$POSTGRES_URL" -f database/seed_demo.sql   # opcional: dados de exemplo
   ```
   (Também é possível colar o conteúdo dos arquivos no SQL Editor do Neon.)

2. **Backend** (porta 5000):
   ```bash
   cd backend
   cp .env.example .env   # preencha POSTGRES_URL e JWT_SECRET
   npm install
   npm run dev
   ```

3. **Frontend** (porta 3001), em outro terminal na raiz:
   ```bash
   npm install
   npm run dev
   ```
   O Vite redireciona as chamadas `/api` para `http://localhost:5000`.

### Variáveis do backend (`backend/.env`)

| Variável | Descrição |
|---|---|
| `POSTGRES_URL` | String de conexão do PostgreSQL |
| `JWT_SECRET` | Chave longa e aleatória para assinar os tokens |
| `BLOB_READ_WRITE_TOKEN` | Token do Vercel Blob (necessário só para upload de materiais) |
| `PORT` | Porta da API (padrão 5000) |

### 👤 Usuários de demonstração

Criados pelo `seed_demo.sql` — senha de todos: `senha123` (selecione o tipo de usuário na tela de login)

| E-mail | Perfil |
|---|---|
| `admin@agenda.demo` | Administrador |
| `professor@agenda.demo` | Professor |
| `aluno@agenda.demo` | Aluno |

> 🔒 **Modo demonstração:** as contas de demo podem navegar e cadastrar, mas não conseguem excluir registros nem alterar usuários/senhas — assim a demo pública não pode ser apagada.

## ☁️ Deploy (Vercel)

O `vercel.json` publica o frontend (pasta `build/`) e a API (`backend/index.js`) no mesmo domínio. Configure `POSTGRES_URL`, `JWT_SECRET` e `BLOB_READ_WRITE_TOKEN` nas variáveis de ambiente do projeto na Vercel.

## 👤 Autor

Desenvolvido por [KerllonVt](https://github.com/KerllonVt) — projeto acadêmico de Análise e Desenvolvimento de Sistemas.
