# GESTÃO DBV — preparação para Supabase

## O que esta atualização acrescenta
- SDK oficial `@supabase/supabase-js`.
- Cliente Supabase em `src/lib/supabase.ts`.
- Modelo SQL inicial em `supabase/schema.sql`.
- Estrutura de tabelas para clubes, perfis, unidades, desbravadores, classes, requisitos, progresso, evidências, especialidades, presenças, atividades e auditoria.
- Políticas RLS iniciais e catálogo das 12 classes.

## Ligar o Supabase
1. Crie um projeto em https://supabase.com/.
2. No painel do projeto, abra SQL Editor e execute `supabase/schema.sql`.
3. Em Project Settings > API, copie o Project URL e a chave publishable (ou anon, se o projeto ainda usar essa designação).
4. Copie `.env.example` para `.env` e preencha:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
5. Execute `npm install` e `npm run dev`.

Nunca coloque a `service_role` key no frontend, no Git ou em mensagens. Apenas a chave publicável/anon pode ser usada no cliente, protegida por RLS.

## Importante antes de usar com menores
Este SQL é uma base inicial para revisão e testes, não uma auditoria de segurança concluída. Teste cada papel com contas separadas; refine as políticas para que desbravadores só vejam os próprios registos; configure Storage privado com políticas específicas; defina consentimento dos encarregados, retenção, backups e processo de recuperação. Não insira dados reais de menores até concluir esses passos.

## Estado de implementação
O protótipo de interface original continua disponível. Esta atualização prepara o projeto e a base de dados para Supabase, mas não afirma que todos os formulários do protótipo já estejam ligados ao banco remoto. A próxima etapa de desenvolvimento é ligar autenticação, carregamento e gravação de unidades, membros e progresso, removendo gradualmente a persistência local.
