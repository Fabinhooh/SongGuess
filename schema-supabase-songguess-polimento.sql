-- SongGuess v3.2 — POLIMENTO: admin da casa + histórico/ranking
-- Mesmo projeto Supabase do EMOHOUSE. Rode no painel do Supabase ->
-- SQL Editor -> New query -> colar tudo -> Run. Pode rodar de novo
-- sem apagar nada: tudo aqui é idempotente.
--
-- O que este SQL ativa:
-- 1) Admin da casa excluir pacote compartilhado: cria a lista
--    songguess_admins e semeia com os membros ATUAIS da casa
--    (Fábio e Bruna — e quem mais já for membro hoje). Quem entrar
--    depois por convite NÃO vira admin sozinho. Para tirar alguém
--    da lista, apague a linha dele em songguess_admins pelo painel
--    (Table Editor). A política de exclusão de pacotes passa a ser:
--    quem importou OU admin da casa.
-- 2) Histórico e ranking sincronizados: tabela songguess_historico
--    (partidas single e multiplayer, com jogadores/acertos/pontos/
--    vencedor). Só membros da casa leem e gravam.
--
-- Sem rodar este SQL, o jogo degrada com carinho: excluir pacote da
-- casa continua só para quem importou e o histórico fica só no
-- aparelho. Nada quebra.

-- ---------------------------------------------------------------------
-- Admins da casa no SongGuess
-- ---------------------------------------------------------------------
create table if not exists public.songguess_admins (
  casa_id uuid not null references public.house_state(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  criado_em timestamptz not null default now(),
  primary key (casa_id, user_id)
);

-- Semeia com os membros atuais da casa (Fábio e Bruna hoje).
insert into public.songguess_admins (casa_id, user_id)
select house_id, user_id from public.house_members
on conflict (casa_id, user_id) do nothing;

alter table public.songguess_admins enable row level security;
grant select on public.songguess_admins to authenticated;

-- Membros da casa podem VER quem é admin (o jogo usa para liberar o
-- botão). Inserir/apagar admin só pelo painel/SQL, nunca pelo app.
drop policy if exists "songguess membros veem admins" on public.songguess_admins;
create policy "songguess membros veem admins"
on public.songguess_admins for select
using (exists (select 1 from public.house_members m
               where m.house_id = songguess_admins.casa_id
                 and m.user_id = auth.uid()));

-- Excluir pacote compartilhado: quem importou OU admin da casa.
drop policy if exists "songguess importador exclui pacote" on public.songguess_pacotes;
create policy "songguess importador exclui pacote"
on public.songguess_pacotes for delete
using (exists (select 1 from public.house_members m
               where m.house_id = songguess_pacotes.casa_id
                 and m.user_id = auth.uid())
       and (importado_por = auth.uid()
            or exists (select 1 from public.songguess_admins a
                       where a.casa_id = songguess_pacotes.casa_id
                         and a.user_id = auth.uid())));

-- ---------------------------------------------------------------------
-- Histórico de partidas (single e multiplayer) da casa
-- id é o id da partida gerado no cliente (o mesmo em todos os
-- aparelhos de um multiplayer), então sincronizar não duplica.
-- ---------------------------------------------------------------------
create table if not exists public.songguess_historico (
  casa_id uuid not null references public.house_state(id) on delete cascade,
  id text not null,
  em timestamptz not null default now(),
  modo text not null default 'single',
  rodadas int not null default 0,
  jogadores jsonb not null default '[]'::jsonb,
  vencedor text,
  criado_por uuid references auth.users(id) on delete set null,
  primary key (casa_id, id)
);

create index if not exists songguess_historico_casa_em_idx
  on public.songguess_historico (casa_id, em desc);

alter table public.songguess_historico enable row level security;
grant select, insert, update, delete
  on public.songguess_historico to authenticated;

drop policy if exists "songguess membros gerenciam historico" on public.songguess_historico;
create policy "songguess membros gerenciam historico"
on public.songguess_historico for all
using (exists (select 1 from public.house_members m
               where m.house_id = songguess_historico.casa_id
                 and m.user_id = auth.uid()))
with check (exists (select 1 from public.house_members m
                    where m.house_id = songguess_historico.casa_id
                      and m.user_id = auth.uid()));
