# GESTÃO DBV

Aplicação web React + TypeScript + Vite para gestão de unidades e classes do Clube de Desbravadores.

## Executar localmente
1. Instale Node.js 20 ou superior.
2. Execute `npm install`.
3. Execute `npm run dev`.

## Publicar com link próprio
Consulte `DEPLOY_VERCEL.md` para publicar gratuitamente na Vercel e receber um endereço `*.vercel.app`, ou ligar um domínio comprado.

## Funcionalidades do protótipo
- Painel com indicadores.
- Cadastro e remoção de desbravadores e unidades.
- Biblioteca editável de requisitos por classe.
- Marcação demonstrativa de requisitos aprovados.
- Pesquisa de membros e exportação CSV.
- Persistência local via `localStorage`.
- Interface responsiva e manifesto para instalação como app web.

## Limitações importantes
Os dados ficam apenas no navegador e não são sincronizados entre utilizadores. Autenticação, perfis e permissões ainda não estão ligados ao Supabase. Não introduza dados pessoais reais de menores nesta versão. Os requisitos exibidos são exemplos ilustrativos, não requisitos oficiais. Consulte `SUPABASE_SETUP.md` para a próxima etapa de backend.
