-- SongGuess — Supabase PARTE 2: multiplayer real sem TV (salas de verdade)
-- Mesmo projeto Supabase do EMOHOUSE. Este arquivo cria só as gavetas das
-- salas do SongGuess; nada do EMOHOUSE nem da biblioteca é alterado.
--
-- Como rodar: painel do Supabase -> SQL Editor -> colar tudo -> Run.
-- Pode rodar de novo sem apagar nada: tudo aqui é idempotente.
--
-- Desenho de segurança (importante): convidado SEM login precisa entrar
-- na sala pelo código, mas ninguém de fora pode listar salas nem tocar
-- na biblioteca da casa. Por isso:
--   * as tabelas das salas têm RLS ligado e NENHUMA política de acesso
--     direto (nem anon, nem authenticated leem/escrevem nelas);
--   * todo o acesso passa por funções (RPC) security definer que só
--     aceitam quem sabe o código da sala + o token secreto do jogador
--     (gerado no aparelho de quem entrou; o do anfitrião é separado);
--   * a biblioteca da casa continua como na parte 1: só membros logados.
-- Nunca existe service_role no cliente: só a chave publishable pública.

-- ---------------------------------------------------------------------
-- Salas: uma linha por sala. O estado da partida (fase, opções do
-- anfitrião, dados da rodada, placar) viaja no jsonb `estado`, escrito
-- só pelo anfitrião. Salas expiram sozinhas (expira_em) e são apagadas
-- na criação de salas novas.
-- ---------------------------------------------------------------------
create table if not exists public.songguess_salas (
  codigo text primary key
    check (codigo ~ '^[A-HJ-NP-Z2-9]{6}$'),  -- 6 caracteres, sem 0/O/1/I
  anfitriao_token text not null,             -- segredo de quem criou
  estado jsonb not null default '{}'::jsonb, -- fase/opções/rodada/placar
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  expira_em timestamptz not null default (now() + interval '6 hours')
);

-- ---------------------------------------------------------------------
-- Jogadores da sala: uma linha por pessoa de verdade (sem bot).
-- Cada um escreve só a própria linha (pronto/resposta/reação/presença),
-- sempre conferindo o token secreto daquela linha.
-- ---------------------------------------------------------------------
create table if not exists public.songguess_sala_jogadores (
  id uuid primary key default gen_random_uuid(),
  sala_codigo text not null
    references public.songguess_salas(codigo) on delete cascade,
  token text not null,                       -- segredo deste aparelho
  nome text not null,
  foto text not null default '',
  eh_anfitriao boolean not null default false,
  pronto boolean not null default false,
  resposta jsonb,                            -- {rodada, valor, tempo}
  reacao jsonb,                              -- {id, em}
  visto_em timestamptz not null default now(),
  entrou_em timestamptz not null default now(),
  unique (sala_codigo, token)
);
create index if not exists songguess_sala_jogadores_sala_idx
  on public.songguess_sala_jogadores (sala_codigo);

-- RLS ligado e sem políticas: acesso direto negado para todo mundo.
-- Só as funções abaixo (security definer) enxergam as tabelas.
alter table public.songguess_salas enable row level security;
alter table public.songguess_sala_jogadores enable row level security;
revoke all on public.songguess_salas from anon, authenticated;
revoke all on public.songguess_sala_jogadores from anon, authenticated;

-- ---------------------------------------------------------------------
-- Funções (RPC). Todas devolvem jsonb; erros vêm com mensagem curta
-- que o jogo traduz para português claro.
-- ---------------------------------------------------------------------

-- Criar sala (anfitrião). Apaga salas expiradas de quebra (limpeza).
create or replace function public.songguess_sala_criar(
  p_codigo text, p_anfitriao_token text, p_jogador_token text,
  p_nome text, p_foto text, p_estado jsonb)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_jogador_id uuid;
begin
  delete from public.songguess_salas where expira_em < now();
  insert into public.songguess_salas (codigo, anfitriao_token, estado)
  values (upper(p_codigo), p_anfitriao_token, coalesce(p_estado,'{}'::jsonb));
  insert into public.songguess_sala_jogadores
    (sala_codigo, token, nome, foto, eh_anfitriao)
  values (upper(p_codigo), p_jogador_token,
          left(coalesce(nullif(trim(p_nome),''),'Anfitrião'), 40),
          left(coalesce(p_foto,''), 200000), true)
  returning id into v_jogador_id;
  return jsonb_build_object('codigo', upper(p_codigo),
                            'jogador_id', v_jogador_id);
exception when unique_violation then
  raise exception 'codigo_em_uso';
end $$;

-- Entrar numa sala pelo código (logado ou convidado só com nome).
-- Se o mesmo token já estiver na sala (recarregou a página), devolve o
-- lugar dele em vez de duplicar a pessoa.
create or replace function public.songguess_sala_entrar(
  p_codigo text, p_jogador_token text, p_nome text, p_foto text)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_sala public.songguess_salas; v_jogador_id uuid; v_eh_anfitriao boolean;
