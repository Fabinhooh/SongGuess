-- SongGuess v2.6 — OPCIONAL: fontes reserva na biblioteca da casa
-- Sem rodar este SQL, o jogo funciona igual: preview_url/mp3_url ficam
-- só neste aparelho e o envio para a casa tenta de novo sem os campos.
-- Rodando, as reservas (prévia Apple/Deezer e MP3 direto) passam a
-- sincronizar entre os usuários da casa, como o resto da biblioteca.
-- Como rodar: painel do Supabase -> SQL Editor -> colar tudo -> Run.
-- Pode rodar de novo sem apagar nada (idempotente).

alter table public.songguess_musicas
  add column if not exists preview_url text not null default '';
alter table public.songguess_musicas
  add column if not exists mp3_url text not null default '';
