-- SongGuess — Supabase PARTE 1: login da casa + biblioteca sincronizada
-- Mesmo projeto Supabase do EMOHOUSE: mesmos usuários, mesma casa
-- (public.house_state / public.house_members). Este arquivo cria só as
-- gavetas do SongGuess; nada do EMOHOUSE é alterado.
--
-- Como rodar: painel do Supabase -> SQL Editor -> colar tudo -> Run.
-- Pode rodar de novo sem apagar nada: tudo aqui é idempotente.
--
-- O que fica compartilhado: pacotes, músicas e vínculos da biblioteca.
-- O que NÃO sobe: veto, marca de link com problema, perfil, conquistas
-- e configurações — isso continua local em cada aparelho.
-- Ativar/desativar pacote é preferência de cada usuário
-- (songguess_pacote_preferencias), não mexe no jogo dos outros.
-- Excluir pacote compartilhado: nesta parte, só quem importou
-- (importado_por = auth.uid()). Admin da casa poder excluir fica para
-- uma parte futura, quando houver papel de admin nas tabelas da casa.

-- ---------------------------------------------------------------------
-- Pacotes (DLC) da biblioteca compartilhada
-- id é o id estável do pacote no cliente (ex.: "emocore-2000").
-- ---------------------------------------------------------------------
create table if not exists public.songguess_pacotes (
  casa_id uuid not null references public.house_state(id) on delete cascade,
  id text not null,
  nome text not null,
  descricao text not null default '',
  autor text not null default '',
  versao text not null default '1',
  capa text not null default '',
  origem text not null default 'importado',
  importado_por uuid references auth.users(id) on delete set null,
  importado_em timestamptz,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  primary key (casa_id, id)
);

-- ---------------------------------------------------------------------
-- Músicas da biblioteca compartilhada (uma cópia por casa:
-- a unique em chave_duplicada impede duplicar o mesmo vídeo/música).
-- ---------------------------------------------------------------------
create table if not exists public.songguess_musicas (
  casa_id uuid not null references public.house_state(id) on delete cascade,
  id text not null,
  titulo text not null,
  artista text not null,
  genero text not null default 'Mix',
  ano int,
  idioma text not null default '',
  tags text[] not null default '{}',
  provedor text not null default 'youtube',
  audio_url text not null,
  inicio_segundos int not null default 0,
  imagem_capa text not null default '',
  opcoes_erradas text[] not null default '{}',
  chave_duplicada text not null,
  criado_por uuid references auth.users(id) on delete set null,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  primary key (casa_id, id),
  unique (casa_id, chave_duplicada)
);

-- ---------------------------------------------------------------------
-- Vínculos música <-> pacote (a mesma música pode estar em vários).
-- ---------------------------------------------------------------------
create table if not exists public.songguess_pacote_musicas (
  casa_id uuid not null references public.house_state(id) on delete cascade,
  pacote_id text not null,
  musica_id text not null,
  primary key (casa_id, pacote_id, musica_id),
  foreign key (casa_id, pacote_id)
    references public.songguess_pacotes(casa_id, id) on delete cascade,
  foreign key (casa_id, musica_id)
    references public.songguess_musicas(casa_id, id) on delete cascade
);

-- ---------------------------------------------------------------------
-- Preferência pessoal de pacote ativo/desativado, por usuário.
-- ---------------------------------------------------------------------
create table if not exists public.songguess_pacote_preferencias (
  casa_id uuid not null references public.house_state(id) on delete cascade,
  usuario_id uuid not null references auth.users(id) on delete cascade,
  pacote_id text not null,
  ativo boolean not null default true,
  atualizado_em timestamptz not null default now(),
  primary key (casa_id, usuario_id, pacote_id),
  foreign key (casa_id, pacote_id)
    references public.songguess_pacotes(casa_id, id) on delete cascade
);

create index if not exists songguess_pacotes_casa_idx
  on public.songguess_pacotes (casa_id);
create index if not exists songguess_musicas_casa_idx
  on public.songguess_musicas (casa_id);
create index if not exists songguess_pacote_musicas_pacote_idx
  on public.songguess_pacote_musicas (casa_id, pacote_id);
create index if not exists songguess_pacote_musicas_musica_idx
  on public.songguess_pacote_musicas (casa_id, musica_id);

