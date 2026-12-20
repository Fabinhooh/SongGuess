# SongGuess — Sincronização da biblioteca entre usuários

> **Estado atual (v3.6): login + biblioteca, multiplayer real sem TV e
> com TV implementados. Na 3.6 entrou a sincronização otimizada por
> carimbo (desenho aprovado pelo Fábio em 2026-12-20): o aparelho guarda
> a versão conhecida da biblioteca da casa; ao abrir e de minuto em
> minuto faz só a perguntinha leve "mudou?" (uma linha por tabela:
> contagem exata + maior `atualizado_em`/`em`/`criado_em`; vínculos,
> sem coluna de data, entram pela contagem). Carimbo igual = zero
> download; diferente = sincroniza como sempre e atualiza o carimbo.
> Falha de rede não altera biblioteca nem carimbo. "Sincronizar" manual
> força o caminho completo. Sem SQL novo e só REST comum, pensando em
> futura migração para Supabase local.**
> (Histórico da parte 1 abaixo.) Login com a conta da casa (e-mail/senha do EMOHOUSE,
> olhinho, "Esqueci minha senha" com tela de nova senha, convidado,
> trocar de usuário) e biblioteca compartilhada sincronizada
> (importar sobe, abrir/conferir desce, preferência de ativo por
> usuário, excluir da casa só quem importou digitando o nome, zerar
> sempre local). Schema em `schema-supabase-songguess.sql`, ativação
> em `SUPABASE-ATIVACAO.md`. **Parte 2** (multiplayer real) e
> **parte 3** (TV participando) ainda não foram implementadas.
> PIN local opcional por perfil ficou registrado para a fase de
> polimento.

## Objetivo

Biblioteca **compartilhada da casa**: se um usuário importa um pacote,
ele aparece para os outros (Fábio importa no celular, a Bruna vê no dela
e na TV). O modelo local da v2.3 já foi desenhado para isto: pacote tem
`id` estável, `nome`, `descricao`, `autor`, `versao`, `capa`, `origem`,
`criadoEm`/`importadoEm`; música tem `id` estável e vínculos `pacotes[]`.

## O que é compartilhado × o que é local

| Compartilhado (Supabase) | Local / por usuário |
|---|---|
| Pacotes (metadados + versão) | Perfil, avatar, conquistas |
| Músicas e vínculos música↔pacote | Configurações de jogo (capa, duração, avanço…) |
| Quem importou/atualizou e quando | Pacote ativado/desativado (preferência pessoal, ver abaixo) |
| Salas de multiplayer e respostas | PIN do Admin do aparelho |

**Ativar/desativar pacote: preferência de cada usuário** (proposta). A
biblioteca é da casa, mas o gosto é de cada um: a Bruna pode desativar um
pacote que o Fábio adora sem afetar o jogo dele. Na TV, vale a preferência
de quem criou a sala (anfitrião). Implementação: tabela
`pacote_preferencias (usuario_id, pacote_id, ativo)`.

## Esboço de tabelas (mesmo projeto Supabase do EMOHOUSE)

```sql
-- casa: reaproveita a casa/usuários do EMOHOUSE (login único)
songguess_pacotes (
  id text primary key,            -- id estável do pacote (ex.: "emocore-2000")
  casa_id uuid references casas,  -- escopo da biblioteca compartilhada
  nome text, descricao text, autor text, versao text, capa text,
  origem text,                    -- padrao | manual | importado
  importado_por uuid references auth.users,
  criado_em timestamptz, atualizado_em timestamptz
)
songguess_musicas (
  id text primary key,
  casa_id uuid,
  titulo text, artista text, genero text, ano int, idioma text,
  tags text[], provedor text, audio_url text,
  inicio_segundos int, imagem_capa text, opcoes_erradas text[],
  chave_duplicada text,           -- vídeo/link + título/artista normalizados
  criado_por uuid, criado_em timestamptz, atualizado_em timestamptz,
  unique (casa_id, chave_duplicada)
)
songguess_pacote_musicas (
  pacote_id text references songguess_pacotes,
  musica_id text references songguess_musicas,
  primary key (pacote_id, musica_id)
)
songguess_pacote_preferencias (
  usuario_id uuid, pacote_id text, ativo boolean,
  primary key (usuario_id, pacote_id)
)
```

