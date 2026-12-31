# SongGuess — Multiplayer (dossiê de desenho)

Este documento descreve o desenho do multiplayer do SongGuess: o que já funciona no cliente e o que ainda falta ligar no servidor.

> **Estado atual, sem rodeio (v3.4):** o multiplayer **sem TV e com TV é real**. Quem cria a sala é o anfitrião (a música toca no celular dele); quem entra pelo código/link/QR no outro celular é jogador, e os dois se veem em tempo real — lobby, rodadas, reveal, placar, pódio, revanche e reações entre aparelhos. **Sem jogador de teste, sem bot** (regra do Fábio): sozinho, o lobby espera e convida a compartilhar código/link. A modalidade **com TV existe desde a 3.0** (ver seção própria abaixo). Para as salas funcionarem, o SQL `schema-supabase-songguess-salas.sql` precisa ter sido rodado uma vez no Supabase (passo exato em `SUPABASE-ATIVACAO.md`); sem ele, o jogo avisa com carinho e single/biblioteca seguem normais.

## Papéis

- **TV (tela da sala, real desde a 3.0)** — mostra a sala, o código/QR para entrar, a contagem, a capa no modo escolhido pelo anfitrião, o reveal da música, o placar parcial e o pódio. A música toca na tela. A tela não responde: ela é o palco. **Papel do aparelho** (desenho do Fábio): qualquer aparelho pode ser a tela (inclusive um celular) e a TV pode jogar como jogadora; Ninguém abre por padrão no multiplayer, nem a TV (3.0.2): todo aparelho abre na home; o papel é pré-seleção lembrada ao entrar na sala. Uma tela por sala, com assumir confirmado.
- **Celular do jogador (controle)** — cada jogador entra pelo celular, marca que está pronto, responde às alternativas, reage e acompanha o próprio placar. A música não precisa tocar no celular do jogador.
- **Sem TV (real desde a 2.7)** — o anfitrião também joga: ele cria a sala, a música toca no celular dele e ele responde como os outros jogadores, acumulando o papel de anfitrião (configurar a partida, avançar rodadas) com o de jogador. Logado com a conta da casa entra direto com nome/foto da conta (ou apelido do jogo); convidado sem login entra só com o nome.

## Sala: código e link

- Cada sala tem um **código de 6 caracteres**, usando letras e números **sem os caracteres ambíguos `0`, `O`, `1` e `I`** (para ninguém confundir zero com O nem um com I ao digitar).
- A sala também pode ser acessada por **link** no formato `?sala=CODIGO` (ex.: `https://fabinhooh.github.io/SongGuess/?sala=ABC234`).
- A tela da TV/anfitrião exibe um **QR code** desse link, para os jogadores entrarem só apontando a câmera do celular — sem digitar o código.

## Máquina de estados da sala

A partida avança por estados, e **todos os aparelhos avançam ao mesmo tempo** (ninguém fica numa tela atrasada em relação aos outros):

```
lobby → (contagem automática opcional) → contagem → preparando (loading) → tocando/respondendo → reveal → próxima rodada → … → pódio → revanche
```

1. **Lobby** — jogadores entram e aparecem para todos em tempo real. O anfitrião ajusta as configurações (valem para todos e a jogadora vê o resumo): quantidade de rodadas (1–30), duração do trecho (**5 a 15 segundos, padrão 15s**), **filtro de músicas** (tudo misturado, gênero, artista, década, idioma, playlist/tag ou **pacote DLC** — só pacotes ativos, com seleção de valores — a partida sorteia só do filtro e, se houver menos músicas que rodadas, usa só as do filtro sem repetir), modo de resposta, **formato da resposta** (só música — padrão —, só artista ou música + artista), **avanço depois de responder liga/desliga + 1 a 15 segundos (padrão 10)** e **repetições do trecho por rodada** (0, +1, +3 ou sem limite).
   - **"Estou pronto" é opção do anfitrião e nasce ligado** (desenho do Fábio, 2026-12-19): ligado, cada jogador tem o botão, o lobby mostra quem já está pronto e o **Iniciar só libera com todos prontos**, com o nome de quem falta. Com todos prontos, o anfitrião escolhe: **confirmar para começar (padrão)** ou **começar automaticamente com contagem** visível para todos (**5 a 30 segundos, padrão 10s**); desfazer o pronto, entrar/sair alguém ou o anfitrião cancelar interrompe a contagem (depois de cancelar, ela só rearma quando o conjunto de prontos mudar). A contagem automática exige pelo menos 2 pessoas na sala.
   - **Desligado**: sem botão de pronto para ninguém, anfitrião inicia quando quiser, e a sala mostra para todos: *"Não precisa avisar que está pronto — o anfitrião decide quando iniciar a partida."* Ligado, o aviso é o contrário: aperte "Estou pronto" e a partida só começa com todos prontos. Nada de pronto decorativo com início livre.
