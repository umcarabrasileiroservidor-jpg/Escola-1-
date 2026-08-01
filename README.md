# 📚 Agenda Escolar Interativa

Sistema web para gestão escolar: turmas, matérias, aulas, notas/boletim, materiais de apoio, atividades e acompanhamento de desempenho, com autenticação e diferentes vínculos de usuário (professores, alunos, etc.).

## 🛠️ Stack

- **Frontend**: React + TypeScript + Vite, Tailwind CSS, componentes shadcn/ui
- **Backend**: Node.js + Express (ESM)
- **Banco de dados**: PostgreSQL (Neon)
- **Autenticação**: JWT + bcrypt
- **Armazenamento de arquivos**: Vercel Blob (upload de materiais)

## 📂 Estrutura

```
├── backend/
│   ├── routes/         # Rotas da API: auth, turmas, materias, aulas, notas,
│   │                   #   boletim, atividades, materiais, desempenho, uploads...
│   ├── db.js           # Conexão com o Postgres
│   ├── authMiddleware.js
│   └── index.js        # Ponto de entrada do servidor Express
├── src/
│   ├── components/     # Telas e componentes de UI
│   ├── contexts/       # Contextos React (ex: autenticação)
│   ├── lib/
│   └── types/
└── vite.config.ts
```

## 🚀 Como rodar localmente

### Backend

```bash
cd backend
npm install
cp .env.example .env   # preencha com suas próprias credenciais
npm run dev
```

Variáveis necessárias no `.env` do backend:
- `POSTGRES_URL` — string de conexão de um banco Postgres (ex: [Neon](https://neon.tech))
- `JWT_SECRET` — string secreta forte, gerada por você
- `BLOB_READ_WRITE_TOKEN` — token de um [Vercel Blob Store](https://vercel.com/docs/storage/vercel-blob) (opcional, usado no upload de materiais)
- `PORT` — porta do servidor (padrão 5000)

### Frontend

Na raiz do projeto:

```bash
npm install
npm run dev
```

O Vite já está configurado para redirecionar chamadas `/api` para `http://localhost:5000` (onde o backend roda por padrão).