RLS: só membros da casa leem/escrevem na biblioteca da casa. A TV entra
na sala pelo código **sem login** (papel de tela): ela lê a sala e as
músicas da partida por uma policy/canal limitado à sala, sem acesso de
escrita à biblioteca. Celular pode entrar logado (mesmo login do
EMOHOUSE) ou como convidado só com nome.

## Importação sincronizada

1. Usuário importa um arquivo (limites locais continuam: pacote ≤ 500,
   importação ≤ 1.000) e escolhe pacotes/músicas na prévia, como hoje.
2. Ao aplicar, o cliente grava pacotes/músicas/vínculos no Supabase
   (upsert por `id` e por `chave_duplicada`) e os outros aparelhos
   recebem via Realtime e atualizam a biblioteca local (IndexedDB vira
   cache offline da biblioteca compartilhada).
3. **Atualização de pacote existente** (mesmo `id`, versão nova): a
   prévia mostra o diff antes de aplicar — músicas novas, removidas do
   pacote e alteradas (título/link/capa) — e quem importou/quando fica
   registrado (`importado_por`, `atualizado_em`). Remover do pacote não
   apaga a música se ela estiver em outro pacote.
4. **Duplicadas entre usuários**: a `unique (casa_id, chave_duplicada)`
   garante uma cópia só; importar de novo só cria o vínculo com o pacote,
   igual ao comportamento local da v2.3.

## Permissões (proposta)

- Qualquer membro da casa pode **importar** pacote e **ativar/desativar**
  para si.
- **Excluir pacote compartilhado** ou música dos outros: só quem importou
  ou um administrador da casa (Fábio/Bruna), com confirmação e registro.
- Convidado da sala (sem login) não importa nem exclui nada.

## Conversa com o multiplayer

A sala referencia músicas por `id` e o filtro escolhido (inclusive filtro
por pacote); todos os aparelhos já têm a biblioteca sincronizada/cacheada,
então a rodada não depende de baixar música na hora. O transporte do
multiplayer (ver `MULTIPLAYER.md`) e a sincronização da biblioteca usam o
mesmo projeto e o mesmo login do EMOHOUSE.

## Ordem combinada

1. v2.3: pacotes locais, limites, prévia, IndexedDB. ✅
2. Fase Supabase em partes testadas uma a uma: **parte 1** login +
   biblioteca compartilhada (v2.4, SQL rodado pelo Fábio); **parte 2**
   multiplayer real sem TV (v2.7, salas em
   `schema-supabase-songguess-salas.sql` — ver `MULTIPLAYER.md`);
   **parte 3** TV participando (próxima).
3. Arquivos DLC de 1.000–2.000 músicas em JSON (pacotes de até 500,
   importações de até 1.000), já nascendo sincronizados.

## Zerar local × apagar compartilhado (regra futura)
- **Zerar dados é sempre local**: apaga só neste aparelho/perfil (biblioteca em cache, vetos, histórico, configurações). Nunca apaga pacote compartilhado para os outros — apagar compartilhado jamais pode ser efeito colateral de um zerar local.
- **Apagar pacote compartilhado** é ação separada e explícita na biblioteca, com permissão de quem importou ou de admin da casa, confirmação mais forte (digitar o nome do pacote) e registro de quem apagou/quando. Para os demais, o pacote some na próxima sincronização, com aviso.
- Veto e “com problema” são pessoais/locais por padrão; marca de problema pode ser sugerida à casa (“link quebrado para todos?”) só com confirmação.