2. **Contagem** — contagem regressiva curta e sincronizada antes da rodada começar.
3. **Preparando** — loading "Preparando a música…" para todos, respostas travadas, enquanto o áudio carrega no celular do anfitrião (fontes de reserva da 2.6). Se nenhuma fonte tocar, o anfitrião troca a música sem contar erro de ninguém.
4. **Tocando/respondendo** — o trecho toca no celular do anfitrião (na TV, na parte 3); ele sinaliza o início e só então as alternativas liberam em todos os celulares e os timers andam. A capa aparece no modo escolhido pelo anfitrião (visível, borrada que revela, borrada sempre ou sem capa). Título/artista e a resposta certa **não viajam para os jogadores antes do reveal** — só alternativas e capa.
5. **Reveal** — a música certa é revelada (título e artista; a capa desborra ou não, conforme o modo da capa) e quem acertou é destacado.
6. **Placar parcial** — ranking atualizado da partida até aqui.
7. **Próxima rodada** — volta para a contagem, até acabarem as rodadas.
8. **Pódio** — resultado final, com os três primeiros em destaque.
9. **Revanche** — o anfitrião pode iniciar uma nova partida na mesma sala, com os mesmos jogadores, sem ninguém precisar entrar de novo.

**Tempos padrão:** o reveal/placar parcial fica **10 segundos** por padrão, e o anfitrião pode ajustar de **1 a 15 segundos** ou desligar (manual) nas configurações da sala. O avanço é **simultâneo para todos** — ninguém avança sozinho.

**Áudio e “ouvir de novo” (3.6.2):** sem TV, o áudio sai **no celular do anfitrião**; com TV, **na TV**. Nos dois casos, o botão “🔁 Ouvir de novo” fica **sempre no celular de cada jogador** (anfitrião e jogadora) — a prioridade é o botão nos celulares dos usuários. No modo direto, qualquer jogador clica e o trecho repete na hora no destino do som; no modo votação, precisa de mais de 50%. A TV só mostra o contador de quantas vezes ainda pode ouvir de novo e a votação, sem botão. O contador aparece na TV, na jogadora e no anfitrião, atualizando para todos; ilimitado mostra ∞ (nunca 3 — o valor 99 vindo como texto caía no padrão, corrigido na 3.6.2). **O fim do trecho não encerra a rodada (3.3)**: sem limite de tempo (padrão), as alternativas ficam abertas até todos responderem ou todos desistirem individualmente (🏳️ Desistir da rodada, 3.6.3); com **tempo para responder** ligado no lobby (15–120s), a contagem aparece para todos e o replay empurra o prazo — nunca é cortado no meio. (Antes havia um timer escondido de duração+8s que revelava a rodada com todo mundo “não respondeu”.) Com TV, o som sai **somente na TV**: o destino do áudio é decisão da sala e não depende de a linha da TV aparecer na leitura do momento; o anfitrião só volta a tocar com a escolha explícita de continuar/começar sem TV.

## Reações

Durante a partida, cada jogador pode enviar reações rápidas pelo celular, que aparecem flutuando nos outros aparelhos com o nome de quem reagiu. São **10, em 2 fileiras de 5** (desenho do Fábio, 2026-12-19):

- Fileira 1 (carinho/aprovação): ❤️ coração · 🥰 rodeado por corações · 😃 feliz · 🎤 cantando · 💃 dançando
- Fileira 2 (opinião/zoeira): 👍 like · 👎 dislike · 😢 triste · 😤 raiva · 🤔 dúvida

Há um **resfriamento (cooldown) anti-spam** de 1,5s entre reações do mesmo jogador: não dá para floodar a tela apertando o botão sem parar.

## Alternativas embaralhadas por jogador

As 4 alternativas (1 certa + 3 erradas) são **embaralhadas em ordem diferente para cada jogador**. Assim, ninguém consegue copiar a posição da resposta do vizinho (“é a segunda!” não funciona), e cada celular mostra a sua própria ordem.

## Transporte real (parte 2, v2.7): salas no Supabase

Sem SDK, só REST com a chave publishable — o mesmo padrão do resto do jogo:

