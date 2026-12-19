# SongGuess — Multiplayer (dossiê de desenho)

Este documento descreve o desenho do multiplayer do SongGuess: o que já funciona no cliente e o que ainda falta ligar no servidor.

> **Estado atual, sem rodeio:** não existe servidor nenhum ainda. O multiplayer que aparece no app hoje é uma **prévia local**: o fluxo completo da sala roda dentro do próprio navegador, só com quem entrou de verdade naquele aparelho, usando um transporte local. **Sem jogador de teste, sem bot** (regra do Fábio em 2026-12-19, vale também para a parte 2): sozinho, o lobby mostra espera e convida a compartilhar código/link, sem fingir companhia. Partidas reais entre aparelhos diferentes só vão existir quando a camada de servidor (proposta no fim deste documento) for implementada.

## Papéis

- **TV (tela de exibição / anfitriã visual)** — mostra a sala, o código/QR para entrar, a contagem, a capa no modo escolhido pelo anfitrião, o reveal da música, o placar parcial e o pódio. A música toca na TV. A TV não responde: ela é o palco.
- **Celular do jogador (controle)** — cada jogador entra pelo celular, marca que está pronto, responde às alternativas, reage e acompanha o próprio placar. A música não precisa tocar no celular do jogador.
- **Sem TV** — o anfitrião também joga: ele cria a sala, a música toca no celular dele e ele responde como os outros jogadores, acumulando o papel de anfitrião (configurar a partida, avançar rodadas) com o de jogador.

## Sala: código e link

- Cada sala tem um **código de 6 caracteres**, usando letras e números **sem os caracteres ambíguos `0`, `O`, `1` e `I`** (para ninguém confundir zero com O nem um com I ao digitar).
- A sala também pode ser acessada por **link** no formato `?sala=CODIGO` (ex.: `https://fabinhooh.github.io/SongGuess/?sala=ABC234`).
- A tela da TV/anfitrião exibe um **QR code** desse link, para os jogadores entrarem só apontando a câmera do celular — sem digitar o código.

## Máquina de estados da sala

A partida avança por estados, e **todos os aparelhos avançam ao mesmo tempo** (ninguém fica numa tela atrasada em relação aos outros):

```
lobby → contagem → tocando → respondendo → reveal → placar parcial → próxima rodada → … → pódio → revanche
```

1. **Lobby** — jogadores entram, escolhem nome/avatar e marcam “pronto”. O anfitrião ajusta as configurações: quantidade de rodadas (1–30), duração do trecho (**5 a 15 segundos, padrão 15s**), **filtro de músicas** (tudo misturado, gênero, artista, década, idioma, playlist/tag ou **pacote DLC** — só pacotes ativos, com seleção de valores — a partida sorteia só do filtro e, se houver menos músicas que rodadas, usa só as do filtro sem repetir), modo de resposta, **tempo de reveal de 1 a 10 segundos (padrão 5)** e **repetições do trecho por rodada** (0, +1, +3 ou sem limite).
2. **Contagem** — contagem regressiva curta e sincronizada antes da rodada começar.
3. **Tocando** — o trecho da música toca (na TV, ou no celular do anfitrião sem TV), com a capa no modo escolhido (visível, borrada que revela, borrada sempre ou sem capa) na tela de exibição.
4. **Respondendo** — as alternativas aparecem nos celulares e cada jogador responde dentro do tempo da rodada.
5. **Reveal** — a música certa é revelada (título e artista; a capa desborra ou não, conforme o modo da capa) e quem acertou é destacado.
6. **Placar parcial** — ranking atualizado da partida até aqui.
7. **Próxima rodada** — volta para a contagem, até acabarem as rodadas.
8. **Pódio** — resultado final, com os três primeiros em destaque.
9. **Revanche** — o anfitrião pode iniciar uma nova partida na mesma sala, com os mesmos jogadores, sem ninguém precisar entrar de novo.

**Tempos padrão:** o reveal/placar parcial fica **5 segundos** por padrão, e o anfitrião pode ajustar de **1 a 10 segundos** nas configurações da sala. O avanço é **simultâneo para todos** — ninguém avança sozinho.

**Áudio e “tocar de novo”:** com TV, o áudio sai **na TV** e o celular de cada jogador é só alternativas e reações; o botão “🔁 Tocar de novo” fica na tela da TV. Sem TV, o áudio sai **no celular do anfitrião** e o botão fica nele; nos celulares dos outros jogadores aparece só o estado (“o anfitrião pode repetir o trecho”), sem botão fingindo controlar o áudio alheio. Repetir respeita o limite escolhido no lobby, mostra quantas restam e **não mexe nos timers da rodada** (prazo de resposta e reveal simultâneo continuam os mesmos). No servidor futuro, repetir vira um evento do anfitrião/TV transmitido à sala, com o mesmo limite validado.

## Reações

Durante a partida, cada jogador pode enviar reações rápidas pelo celular, que aparecem na tela de exibição (e nos outros aparelhos):

- 😊 feliz
- 😢 triste
- 😠 raiva
- 🎤 cantando
- 💃 dançando
- 🤔 dúvida

Há um **resfriamento (cooldown) anti-spam** entre reações do mesmo jogador: não dá para floodar a tela apertando o botão sem parar.

## Alternativas embaralhadas por jogador

As 4 alternativas (1 certa + 3 erradas) são **embaralhadas em ordem diferente para cada jogador**. Assim, ninguém consegue copiar a posição da resposta do vizinho (“é a segunda!” não funciona), e cada celular mostra a sua própria ordem.

## Camada de transporte (cliente)

