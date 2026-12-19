# Entre Nós — como colocar no ar

1. **Segurança:** gere uma NOVA secret key no Supabase (Settings > API Keys) — a antiga foi exposta. O app usa apenas a publishable key.
2. **Banco:** Supabase > SQL Editor > cole `supabase/schema.sql` > Run.
3. **Cadastro (a função é opcional; sem ela o app usa o cadastro normal com "Confirm email" desligado):** Supabase > Edge Functions > Deploy a new function > nome `signup` > cole o conteúdo de `supabase/functions/signup/index.ts` > Deploy. Depois, nas configurações da função, DESLIGUE "Verify JWT" / "Enforce JWT verification". Em Authentication > Providers > Email deixe o provedor ligado e "Confirm email" desligado.
4. **Realtime:** o SQL já ativa; confira em Database > Replication se necessário.
5. **Hospedagem (HTTPS obrigatório):** suba todos os arquivos desta pasta (exceto `supabase/`) no Netlify, Vercel ou GitHub Pages.
6. Authentication > URL Configuration: coloque a URL do site em "Site URL".
7. Crie as duas contas: a primeira escolhe "Criar espaço" e a segunda usa o código de convite (aparece em Nós / Mais).
8. iPhone: Safari > Compartilhar > Adicionar à Tela de Início.

## Estrutura
- `index.html` — o app (já aponta para o seu projeto Supabase e chama a função `signup`)
- `manifest.json`, `sw.js`, `icon-*.png`, `apple-touch-icon.png` — PWA
- `supabase/schema.sql` — banco, RLS, storage, tempo real
- `supabase/functions/signup/index.ts` — cadastro sem e-mail
- `supabase/config.toml` — deixa a função sem verificação de JWT (deploy via CLI)

## Aba "Ela 🌸" (saúde feminina)
1. Supabase > SQL Editor > cole `supabase/migrations/002_ela.sql` > Run (depois do `schema.sql`; pode rodar mais de uma vez).
2. Troque o `index.html` na hospedagem. A aba "Ela" aparece no menu.
3. Ela escolhe "Quero acompanhar meu ciclo". Para conectar o companheiro: Ela > Compartilhar > marcar o que ele pode ver > Convidar.
4. Ele abre Ela > "Sou o companheiro" > Entenda seu amor > Aceitar convite. Ela confirma. Só então ele vê o que foi autorizado.
Privacidade: as tabelas `cycle_*` têm RLS (só a dona lê). O companheiro nunca acessa as tabelas: usa só a função `cycle_partner_view`.
Lembretes: aparecem dentro do app. Notificação push com o app fechado exige um serviço de push externo (não incluído).