- **Anfitrião é a autoridade da partida**: monta a fila (filtro, anti-ambiguidade e veto dele, da biblioteca sincronizada/local dele), toca o áudio e escreve o **estado da sala** (fase, opções, dados da rodada, placar) numa linha `songguess_salas`. Cada jogador escreve só a **própria linha** em `songguess_sala_jogadores` (pronto, resposta, reação, presença). Os dados da rodada viajam na sala, então convidado sem biblioteca joga igual.
- **Leitura a cada 1s (polling curto)**: todos leem estado + jogadores via RPC. Escolha deliberada: simples e confiável sem websocket/SDK; o preço é ~1s de latência para ver o outro entrar/responder/reagir. Timers da rodada são do anfitrião (ele sinaliza o início do áudio e o reveal), então a latência não pune ninguém.
- **Segurança**: as tabelas das salas têm RLS ligado e **nenhuma política de acesso direto** — ninguém lista salas nem toca na biblioteca da casa por elas. Tudo passa por funções `security definer` (`songguess_sala_criar/entrar/ler/jogador/estado/sair`, em `schema-supabase-songguess-salas.sql`) que conferem **código da sala + token secreto do aparelho** (o do anfitrião é separado). É isso que permite convidado sem login participar sem abrir a biblioteca. Nunca há `service_role` no cliente.
- **Robustez**: recarregar a página volta para a mesma sala/lugar (mesmo token guardado no aparelho, sem duplicar a pessoa); código errado/expirado/encerrado tem erro em português claro; anfitrião sair encerra a sala com aviso para todos — e se ele **recarregar no meio da partida**, a sala também encerra com aviso, porque a fila e o áudio viviam no aparelho dele (limite honesto desta parte); jogador sem sinal é marcado no lobby e não trava o reveal; salas expiram em 6h e são apagadas na criação de salas novas. Começar sozinho só com confirmação explícita do anfitrião (sem bot para fazer companhia).

## Biblioteca de pacotes e sincronização

Desde a v2.3 a biblioteca local é organizada em **pacotes estilo DLC**
(máx. 1.000 músicas por pacote, importação de até 1.000 por vez — um pacote de 1.000 entra inteiro sozinho —, prévia
escolhendo pacotes e músicas, ativar/desativar sem apagar), guardada em
IndexedDB. O desenho da **biblioteca compartilhada** no Supabase — se um
importa, aparece para o outro, com login do EMOHOUSE e TV entrando pelo
código sem logar — está em [`SINCRONIZACAO.md`](SINCRONIZACAO.md) e entra
na mesma fase do multiplayer real, antes dos arquivos DLC grandes.

## Resumo do que falta

1. ~~**Parte 3 — TV participando**~~ **feita na 3.0**: tela entra pelo código sem logar, botão grande para liberar o áudio, toca e mostra opções/placar/quem acertou/errou/pódio/revanche; celulares só alternativas e reações; papel tela/jogador por aparelho, lembrado.
2. **Parte 4 — polimento**: o que aparecer nos testes reais (latência, anfitrião caindo, etc.).
3. Teste com aparelhos de verdade (2 celulares, depois TV) antes de anunciar como pronto para a família toda — o teste headless simula dois aparelhos, mas áudio do YouTube e rede reais são do aparelho.

## Regras do Fábio (2026-12-19) — valem para as partes 2 e 3

- **Sem jogador de teste, sem bot**: lobby e partida só com pessoas de verdade; sozinho, estado de espera convidando a compartilhar código/link, sem fingir companhia.
- **Sem seletor "ver como TV/celular/anfitrião"** (removido na 2.6.1): o papel de cada tela vem da **modalidade escolhida + forma de entrada** — quem cria a sala é anfitrião, quem entra pelo código/link no celular é jogador, a tela da sala é o papel escolhido ao entrar (3.0): entrar como tela ou como jogador é a forma de entrada de verdade, com padrão inteligente por aparelho e memória da escolha — não é o antigo "ver como" de prévia.
- **"Estou pronto" configurável, ligado por padrão** (2026-12-19): ligado, Iniciar só com todos prontos; com todos prontos, anfitrião confirma (padrão) ou contagem automática 5–30s (padrão 10s, cancelável). Desligado, sem botão e aviso de que o anfitrião decide quando iniciar.
- **10 reações em 2 fileiras de 5** (2026-12-19): ❤️ 🥰 😃 🎤 💃 / 👍 👎 😢 😤 🤔 — feliz é 😃.
- **Tela de acesso redesenhada** (2026-12-19, print do Fábio): segmentado no celular, lado a lado só em tela larga, pouco texto.

## Com TV real (parte 3, v3.0)