O cliente já separa a interface do jogo da comunicação: existe uma **camada de transporte abstraída**, com uma interface de eventos. A tela do multiplayer só fala com essa interface — ela não sabe (nem precisa saber) se por trás está a simulação local de hoje ou um servidor de verdade amanhã.

### Ações que o cliente envia

| Ação | Para quê |
|---|---|
| `criarSala` | Criar uma sala nova (gera o código de 6 caracteres) e entrar como anfitrião. |
| `entrarSala` | Entrar numa sala existente pelo código ou pelo link `?sala=CODIGO`. |
| `sairSala` | Sair da sala atual. |
| `definirPronto` | Marcar/desmarcar “estou pronto” no lobby. |
| `comecarPartida` | Anfitrião inicia a partida a partir do lobby. |
| `responder` | Enviar a alternativa escolhida na rodada atual. |
| `reagir` | Enviar uma reação (respeitando o resfriamento anti-spam). |
| `avancarRodada` | Anfitrião avança para a próxima rodada/estado. |
| `revanche` | Anfitrião inicia uma nova partida na mesma sala após o pódio. |

### Eventos que o cliente recebe

Para cada ação, há o **evento recebido equivalente**, que atualiza a tela de todos os aparelhos ao mesmo tempo: sala criada, jogador entrou, jogador saiu, jogador pronto/não pronto, partida começou, resposta registrada, reação recebida, rodada avançou (com o novo estado da máquina de estados), revanche iniciada — além dos eventos de mudança de estado da sala (contagem, tocando, respondendo, reveal, placar parcial, pódio).

### Transporte de hoje: simulação local

Hoje essa interface está ligada a um **transporte local de prévia**: tudo acontece dentro do próprio navegador, sem rede, e **só com pessoas de verdade** — nada de jogador de exemplo/bot entrando, ficando pronto, respondendo ou reagindo (regra do Fábio, também para a parte 2). Sozinho, o lobby fica em estado de espera convidando a compartilhar código/link; o fluxo (lobby → pódio → revanche) dá para ver com quem está no aparelho.

Trocar a simulação por um servidor real, no futuro, deve significar **trocar só a implementação do transporte**, mantendo a mesma interface de eventos — a interface do jogo não muda.

## Proposta de servidor (NÃO implementada)

> ⚠️ **Isto é uma proposta de desenho, não algo que exista.** Nada abaixo está implementado, ligado ou testado. É o caminho cogitado para quando o multiplayer real for feito.

A proposta é usar o **Supabase** como backend, de uma destas formas (a decidir na implementação):

- **Tabelas + Realtime:** tabelas `salas`, `jogadores` e `respostas`, com os clientes assinando as mudanças via Supabase Realtime; ou
- **Realtime broadcast + presence:** eventos efêmeros por broadcast no canal da sala, com presence para saber quem está conectado, sem gravar cada resposta em tabela.

Pontos do desenho proposto:

- **Autoridade do anfitrião** — o aparelho do anfitrião (TV ou celular) é quem comanda as transições de estado (começar, avançar rodada, revanche); os demais clientes só reagem aos eventos. Isso evita estados divergentes entre aparelhos.
- **Sincronização de tempo por timestamp do servidor** — contagem, início do trecho e prazo de resposta são ancorados em timestamps do servidor, para todos os aparelhos avançarem juntos mesmo com relógios locais diferentes.
- **Reconexão** — se um jogador cair (fechar o navegador, perder o sinal), ele pode voltar à mesma sala e retomar o lugar e o placar, em vez de virar um jogador novo.
- **Entrada atrasada como espectador** — quem entrar com a partida já em andamento assiste como espectador até a próxima partida/revanche, sem bagunçar a rodada atual.
- **Saída do anfitrião e migração** — se o anfitrião sair ou cair, o papel de anfitrião migra para outro jogador presente (ou a sala é encerrada de forma limpa, a decidir), para a partida não travar.
- **Limpeza de salas expiradas** — salas abandonadas/expiradas são apagadas automaticamente depois de um tempo, para não acumular lixo no banco.

## Biblioteca de pacotes e sincronização

Desde a v2.3 a biblioteca local é organizada em **pacotes estilo DLC**
(máx. 500 músicas por pacote, importação de até 1.000 por vez, prévia
escolhendo pacotes e músicas, ativar/desativar sem apagar), guardada em
IndexedDB. O desenho da **biblioteca compartilhada** no Supabase — se um
importa, aparece para o outro, com login do EMOHOUSE e TV entrando pelo
código sem logar — está em [`SINCRONIZACAO.md`](SINCRONIZACAO.md) e entra
na mesma fase do multiplayer real, antes dos arquivos DLC grandes.

## Resumo do que falta

1. Implementar o transporte real sobre Supabase (tabelas ou broadcast+presence) atrás da mesma interface de eventos.
2. Sincronização de tempo e autoridade do anfitrião funcionando entre aparelhos reais.
3. Reconexão, espectador atrasado, migração de anfitrião e limpeza de salas.
4. Teste com aparelhos de verdade (TV + celulares) antes de anunciar como multiplayer real.

Até lá, o que existe é a prévia local descrita acima — e ela é rotulada como prévia dentro do próprio app.

## Regras do Fábio (2026-12-19) — valem para as partes 2 e 3

- **Sem jogador de teste, sem bot**: lobby e partida só com pessoas de verdade; sozinho, estado de espera convidando a compartilhar código/link, sem fingir companhia.
- **Sem seletor "ver como TV/celular/anfitrião"** (removido na 2.6.1): o papel de cada tela vem da **modalidade escolhida + forma de entrada** — quem cria a sala é anfitrião, quem entra pelo código/link no celular é jogador, a tela da TV é a modalidade com TV (parte 3). Ninguém troca de papel na mão.