begin
  select * into v_sala from public.songguess_salas
   where codigo = upper(p_codigo);
  if not found then raise exception 'sala_nao_encontrada'; end if;
  if v_sala.expira_em < now() then raise exception 'sala_expirada'; end if;
  if coalesce(v_sala.estado->>'fase','lobby') = 'encerrada' then
    raise exception 'sala_encerrada';
  end if;
  insert into public.songguess_sala_jogadores
    (sala_codigo, token, nome, foto)
  values (upper(p_codigo), p_jogador_token,
          left(coalesce(nullif(trim(p_nome),''),'Jogador'), 40),
          left(coalesce(p_foto,''), 200000))
  on conflict (sala_codigo, token) do update
    set nome = excluded.nome, foto = excluded.foto, visto_em = now()
  returning id, eh_anfitriao into v_jogador_id, v_eh_anfitriao;
  return jsonb_build_object('codigo', upper(p_codigo),
                            'jogador_id', v_jogador_id,
                            'eh_anfitriao', v_eh_anfitriao,
                            'estado', v_sala.estado);
end $$;

-- Ler a sala (estado + jogadores, sem nenhum token) e marcar presença.
-- Só quem está na sala (código + token válido) consegue ler.
create or replace function public.songguess_sala_ler(
  p_codigo text, p_jogador_token text, p_presenca boolean default true)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_sala public.songguess_salas; v_jogadores jsonb;
begin
  if not exists (select 1 from public.songguess_sala_jogadores
                  where sala_codigo = upper(p_codigo)
                    and token = p_jogador_token) then
    raise exception 'fora_da_sala';
  end if;
  select * into v_sala from public.songguess_salas
   where codigo = upper(p_codigo);
  if not found then raise exception 'sala_nao_encontrada'; end if;
  if p_presenca then
    update public.songguess_sala_jogadores set visto_em = now()
     where sala_codigo = upper(p_codigo) and token = p_jogador_token;
  end if;
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', id, 'nome', nome, 'foto', foto,
           'eh_anfitriao', eh_anfitriao, 'pronto', pronto,
           'resposta', resposta, 'reacao', reacao,
           'visto_em', visto_em, 'entrou_em', entrou_em)
         order by entrou_em), '[]'::jsonb)
    into v_jogadores
    from public.songguess_sala_jogadores
   where sala_codigo = upper(p_codigo);
  return jsonb_build_object('codigo', v_sala.codigo,
                            'estado', v_sala.estado,
                            'jogadores', v_jogadores,
                            'agora', now());
end $$;

-- Jogador atualiza a própria linha: pronto / resposta / reação.
-- Campos nulos não mexem no que já estava.
create or replace function public.songguess_sala_jogador(
  p_codigo text, p_jogador_token text,
  p_pronto boolean default null, p_resposta jsonb default null,
  p_reacao jsonb default null)
returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  update public.songguess_sala_jogadores
     set pronto   = coalesce(p_pronto, pronto),
         resposta = coalesce(p_resposta, resposta),
         reacao   = coalesce(p_reacao, reacao),
         visto_em = now()
   where sala_codigo = upper(p_codigo) and token = p_jogador_token;
  if not found then raise exception 'fora_da_sala'; end if;
  return jsonb_build_object('ok', true);
end $$;

-- Anfitrião escreve o estado da partida (fase/rodada/placar/opções).
-- Renova a validade da sala a cada escrita.
create or replace function public.songguess_sala_estado(
  p_codigo text, p_anfitriao_token text, p_estado jsonb)
returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  update public.songguess_salas
     set estado = p_estado, atualizado_em = now(),
         expira_em = now() + interval '6 hours'
   where codigo = upper(p_codigo)
     and anfitriao_token = p_anfitriao_token;
  if not found then raise exception 'sem_permissao'; end if;
  return jsonb_build_object('ok', true);
end $$;

-- Sair da sala. Se quem sai é o anfitrião, a sala é encerrada para
-- todo mundo (aviso carinhoso no jogo) e apagada.
create or replace function public.songguess_sala_sair(
  p_codigo text, p_jogador_token text,
  p_anfitriao_token text default null)
returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if p_anfitriao_token is not null and exists (
       select 1 from public.songguess_salas
        where codigo = upper(p_codigo)
          and anfitriao_token = p_anfitriao_token) then
    delete from public.songguess_salas where codigo = upper(p_codigo);
    return jsonb_build_object('ok', true, 'sala_encerrada', true);
  end if;
  delete from public.songguess_sala_jogadores
   where sala_codigo = upper(p_codigo) and token = p_jogador_token;
  return jsonb_build_object('ok', true);
end $$;

-- Quem pode chamar: convidado sem login (anon) e logado (authenticated).
-- As funções conferem código + token por dentro; as tabelas em si
-- continuam fechadas para acesso direto.
grant execute on function public.songguess_sala_criar(text,text,text,text,text,jsonb) to anon, authenticated;
grant execute on function public.songguess_sala_entrar(text,text,text,text) to anon, authenticated;
grant execute on function public.songguess_sala_ler(text,text,boolean) to anon, authenticated;
grant execute on function public.songguess_sala_jogador(text,text,boolean,jsonb,jsonb) to anon, authenticated;
grant execute on function public.songguess_sala_estado(text,text,jsonb) to anon, authenticated;
grant execute on function public.songguess_sala_sair(text,text,text) to anon, authenticated;

-- Como desfazer: apagar as funções acima e as tabelas
-- songguess_sala_jogadores e songguess_salas (nesta ordem).
-- A biblioteca da casa e o EMOHOUSE não são afetados.