Sem SQL novo: a tela é uma linha especial de participante nas mesmas tabelas/RPC da parte 2 (código + token do aparelho, sem login), marcada como tela; o campo de pronto dela significa "som liberado" e ela sinaliza ao anfitrião quando o áudio começa (ou falha, ou replay, ou pular) pelo mesmo canal de resposta. O anfitrião só libera timers/reveal com esse sinal; se a tela cair (silêncio de presença) ou não sinalizar, ele oferece continuar sem TV (áudio no celular dele, rodada reiniciada sem contar erro) ou encerrar. A rodada que viaja para a tela leva só o necessário para tocar (id/URL do áudio e ponto inicial), **sem título/artista** — o reveal continua segredo até a hora. Limite honesto: quem inspecionar a rede do próprio aparelho vê o id do vídeo; em jogo de família, aceitável. Sincronização segue por leitura a cada ~1s; anfitrião fechar/recarregar no meio encerra a sala (fila/opções vivem nele); recarregar a tela volta à mesma sala e pede liberar som de novo.


## Paridade de opções Single × Multiplayer (3.1)

Pedido do Fábio (2026-12-19): tudo que dá para marcar/desmarcar no single player existe no multiplayer, e vice-versa onde faz sentido.

- **Opções da partida (anfitrião, valem para todos, viajam no estado da sala):** rodadas 1–100, trecho 5–15s, filtro/pacotes, modo (alternativas/digitar), formato da resposta, dificuldade (preset; mexer na mão vira Personalizado), modo da capa, intensidade do borrão, dica de gênero, pontuação (desligada = ranking por acertos, sem “pts” em placar/pódio/TV/share), tocar automaticamente (desligado = botão “Tocar trecho” em quem toca o áudio — anfitrião sem TV, tela com TV — e os outros aguardam), avanço depois de responder (liga/desliga + automático 1–15s, padrão 10, ou manual com botão “Próxima ▶” do anfitrião), tocar de novo (0/+1/+2/+3/sem limite), ocultar músicas com problema, fontes de reserva (prévia Apple/Deezer, MP3 direto — quem toca o áudio obedece às opções da partida, não às do aparelho), “Estou pronto” e contagem automática. Nascem das configurações/perfil do anfitrião ao criar a sala; salas antigas ganham os padrões novos ao serem lidas.
- **Opções pessoais (cada aparelho, nunca viajam na sala):** volume (+ mudo), efeitos sonoros, vibração e tema — em “Minhas opções (só neste aparelho)” no lobby de todos os papéis e no botão ⚙️ durante a partida, sem sair do jogo.
- **Jogadora/TV** veem o resumo completo das opções da partida no lobby; a tela mostra capa/borrão/dica conforme a partida.
- Só do multiplayer (não fazem sentido no single): “Estou pronto”, contagem de início, papel tela/jogador, reações. O single já tinha todas as demais.


**v3.3.1:** montagem do player do YouTube revertida para a que funcionava até a 3.2 (`loadVideoById` direto, player 1×1); a restauração cue/0×0 da 3.3 quebrou o YouTube no aparelho real. Teoria do Fábio: quem bloqueava anúncios era o Brave. Apple/Deezer como principais só se o retorno não funcionar, decisão dele depois do teste. Um clique em “Liberar som da TV” (ou iniciar, no anfitrião) vale a partida inteira: player/contexto vivos com keepalive silencioso, sem pedir gesto a cada poucas rodadas; autoplay desligado nas opções é a única coisa que pede clique por rodada, e a tela explica como ligar.

**v3.3.2:** tudo junto, decisão do Fábio: (1) reprodução do YouTube restaurada ao comportamento da 3.0 — removida a detecção de anúncio da 3.3/3.3.1 (`video_id` diferente segurava começo/vigia/watchdog até 90s, podendo travar a rodada no loading) e o keepalive permanente da 3.3.1; liberação de som volta a ser o gesto curto da 3.0, `loadVideoById` direto, watchdog simples de 15s. Mantidas som só na TV, rodada esperando, tempo para responder e revelar correta. (2) **Fonte principal escolhível** (YouTube padrão, Apple/iTunes, Deezer, MP3 direto): preferência do perfil, single troca só da partida, anfitrião escolhe no lobby para todos, jogadora/TV veem no resumo e quem toca (TV ou celular do anfitrião) obedece; principal falhou → reservas ligadas, sem contar erro; selo de fonte na rodada. Apple × Deezer separados de verdade, cache por provedor sem quebrar `preview_url`.


