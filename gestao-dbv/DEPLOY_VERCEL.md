# Publicar o GESTÃO DBV com um link próprio

Este projeto está preparado para publicação na Vercel. A publicação ainda precisa ser autorizada na sua conta; este pacote, por si só, não cria um endereço público.

## Opção simples: endereço gratuito da Vercel

1. Crie uma conta em https://vercel.com/ (pode entrar com GitHub).
2. Envie esta pasta do projeto para um repositório GitHub.
3. Na Vercel, escolha **Add New → Project** e importe o repositório.
4. A Vercel normalmente identifica Vite automaticamente. Confirme:
   - Framework: Vite
   - Build command: `npm run build`
   - Output directory: `dist`
5. Clique em **Deploy**.
6. Depois da publicação, a Vercel fornecerá um endereço `*.vercel.app`. Em **Settings → Domains**, pode ajustar o subdomínio disponível.

## Usar um domínio comprado

Em **Settings → Domains**, adicione o domínio que comprou (por exemplo, `gestaodbv.org`). A Vercel mostrará os registos DNS que deve configurar no fornecedor do domínio.

## Antes de usar com dados reais

Esta versão continua a ser um protótipo: os registos ficam no navegador (`localStorage`), não há autenticação funcional nem sincronização entre utilizadores. Não introduza dados pessoais reais de menores até concluir a integração do Supabase, autenticação, permissões, políticas RLS, armazenamento seguro e revisão de privacidade. Os requisitos de exemplo precisam ser conferidos com os manuais oficiais.

## Configuração Supabase (etapa posterior)

Consulte `SUPABASE_SETUP.md`. Use apenas variáveis públicas `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY`/publishable no frontend. Nunca coloque a `service_role` no navegador nem no repositório.