-- ---------------------------------------------------------------------
-- Segurança (RLS): só membros da casa (public.house_members) acessam a
-- biblioteca da própria casa, no mesmo padrão das outras áreas.
-- ---------------------------------------------------------------------
alter table public.songguess_pacotes enable row level security;
alter table public.songguess_musicas enable row level security;
alter table public.songguess_pacote_musicas enable row level security;
alter table public.songguess_pacote_preferencias enable row level security;

grant select, insert, update, delete
  on public.songguess_pacotes,
     public.songguess_musicas,
     public.songguess_pacote_musicas,
     public.songguess_pacote_preferencias
  to authenticated;

-- Pacotes: membros leem, importam e atualizam...
drop policy if exists "songguess membros leem pacotes" on public.songguess_pacotes;
create policy "songguess membros leem pacotes"
on public.songguess_pacotes for select
using (exists (select 1 from public.house_members m
               where m.house_id = songguess_pacotes.casa_id
                 and m.user_id = auth.uid()));

drop policy if exists "songguess membros importam pacotes" on public.songguess_pacotes;
create policy "songguess membros importam pacotes"
on public.songguess_pacotes for insert
with check (exists (select 1 from public.house_members m
                    where m.house_id = songguess_pacotes.casa_id
                      and m.user_id = auth.uid()));

drop policy if exists "songguess membros atualizam pacotes" on public.songguess_pacotes;
create policy "songguess membros atualizam pacotes"
on public.songguess_pacotes for update
using (exists (select 1 from public.house_members m
               where m.house_id = songguess_pacotes.casa_id
                 and m.user_id = auth.uid()))
with check (exists (select 1 from public.house_members m
                    where m.house_id = songguess_pacotes.casa_id
                      and m.user_id = auth.uid()));

-- ...mas excluir pacote compartilhado, nesta parte, só quem importou.
-- (Admin da casa excluir fica para depois — ver cabeçalho.)
drop policy if exists "songguess importador exclui pacote" on public.songguess_pacotes;
create policy "songguess importador exclui pacote"
on public.songguess_pacotes for delete
using (importado_por = auth.uid()
       and exists (select 1 from public.house_members m
                   where m.house_id = songguess_pacotes.casa_id
                     and m.user_id = auth.uid()));

-- Músicas: membros leem, inserem, atualizam e removem da casa.
-- (Remover a linha da música só acontece via limpeza; excluir pacote
-- apaga os vínculos, e música que só estava nele some dos aparelhos
-- na sincronização.)
drop policy if exists "songguess membros gerenciam musicas" on public.songguess_musicas;
create policy "songguess membros gerenciam musicas"
on public.songguess_musicas for all
using (exists (select 1 from public.house_members m
               where m.house_id = songguess_musicas.casa_id
                 and m.user_id = auth.uid()))
with check (exists (select 1 from public.house_members m
                    where m.house_id = songguess_musicas.casa_id
                      and m.user_id = auth.uid()));

-- Vínculos pacote <-> música: membros da casa gerenciam.
drop policy if exists "songguess membros gerenciam vinculos" on public.songguess_pacote_musicas;
create policy "songguess membros gerenciam vinculos"
on public.songguess_pacote_musicas for all
using (exists (select 1 from public.house_members m
               where m.house_id = songguess_pacote_musicas.casa_id
                 and m.user_id = auth.uid()))
with check (exists (select 1 from public.house_members m
                    where m.house_id = songguess_pacote_musicas.casa_id
                      and m.user_id = auth.uid()));

-- Preferências: cada usuário só vê e mexe nas próprias.
drop policy if exists "songguess usuario gerencia preferencias" on public.songguess_pacote_preferencias;
create policy "songguess usuario gerencia preferencias"
on public.songguess_pacote_preferencias for all
using (usuario_id = auth.uid()
       and exists (select 1 from public.house_members m
                   where m.house_id = songguess_pacote_preferencias.casa_id
                     and m.user_id = auth.uid()))
with check (usuario_id = auth.uid()
            and exists (select 1 from public.house_members m
                        where m.house_id = songguess_pacote_preferencias.casa_id
                          and m.user_id = auth.uid()));

-- ---------------------------------------------------------------------
-- Realtime: avisa os outros aparelhos quando a biblioteca muda.
-- (O cliente da parte 1 também confere de tempos em tempos; o Realtime
-- fica pronto para as próximas partes.)
-- ---------------------------------------------------------------------
do $$
begin
  begin
    alter publication supabase_realtime add table public.songguess_pacotes;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.songguess_musicas;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.songguess_pacote_musicas;
  exception when duplicate_object then null;
  end;
end $$;