**v3.3.3:** prioridade absoluta da tela da sala no áudio. A trava antiga olhava só o estado local do anfitrião (`modo`/`audioNaTv`), que se perdia na reconexão e nunca era corrigido pela presença da tela — por isso o som ainda saía no celular do anfitrião mesmo com a TV escolhida e liberada; uma tela também era recusada em sala criada sem TV. Agora a presença da tela manda: `audioNaTvAtivo()` considera a linha da tela, `mpSincronizarDestinoAudio()` promove a sala e para o áudio local imediatamente a cada leitura/início/rodada/reveal, e `mpAnfitriaoPodeTocarLocal()` é a trava dura única de rodada, replay, reveal, loading, autoplay e fonte reserva, com diagnóstico discreto (`mp.ultimoBloqueioAudioHost`). Tela pode entrar em sala sem TV e vira o destino do som. Anfitrião só toca sem tela escolhida ou após escolha explícita “começar/continuar sem TV” (`semTvExplicito`, que viaja no estado da sala). Caminho de reprodução do YouTube da 3.3.2 intacto.


**v3.5.2:** a busca por categoria nos filtros (3.5.1) bugou no uso real e foi **retirada a pedido do Fábio** — Filtrar Músicas do lobby voltou ao comportamento da 3.5. Mantido só o pular coerente: quantidade só pelo número de 1 a 9999 (9999 = ilimitado, padrão; sem botão de ilimitado) e, com pular desativado, quantidade/modo com opacidade de inativo e sem funcionar. Sincronização otimizada ficou para conversa futura, a pedido dele.

**v3.5:** loading só libera com som de verdade (tempo passando do ponto inicial; espera 1–60s, padrão 20s, depois fonte reserva sem erro); trecho 5–30s; padrão de 10 rodadas; contagem automática por padrão com todos prontos (números verdes gigantes em todos e na TV); pular e ouvir de novo com opções separadas (ativar/desativar, votação >50% padrão ou direto, limites independentes — pulos ilimitados, replays +3), música pulada não contabiliza e a TV não tem botão de pular (só mostra votações); som só na tela da sala sem voltar a tocar no anfitrião (forçar/diagnosticar som no TV Bro ficou fora a pedido do Fábio; desenho guardado no dossiê).


**3.6.9:** ouvir de novo **direto por padrão** (sem votação) no multiplayer e no single — cada jogador clica no próprio celular e repete na hora no destino do som; votação continua opção do anfitrião no lobby/perfil e quem já configurou votação mantém. **3.6.7:** bandeirinha 🏳️ também no compartilhar — grade do single com 🏳️ para rodada desistida; single e multiplayer compartilhados mostram **Acertos, Erros e Desistências** por jogador (erros sem contar desistência em dobro). **3.6.6:** "encerrar a rodada" removido (botão, votação, liga/desliga, limite e contador) — fazia o mesmo que todos desistirem; ficam ouvir de novo, desistir individual sem votação e pular por votação sem contar. Campos antigos de encerrar em salas/configurações são ignorados. **3.6.5:** três ações separadas — pular não conta e continua na mesma rodada; desistir conta só para quem desistiu; encerrar (votação >50%) conta a rodada e avança. Encerrar ganhou **liga/desliga + limite 1–9999** (padrão 9999 ligado) nas configurações da sala/perfil/single (direto no single), com contador de usados/restantes na rodada. Placar/reveal/estatísticas mostram “🏳️ fulano desistiu” (acumulado), celulares e TV. **3.6.4:** ouvir de novo de 1 a 9999 com liga/desliga (desligado = sem repetir; 0 salvo migra para desligado guardando 9999); **por padrão pular e ouvir de novo nascem 9999 (ilimitado), ligados** — quem já configurou mantém; **desistir é individual e sem votação** e **encerrar a rodada para todos é votação separada** (>50% aprova e avança), cada um com liga/desliga do anfitrião na sala. **3.6.3:** ouvir de novo digitável com liga/desliga igual aos pulos, no perfil/single/lobby; alternativas no centro com as 4 visíveis e informações abaixo; botão 🏆 de estatísticas da partida no canto superior direito (todos os jogadores, opção de mostrar na TV); “Desistir da rodada” individual — só quem desistiu fica “não respondeu”, a rodada continua para os demais e a TV mostra quem desistiu.


Na 4.0, a barrinha do trecho fica no topo (abaixo do gênero) nos celulares e na TV, o reveal vem logo abaixo dela e o pódio ganhou **compartilhar as músicas da partida** com checkboxes de pontuação e de acertou/errou/desistiu.
