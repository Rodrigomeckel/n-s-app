-- Entre Nós · aba Ela · migração 004 (diário inteligente, mapa corporal, dúvidas para a consulta)
-- Rode no SQL Editor do Supabase, depois de 002_ela.sql e 003_ela_v2.sql. É seguro rodar mais de uma vez.
-- Nada aqui altera cycle_partner_view, cycle_shares nem as regras de compartilhamento:
-- as novas tabelas são privadas (só a dona lê e escreve) e o companheiro nunca as acessa.

-- 1) Novos campos do diário: intensidade das cólicas e nível de estresse (1 a 5)
alter table public.cycle_logs add column if not exists cramp  smallint check (cramp  between 1 and 5);
alter table public.cycle_logs add column if not exists stress smallint check (stress between 1 and 5);

-- 2) Mapa corporal: desconfortos por região
create table if not exists public.cycle_body (
  id         uuid primary key default gen_random_uuid(),
  owner      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  day        date not null,
  region     text not null check (region in ('cabeca','seios','abd_sup','abd_inf','pelvica','lombar','pernas')),
  kind       text not null check (char_length(kind) between 1 and 40),
  intensity  smallint not null check (intensity between 1 and 10),
  duration   text check (duration is null or char_length(duration) <= 60),
  notes      text check (notes is null or char_length(notes) <= 500),
  created_at timestamptz not null default now()
);
create index if not exists cycle_body_owner_day on public.cycle_body (owner, day);

-- 3) Dúvidas para levar ao ginecologista
create table if not exists public.cycle_questions (
  id         uuid primary key default gen_random_uuid(),
  owner      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  text       text not null check (char_length(text) between 1 and 500),
  done       boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists cycle_questions_owner on public.cycle_questions (owner, created_at);

-- 4) Acesso: somente a dona dos dados
alter table public.cycle_body      enable row level security;
alter table public.cycle_questions enable row level security;

drop policy if exists cycle_body_own on public.cycle_body;
create policy cycle_body_own on public.cycle_body
  for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());

drop policy if exists cycle_questions_own on public.cycle_questions;
create policy cycle_questions_own on public.cycle_questions
  for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());

grant select, insert, update, delete on public.cycle_body      to authenticated;
grant select, insert, update, delete on public.cycle_questions to authenticated;
-- Lembretes personalizados, interesses da biblioteca e marcos ficam em cycle_settings.remind (jsonb, já existente).
