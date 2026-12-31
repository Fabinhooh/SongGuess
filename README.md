# SongGuess

Jogo web de adivinhar músicas ouvindo um trecho. Versão 4.1, publicado via GitHub Pages:

**https://fabinhooh.github.io/SongGuess/**

Repositório: `Fabinhooh/SongGuess`

Perfis, configurações e conquistas ficam no `localStorage` do navegador, e a **biblioteca de pacotes/músicas fica no IndexedDB** (aguenta vários pacotes acumulados sem estourar o teto do `localStorage`). Não é preciso conta para jogar: sem login, você joga como **convidado**, só neste aparelho. Desde a **2.4 (Supabase parte 1)**, quem entra com a **conta da casa (mesmo e-mail/senha do EMOHOUSE)** sincroniza a biblioteca de pacotes com a casa — se um importa, aparece para o outro. Ativação passo a passo em [`SUPABASE-ATIVACAO.md`](SUPABASE-ATIVACAO.md); desenho completo em [`SINCRONIZACAO.md`](SINCRONIZACAO.md). Desde a **2.7 (Supabase parte 2)**, o **multiplayer sem TV é real**: sala com código/link/QR, outro celular entra e joga a mesma partida em tempo real (ativação em [`SUPABASE-ATIVACAO.md`](SUPABASE-ATIVACAO.md)). Desde a **3.0 (parte 3)**, a **TV participa de verdade**: ela entra pelo código sem logar, toca o áudio e mostra o jogo em tela grande — e o papel é do aparelho: a TV pode jogar como jogadora e um celular pode ser a tela da sala.

## Entrar: conta da casa ou convidado (2.6.1)

A tela inicial mostra as duas opções **lado a lado**:

- **🏠 Com conta da casa** — mesmo e-mail e senha do **EMOHOUSE** (com olhinho para mostrar a senha e "Esqueci minha senha"). Entra **direto, sem colocar nome nem criar perfil**: nome e foto vêm da conta da casa, e a biblioteca de músicas é compartilhada. Em Configurações → Perfil dá para trocar para **apelido e foto só do jogo** (a conta da casa não muda). "Trocar de usuário" e "Sair da conta" ficam no cartão da conta.
- **🎧 Sem login (convidado)** — joga só neste aparelho, sem sincronizar. O perfil local com nome e foto é **só para quem entra sem login**.

Sem conta ainda? **"Criar conta (com convite)"** usa o mesmo convite do EMOHOUSE (código de uso único, vale 7 dias): quem é da casa gera em Configurações → Perfil → **"Gerar convite"** e manda o código ou o link (`?convite=CODIGO`). Sem convite, **"Pedir convite / acesso à casa"** envia um pedido que alguém da casa aprova; guarde o código de acompanhamento para consultar em "Já pedi acesso" e pegar seu convite. Se o servidor ainda não tiver os SQLs de convites/solicitações do EMOHOUSE, a tela avisa com o passo exato — ver [`SUPABASE-ATIVACAO.md`](SUPABASE-ATIVACAO.md).

## Como jogar

### Single player

1. Escolha o filtro das músicas: tudo misturado, por gênero, por artista, por década, idioma, playlist/tag ou **pacote (DLC)** — só entram músicas de pacotes ativos.
2. Ajuste a quantidade de músicas, a **duração do trecho (5 a 30 segundos)** e, se quiser, um preset de dificuldade (Fácil 20s, Normal 15s, Hardcore 5s).
3. Ouça o trecho e tente adivinhar.

Há dois modos de resposta:

- **Alternativas** — escolha entre 4 opções (1 certa e 3 erradas).
- **Digitar nome** — escreva a resposta (com tolerância a acentos e erro leve de digitação, e sugestões enquanto digita).

E o **formato da resposta** (2.5), nas configurações, na tela de montar a partida e no lobby do multiplayer (o anfitrião escolhe e vale para todos):

- **🎵 Só nome da música** — o padrão novo: as alternativas mostram só o título, sem o artista entregar a resposta.
- **🎤 Só nome do artista** — as alternativas mostram só quem canta.
- **🎵🎤 Música + artista** — título e artista juntos, o jeito mais fácil.

As alternativas erradas acompanham o formato (só-artista = outros artistas; só-música = outros títulos) e o jogo **nunca monta uma rodada ambígua**: mesmo título de outra música, mesmo artista em duas opções e variações com "feat.", acento ou versão (remaster, live…) contam como iguais e ficam de fora — se uma música não tiver 3 erradas sem ambiguidade, ela é pulada na montagem da partida. No reveal, aparece a resposta completa ("Era: música — artista") — a opção **👀 Revelar a música correta** (ligada por padrão, no single e no multiplayer) pode desligar isso: aí só aparece quem acertou/errou e o placar, sem destacar a alternativa certa nem desborrar a capa. Com a pontuação ligada, os formatos só-música e só-artista valem **+10%** de pontos. Presets: Fácil = música + artista, Normal e Hardcore = só nome da música.

Recursos da partida:

- **Modo da capa** — escolha nas configurações: capa visível; borrada que revela ao responder (padrão); borrada sempre, até no reveal; ou sem capa. Nos modos borrados dá para ajustar a intensidade do borrão. Os presets já vêm com um modo: Fácil = visível, Normal = borrada que revela, Hardcore = sem capa.
- **Avanço depois de responder (4.0)** — liga/desliga + **1 a 15 segundos**, padrão **10s ligado** (tempo de ver a capa, quem canta e a correta); desligado é manual, só avança no botão Próxima. Fica no perfil (Configurações), na montagem da partida e no lobby (anfitrião manda). Quem tinha tempo salvo mantém; manual antigo vira desligado.
- **Ouvir de novo** — limite configurável por rodada (só uma vez, +1, +2, +3 ou sem limite).
- **Pontuação opcional** — pode jogar com pontos (acertos mais rápidos valem mais; formato só-música/só-artista dá +10%) ou só por diversão, sem placar.
- **Presets de dificuldade** — conjuntos prontos de duração do trecho, tempo para responder e dicas, do mais fácil ao mais difícil; tudo continua ajustável manualmente depois de escolher um preset.
- No fim, uma tela de resultados mostra os acertos, erros e o placar, com opção de copiar o resultado para compartilhar.

### Fontes de áudio (2.6)

Cada música tem uma **fonte principal** e pode ter **reservas**. Na partida, o jogo tenta nesta ordem — **YouTube → prévia da loja → MP3 direto** — sempre com a tela "Preparando a música…" e o cronômetro parado até alguma fonte começar a tocar. Se todas falharem, a música é pulada sem contar como erro, como já era.

### 1. YouTube testado (sempre)

Nem todo vídeo pode tocar dentro de outro site: o dono pode **desativar a incorporação**, e há bloqueio por região, direitos autorais, vídeo removido/privado e restrição de idade. Por isso o SongGuess **testa o vídeo antes da partida** — ao importar (selos na prévia), ao cadastrar/editar no Admin e no botão **🔎 Testar biblioteca**:

- **✅ toca incorporado** — o vídeo aceita tocar dentro do jogo.
- **⚠️ bloqueado** — o dono não deixa tocar dentro de outros sites (ou o vídeo é privado/removido). Dá pra importar/salvar mesmo assim: com as reservas ligadas, a partida toca pela reserva. O melhor conserto continua sendo trocar o link por outro vídeo da mesma música.
- **❔ não testado** — não deu pra confirmar agora (sem conexão, por exemplo).

O teste usa o oEmbed público do YouTube, sem chave de API. Limites honestos: ele não distingue "vídeo privado" de "incorporação desativada", e um bloqueio só por região pode passar no teste e falhar na partida — é para isso que as reservas existem.

### 2. Prévia da Apple/Deezer (reserva, você decide)

As lojas de música oferecem uma **prévia oficial e gratuita de ~30 segundos** de cada faixa, sem anúncio e sem bloqueio de incorporação. Como o trecho do jogo é de 5 a 15 segundos, a prévia cobre com folga. Detalhe: o ponto inicial é o que a loja escolheu — o `inicio_segundos` (da música inteira) não se aplica à prévia, que toca do começo dela.

**YouTube como na 3.0 + fonte principal escolhível (3.3.2):** Fábio relatou que o YouTube "não tá mais pegando nem com anúncio nem sem" e mandou voltar ao comportamento da 3.0, tudo junto com o seletor de fonte numa versão só. Arqueologia commit a commit (3.0→3.3.1): 3.0.1/3.0.2 não tocaram o áudio; 3.1 só passou opções da partida ao motor (autoplay/fontes do anfitrião); 3.2 não tocou o motor; a 3.3 trouxe cue/0×0 + **detecção de anúncio** (`getVideoData().video_id` diferente segurava o começo/vigia e estendia o watchdog até 90s); a 3.3.1 reverteu o cue mas **manteve a detecção** e trocou a liberação de som por keepalive permanente + chamada no clique do anfitrião. A 3.3.2 remove a detecção de anúncio e o keepalive, restaura a liberação de som da 3.0 (oscilador curto no gesto da TV) e mantém `loadVideoById` direto do ponto inicial, player 1×1, vigia de tempo avançando, empurrões de play e watchdog simples de 15s — o caminho de reprodução da 3.0. Teoria do Fábio, registrada: quem bloqueava os anúncios era o **Brave**. Junto, **fonte principal escolhível**: ▶️ YouTube (**padrão**), 🍎 Apple/iTunes, 🎧 Deezer ou 🔗 MP3 direto — preferência no perfil (Configurações → Jogo), troca só da partida no single, anfitrião escolhe no lobby valendo para todos (jogadora/TV veem no resumo, quem toca obedece). Principal falhou → reservas ligadas tentam em seguida, sem contar erro nem gastar trecho; selo discreto na rodada mostra de onde está tocando. Apple e Deezer são buscados/cacheados separados (a prévia da loja é trecho de ~30s sem anúncio, sem ponto inicial exato); MP3 direto só quando há `mp3_url` cadastrado, senão cai para reserva com aviso. O padrão continua YouTube até o Fábio dizer o contrário depois de testar.

- **Interruptor:** Configurações → Jogo → **"🎧 Prévia da Apple/Deezer como reserva"** (ligado por padrão; desligado, o jogo nem tenta).
- **Sem cadastrar nada:** se a música não tiver `preview_url`, o jogo procura sozinho pelo título e artista nas APIs públicas da Apple (iTunes Search) e do Deezer quando a reserva for necessária, confere se o resultado é mesmo aquela música e guarda o link na biblioteca para as próximas partidas.
- **Cadastrando na mão:** campo `preview_url` no JSON/CSV ou no Admin → Músicas. Para pegar o link: busque a música na API pública da Apple (`https://itunes.apple.com/search?term=ARTISTA+MUSICA&media=music&entity=song&country=BR`) e copie o `previewUrl` do resultado certo; ou na do Deezer (`https://api.deezer.com/search?q=ARTISTA MUSICA`) e copie o `preview`. São links diretos de áudio (`.m4a`/`.mp3`), não a página da loja.

### 3. MP3 direto (reserva, você decide)

Um link seu para o arquivo de áudio, tocado se o YouTube e a prévia falharem (ou como fonte principal, com `provedor: "mp3"`).

- **Interruptor:** Configurações → Jogo → **"💾 MP3 direto como reserva"** (ligado por padrão; desligado, o jogo nem tenta — o MP3 que é a fonte principal continua tocando).
- **Como adicionar:** campo `mp3_url` no JSON/CSV ou no Admin → Músicas, com a URL direta do arquivo (precisa abrir o áudio direto no navegador, sem página no meio).

Exemplo completo em JSON, com as três fontes:

```json
{
  "titulo": "Exemplo Nacional",
  "artista": "Artista Exemplo",
  "genero": "MPB",
  "ano": 1998,
  "idioma": "pt-BR",
  "provedor": "youtube",
  "audio_url": "https://www.youtube.com/watch?v=ID_DO_VIDEO",
  "inicio_segundos": 42,
  "preview_url": "https://audio-ssl.itunes.apple.com/exemplo.m4a",
  "mp3_url": "https://exemplo.com/reserva.mp3",
  "imagem_capa": "https://exemplo.com/capa.jpg",
  "opcoes_erradas": ["Outra Música - Outro Artista", "Mais Uma - Alguém", "Terceira Opção - Banda Exemplo"]
}
```

Arquivos antigos, sem `preview_url`/`mp3_url`, continuam importando igual — e a exportação (JSON e CSV) já inclui os campos novos. Na biblioteca sincronizada da casa, as reservas sobem junto se o SQL opcional [`schema-supabase-songguess-fontes.sql`](schema-supabase-songguess-fontes.sql) tiver sido rodado; sem ele, valem só neste aparelho e nada quebra.

## Multiplayer real sem TV (2.7) e com TV (3.0)

Partida de verdade entre aparelhos: quem **cria a sala** é o anfitrião (a música toca no celular dele, com as fontes de reserva) e quem **entra pelo código de 6 caracteres, link `?sala=CODIGO` ou QR** no outro celular é jogador. **Sem jogador de teste, sem bot** (regra do Fábio): sozinho, o lobby espera e convida a compartilhar. **Papel = modalidade + forma de entrada**, sem seletor "ver como". Logado com a conta da casa entra direto com nome/foto da conta (ou apelido do jogo); **convidado sem login entra só com o nome** — as salas passam por funções seguras no servidor que conferem código + token do aparelho, sem abrir a biblioteca da casa.

No lobby, o anfitrião escolhe e vale para todos — **paridade completa com o single player (3.1)**: rodadas (1–100), filtro de músicas (tudo misturado, gênero, artista, década, idioma, playlist/tag ou pacote), **dificuldade (preset Fácil/Normal/Hardcore/Personalizado)**, **duração do trecho de 5 a 15 segundos (padrão 15s)**, modo de resposta, **formato da resposta (só música — padrão —, só artista ou música + artista)**, **modo da capa e intensidade do borrão**, **dica de gênero**, **pontuação ligada/desligada** (desligada, vale só acertos), **tocar automaticamente ligado/desligado** (desligado, quem toca o áudio aperta “Tocar trecho”), **avanço depois de responder liga/desliga + 1 a 15 segundos (padrão 10) ou manual pelo anfitrião**, **quantas vezes pode tocar de novo por rodada** (0, +1, +2, +3 ou sem limite; o botão fica em quem toca o áudio), **ocultar músicas com problema**, **fontes de áudio de reserva** (prévia Apple/Deezer e MP3 direto), **👀 revelar a música correta** (ligado por padrão; desligado, o reveal só mostra quem acertou/errou e o placar) e **⏳ tempo para responder** (padrão: **sem limite** — o fim do trecho não encerra a rodada; as alternativas ficam abertas até todos responderem ou desistirem; com limite de 15–120s ligado, a contagem aparece para todos e tocar de novo empurra o prazo). As opções da partida nascem das configurações do anfitrião. **Volume, efeitos sonoros, vibração e tema são pessoais**: cada jogador ajusta no próprio aparelho, no lobby (“Minhas opções”) ou durante a partida (botão ⚙️), sem afetar os outros. Quem entra vê o resumo completo das opções da partida no lobby. Se o filtro tiver menos músicas que as rodadas pedidas, a partida usa só as músicas do filtro, sem repetir. A fila respeita filtro, regras anti-ambiguidade e o veto do anfitrião; os dados da rodada viajam na sala, então convidado sem biblioteca joga igual — e título/artista/resposta certa só aparecem no reveal.

**"Estou pronto"** é opção do anfitrião e **nasce ligado**: cada jogador tem o botão, o lobby mostra quem já está pronto e o **Iniciar só libera com todos prontos** (com o nome de quem falta). Com todos prontos, o anfitrião escolhe: **confirmar para começar (padrão)** ou **começar automaticamente com contagem** visível para todos (5 a 30s, padrão 10s; desfazer o pronto, entrar/sair alguém ou o anfitrião cancelar interrompe a contagem). Desligando a exigência, some o botão de pronto e a sala avisa: *"Não precisa avisar que está pronto — o anfitrião decide quando iniciar a partida."*

Durante a partida: mesma música e alternativas para todos (ordem embaralhada diferente em cada celular), loading "Preparando a música…" para todos e respostas/timers só liberam quando o áudio começa no celular do anfitrião, reveal simultâneo com "Era: música — artista", quem acertou/errou, placar ao vivo, pódio, revanche na mesma sala e **10 reações em 2 fileiras de 5** (❤️ 🥰 😃 🎤 💃 / 👍 👎 😢 😤 🤔) aparecendo nos outros aparelhos, com resfriamento anti-spam. Recarregar a página volta para a mesma sala/lugar; se o anfitrião sair, a sala encerra com aviso (se ele recarregar no meio da partida, idem — a fila e o áudio viviam no aparelho dele); salas expiram em algumas horas e são limpas sozinhas. A sincronização usa leitura da sala a cada 1s (simples e confiável sem SDK), então ver o outro entrar/responder/reagir pode levar ~1s. Desenho completo em [`MULTIPLAYER.md`](MULTIPLAYER.md).

## PWA instalável

O SongGuess é um PWA: no celular ou no computador, use a opção **“Adicionar à tela inicial” / “Instalar aplicativo”** do navegador para instalar e abrir como aplicativo, em tela cheia e com ícone próprio.

## Importação de músicas

Na área Admin é possível importar pacotes/músicas em **JSON** ou **CSV**, além de exportar a biblioteca nos mesmos formatos (JSON sai no formato de pacotes; CSV sai com a coluna `pacote`).

A importação sempre mostra uma **prévia em dois níveis** antes de gravar: primeiro a lista de **pacotes** do arquivo (quantidade, anos/décadas, gêneros/idiomas, novas/duplicadas/erros), com checkbox para escolher quais pacotes entram; dentro de cada pacote, dá para expandir, buscar e **escolher quais músicas entram**. Músicas **duplicadas são detectadas pelo mesmo vídeo/link** — importar de novo não cria cópia: a música existente só ganha o vínculo com o novo pacote, e a prévia mostra em qual pacote ela já está.

### Pacotes (DLC)

A biblioteca é organizada em **pacotes de músicas**, como DLCs: as 30 músicas iniciais são o *Pacote padrão*, músicas cadastradas na mão vão para *Minhas músicas*, e cada importação traz um ou mais pacotes novos. Na aba **Admin → 📦 Pacotes** dá para ver a biblioteca (quantidade, anos, gêneros, origem), **ativar/desativar** um pacote sem apagar (desativado sai do sorteio e dos filtros), excluir com desfazer, renomear e exportar o pacote em JSON. A lista de músicas tem busca, filtro por pacote e paginação com **10, 20, 30, 50 ou 100 músicas por página (padrão 50)**, lembrando a escolha neste aparelho/perfil (3.1). Na **3.2 (polimentos)** a lista também **ordena** por nome (música + artista), música (só título), artista, ano ou gênero, crescente ou decrescente, e **filtra pelo estado**: ✅ funcionam (sem problema conhecido), ⚠️ com alerta (a fonte principal falhou/bloqueou, mas a prévia ou o MP3 reserva cobre) e ❌ não funcionam (sem fonte que toque), com contagens — tudo combinando com busca, pacote e paginação, e lembrando a escolha.

**PIN por perfil (3.2):** perfil local/convidado pode ter um PIN opcional de 4 a 8 números (Meu perfil → PIN deste perfil): ao trocar para esse perfil, o jogo pede o PIN. Quem entra com a conta da casa não precisa. Esqueceu o PIN? Na tela do PIN, "Esqueci meu PIN" zera só o PIN com confirmação forte (digitar ZERAR PIN) — perfil e conquistas ficam, ninguém fica trancado para sempre. O PIN é uma trava de conveniência neste aparelho e não viaja em backup/exportação.

**Histórico e ranking (3.2):** partidas single e multiplayer ficam registradas (data, modo, músicas, acertos, pontos e vencedor) na tela **🏆 Histórico e ranking**, com totais por jogador e o confronto direto de quem mais jogou multiplayer junto (ex.: Fábio × Bruna). Logado com a conta da casa e com o SQL do polimento rodado, o histórico sincroniza entre os aparelhos; convidado fica só neste aparelho. Zerar dados apaga o histórico deste aparelho (o da casa não é apagado pelo zerar).

**Admin da casa (3.2):** com o SQL do polimento rodado, quem é admin da casa (Fábio e Bruna, semeados dos membros atuais) também pode excluir pacote compartilhado, digitando o nome do pacote — antes era só quem importou. Sem o SQL, vale a regra antiga e o jogo avisa.

**Limites:** cada pacote tem no máximo **1.000 músicas** e uma importação aceita até **1.000 músicas no total** — ou seja, um pacote de 1.000 entra inteiro sozinho; vários pacotes no mesmo arquivo somam até 1.000 (ex.: 600+400 entra, 600+500 é recusado). Arquivo maior que isso é recusado com aviso para dividir em partes — os pacotes se somam na biblioteca a cada importação. Pacotes antigos (500 ou menos, JSON/CSV) importam igual.

Formato JSON de pacotes (um arquivo pode trazer vários):

```json
{
  "pacotes": [
    {
      "id": "emocore-anos-2000",
      "nome": "Emocore Anos 2000",
      "descricao": "Clássicos do emocore dos anos 2000",
      "autor": "Fábio",
      "versao": "1",
      "capa": "https://exemplo.com/capa-do-pacote.jpg",
      "musicas": [
        { "titulo": "Exemplo", "artista": "Banda Exemplo", "genero": "Emocore",
          "ano": 2003, "idioma": "en", "tags": ["emocore"],
          "provedor": "youtube", "audio_url": "https://www.youtube.com/watch?v=ID_DO_VIDEO",
          "inicio_segundos": 42, "imagem_capa": "https://exemplo.com/capa.jpg" }
      ]
    }
  ]
}
```

Campos do pacote: `id` (estável; reimportar o mesmo `id` atualiza o pacote e soma as músicas escolhidas), `nome`, `descricao`, `autor`, `versao`, `capa` e `musicas`. Todos opcionais exceto `nome`/`musicas` na prática — sem `id`, o jogo gera um.

**Compatibilidade:** o JSON antigo (array de músicas ou `{ "musicas": [...] }`) e o CSV antigo continuam importando — viram um pacote avulso com nome derivado do arquivo, que dá para renomear depois. No CSV, a coluna opcional **`pacote`** agrupa as linhas em pacotes pelo nome.

### Campos de uma música

Todos os campos são opcionais, **exceto `titulo`, `artista` e um link de áudio** (`audio_url`, ou uma reserva `preview_url`/`mp3_url`).

| Campo | Tipo | Descrição |
|---|---|---|
| `id` | texto | Identificador único da música. Se faltar, o jogo gera um. |
| `titulo` | texto | **Obrigatório.** Título da música. |
| `artista` | texto | **Obrigatório.** Artista ou banda. |
| `genero` | texto | Gênero musical (ex.: `"Pop"`, `"Rock"`, `"MPB"`). |
| `ano` | número | Ano de lançamento (ex.: `1998`). A década é derivada automaticamente para o filtro por década. |
| `idioma` | texto | Idioma da música (ex.: `"pt-BR"`, `"en"`, `"es"`). |
| `tags` | array de textos | Tags/playlists às quais a música pertence (ex.: `["favoritas", "festa"]`). |
| `provedor` | texto | `"youtube"` ou `"mp3"`. Se faltar, o jogo tenta deduzir pelo link. |
| `audio_url` | texto | Fonte principal. Para YouTube: o ID do vídeo **ou** o link completo do YouTube (o jogo extrai o ID). Para MP3: a URL direta do arquivo de áudio. Pode faltar se houver `preview_url` ou `mp3_url`. |
| `inicio_segundos` | número | Segundo em que o trecho começa a tocar (ex.: `42`). Padrão: `0`. |
| `imagem_capa` | texto | URL da imagem da capa (exibida conforme o modo da capa escolhido). |
| `opcoes_erradas` | array de 3 textos | Alternativas erradas no formato `"Título - Artista"`. Se faltar, o jogo gera as opções erradas a partir do próprio banco. |
| `preview_url` | texto | **Reserva (opcional).** Link da prévia oficial de ~30s da Apple/iTunes ou do Deezer. Se faltar, o jogo procura sozinho pelo título e artista quando precisar (e guarda o resultado). Ver "Fontes de áudio". |
| `mp3_url` | texto | **Reserva (opcional).** URL direta de um MP3 seu, tocada se o YouTube e a prévia falharem. Ver "Fontes de áudio". |

### JSON (formato antigo, sem pacotes)

Além do formato de pacotes acima, o JSON aceito continua sendo um **array de músicas** ou um **objeto** com a chave `musicas` (vira um pacote avulso):

```json
{
  "musicas": [
    {
      "id": "exemplo-1",
      "titulo": "Exemplo Nacional",
      "artista": "Artista Exemplo",
      "genero": "MPB",
      "ano": 1998,
      "idioma": "pt-BR",
      "tags": ["favoritas", "anos-90"],
      "provedor": "youtube",
      "audio_url": "https://www.youtube.com/watch?v=ID_DO_VIDEO",
      "inicio_segundos": 42,
      "imagem_capa": "https://exemplo.com/capa.jpg",
      "opcoes_erradas": [
        "Outra Música - Outro Artista",
        "Mais Uma - Alguém",
        "Terceira Opção - Banda Exemplo"
      ]
    },
    {
      "titulo": "International Example",
      "artista": "Example Artist",
      "genero": "Pop",
      "ano": 2015,
      "idioma": "en",
      "tags": ["festa"],
      "provedor": "mp3",
      "audio_url": "https://exemplo.com/musica.mp3",
      "inicio_segundos": 10
    }
  ]
}
```

Na segunda música, sem `id`, `imagem_capa` e `opcoes_erradas`, o jogo gera o `id`, joga sem capa e monta as alternativas erradas do banco.

### CSV

O CSV usa **ponto e vírgula (`;`)** como separador, com esta linha de cabeçalho:

```
pacote;id;titulo;artista;genero;ano;idioma;tags;provedor;audio_url;inicio_segundos;imagem_capa;erro1;erro2;erro3;preview_url;mp3_url
```

- `pacote` (opcional): nome do pacote daquela linha; linhas com o mesmo nome formam um pacote. Sem a coluna, o arquivo inteiro vira um pacote avulso.

- `tags`: várias tags na mesma célula, separadas por **vírgula** (ex.: `favoritas,anos-90`).
- `erro1`, `erro2`, `erro3`: as três opções erradas, cada uma no formato `Título - Artista`. Podem ficar vazias; nesse caso o jogo gera do banco.
- `preview_url` e `mp3_url` (opcionais, 2.6): as fontes reserva da música — ver "Fontes de áudio". Podem ficar vazias.
- O **formato antigo**, sem as colunas `ano`, `idioma`, `tags`, `preview_url` e `mp3_url`, continua aceito.

Exemplo:

```csv
pacote;id;titulo;artista;genero;ano;idioma;tags;provedor;audio_url;inicio_segundos;imagem_capa;erro1;erro2;erro3;preview_url;mp3_url
MPB Clássica;exemplo-1;Exemplo Nacional;Artista Exemplo;MPB;1998;pt-BR;favoritas,anos-90;youtube;https://www.youtube.com/watch?v=ID_DO_VIDEO;42;https://exemplo.com/capa.jpg;Outra Música - Outro Artista;Mais Uma - Alguém;Terceira Opção - Banda Exemplo;https://audio-ssl.itunes.apple.com/exemplo.m4a;https://exemplo.com/reserva.mp3
Pop Internacional;;International Example;Example Artist;Pop;2015;en;festa;mp3;https://exemplo.com/musica.mp3;10;;;;;;
```

## Multiplayer

O desenho completo do multiplayer — papéis, código de sala, máquina de estados, reações e o transporte real sobre o Supabase — está em [`MULTIPLAYER.md`](MULTIPLAYER.md). A sincronização da biblioteca de pacotes entre usuários (se um importa, aparece para o outro) está desenhada em [`SINCRONIZACAO.md`](SINCRONIZACAO.md). Resumo honesto: **multiplayer sem TV é real desde a 2.7** (parte 2) e **com TV desde a 3.0** (parte 3).

### Atualização de pacote, veto e link quebrado (2.3)
- **Reimportar pacote com o mesmo `id`** mostra o **diff** na prévia: músicas novas, alteradas (mesmo link, dados diferentes) e removidas em relação ao instalado, com a versão instalada → versão do arquivo. Você escolhe **aplicar a atualização** ou **manter a atual**; nada duplica. Removida sai do pacote e, se só estava nele, sai da biblioteca.
- **Veto pessoal 🚫**: no reveal e na lista do Admin, “não quero esta” tira a música do sorteio **daquele perfil**, sem apagar do pacote. Rever e desvetar em Meu Perfil → Músicas vetadas.
- **Link quebrado ⚠️**: se o vídeo/MP3 falhar ou não começar em 15 segundos, o jogo avisa, marca a música **com problema** na biblioteca (selo no Admin, botão ✔️ para desmarcar) e **pula para outra sem contar como erro** — no multiplayer, na tela que toca o áudio. Nas configurações, “Ocultar músicas com problema” (ligado por padrão) tira essas do sorteio.
- **Zerar dados** cobre tudo, por categoria com contagens: biblioteca inteira (volta ao pacote padrão), só pacotes importados, só músicas manuais, vetos, marcas de problema, histórico, perfis e conquistas, configurações/temas, regras/conquistas do Admin e “tudo”. Backup completo antes, confirmação em modal.


### Conta da casa e biblioteca sincronizada (2.4 — Supabase parte 1)

- **Login opcional** com e-mail/senha do EMOHOUSE, com olhinho de mostrar/esconder a senha, **"Esqueci minha senha"** (e-mail com link que volta para o jogo para definir a nova senha), **convidado** sem conta, **trocar de usuário**/sair sem apagar dados locais e sessão lembrada no aparelho. Erros em português claro, sem diálogos nativos.
- Logado, **pacote importado sobe para a biblioteca compartilhada da casa** e os pacotes da casa descem para o aparelho (abertura do jogo + conferência a cada ~1 minuto + botão Sincronizar). Duplicadas mesclam sem copiar.
- **Ativar/desativar pacote é preferência de cada usuário**; veto, marca de problema, perfil e configurações continuam locais.
- **Excluir pacote da casa**: só quem importou, digitando o nome para confirmar. **Zerar dados continua 100% local** e nunca apaga o compartilhado.
- Se o SQL ainda não foi rodado no Supabase, o jogo avisa o passo que falta e segue funcionando local. Ativação: [`SUPABASE-ATIVACAO.md`](SUPABASE-ATIVACAO.md) + [`schema-supabase-songguess.sql`](schema-supabase-songguess.sql).


### Formato da resposta e loading da música (2.5)

- **Formato da resposta** configurável (single salvo por perfil; no multiplayer o anfitrião escolhe no lobby e vale para todos): **só nome da música (padrão)**, **só nome do artista** ou **música + artista**. Vale nas alternativas e no modo digitar, com regras anti-ambiguidade (ver "Como jogar").
- **Loading "Preparando a música…"**: enquanto o trecho não começa a tocar de verdade, a tela mostra a animação com a logo e as ondinhas, as respostas ficam travadas e **o cronômetro do trecho não anda** — quando o som entra, o trecho toca inteiro, do ponto inicial. Vale para YouTube e MP3, no single e no multiplayer (TV, celular do anfitrião e celular de jogador mostrando o estado "preparando"). A espera máxima é de **15 segundos**: passou disso (ou o player deu erro), a música é marcada com problema e pulada sem contar como erro, como já era.

#### Por que algumas músicas não tocam no YouTube — e por que algumas demoram?

Nem todo vídeo do YouTube pode tocar dentro de outro site. O dono do vídeo pode **desativar a incorporação** (o famoso "assistir no YouTube"), e também há **bloqueio por região**, **restrição de direitos autorais**, **vídeo removido ou privado** e **restrição de idade** — nesses casos o player recusa e o SongGuess avisa, marca a música com ⚠️ e pula para outra, sem contar como erro seu. Para essas músicas, o jeito é trocar o link por outro vídeo da mesma música (Admin → editar) ou usar um MP3 direto.

Já a **demora para começar** é o player do YouTube carregando e buscando o vídeo na rede: em conexão lenta ou vídeo pesado, pode levar vários segundos (uns 10s acontece). Por isso o jogo agora espera com a tela de loading, sem gastar o trecho: o cronômetro só começa quando o som entra de verdade.

### Fontes de áudio com reserva (2.6)

- **YouTube sempre testado** antes da partida (importação, Admin e "Testar biblioteca"): ✅ toca incorporado · ⚠️ bloqueado · ❔ não testado. Vídeo bloqueado pode ficar na biblioteca.
- **Reservas que você liga/desliga** em Configurações → Jogo (ligadas por padrão): **prévia oficial Apple/Deezer** (~30s, busca automática por título+artista e cache na música) e **MP3 direto** (`mp3_url`). Ordem: YouTube → prévia → MP3, com loading e cronômetro parado até alguma fonte começar; só pula a música se todas falharem.
- Campos novos opcionais `preview_url`/`mp3_url` no JSON e no CSV, compatível com arquivos antigos. Detalhes em "Fontes de áudio".

### Acesso lado a lado, sem bot e correção do loading (2.6.1)

- **Tela de acesso** com as duas opções lado a lado (conta da casa × convidado), logado entrando direto com nome/foto da conta, apelido/foto só do jogo nas Configurações, criar conta com convite, pedir acesso e gerar convite — mesmo mecanismo do EMOHOUSE (ver "Entrar" acima).
- **Multiplayer sem jogador de teste/bot** e **sem seletor "ver como"**: papel vem da modalidade e da forma de entrada; sozinho, lobby em espera honesta.
- **Correção do loading preso** (relato no aparelho: músicas que tocavam ficavam em "Preparando a música…" e pulavam aos 15s): a causa provável era o `cueVideoById` assíncrono seguido de `seekTo`+`playVideo` imediatos, que o player descartava — o estado "playing" nunca vinha. Agora o trecho carrega com `loadVideoById` direto do ponto inicial, uma **vigia** detecta o tempo avançando mesmo se o evento se perder, empurrões de play aos 4s/9s tentam recuperar, e o loading tem botões **▶️ Tocar** e **⏭️ Pular** sempre à mão. Timeout de 15s só para vídeo realmente bloqueado/quebrado (aí entra a reserva ou pula sem contar erro). Diagnóstico discreto do último evento do player fica no Admin → Músicas.

### Multiplayer real, acesso redesenhado e reações (2.7)

- **Salas reais sem TV** no Supabase (`schema-supabase-songguess-salas.sql`): código/link/QR, lobby com pronto, opções do anfitrião valendo para todos, partida sincronizada com áudio no celular do anfitrião, reveal/placar/pódio/revanche, reações entre aparelhos, reconexão ao recarregar e limpeza de salas expiradas. Convidado sem login participa pelo código sem abrir a biblioteca da casa (tabelas fechadas, acesso só por funções que conferem código + token do aparelho). Sem o SQL rodado, o jogo avisa com o passo exato e o single/biblioteca seguem normais.
- **"Estou pronto" configurável, ligado por padrão**: ligado, Iniciar só libera com todos prontos (nome de quem falta); com todos prontos, anfitrião confirma (padrão) ou contagem automática de 5–30s (padrão 10s, cancelável por desfazer pronto/entrar/sair/anfitrião). Desligado, sem botão de pronto e aviso de que o anfitrião decide quando iniciar.
- **Tela de acesso redesenhada** (print do Fábio: "tá feio"): no celular, escolha segmentada 🏠 Conta da casa × 🎧 Sem login com um formulário respirando por vez; lado a lado só em tela larga. Textos curtos (explicação em "Como funciona?"), campos confortáveis sem placeholder cortado, botão proporcional e links secundários discretos.
- **10 reações em 2 fileiras de 5**: ❤️ 🥰 😃 🎤 💃 (carinho/aprovação) e 👍 👎 😢 😤 🤔 (opinião/zoeira), feliz agora é 😃.

### Com TV de verdade e papel do aparelho (3.0)

Marco do multiplayer completo. O anfitrião cria a sala **Com TV** no celular e a TV entra pelo **código, link `?sala=CODIGO&tv=1` ou QR, sem logar**: tela grande e legível de longe, com **botão grande para liberar o som** (exigência dos navegadores). A TV mostra lobby com código/QR grande, loading "Preparando a música…", capa no modo escolhido, alternativas grandes, quem já respondeu (sem vazar a certa), reveal simultâneo com "Era: música — artista", quem acertou/errou, placar ao vivo, reações voando na tela, pódio e revanche. O **áudio toca na TV** (com as fontes de reserva e o botão "Tocar de novo" nela); os celulares só respondem e reagem, com aviso de onde sai o som. Os timers só começam quando o áudio começa na TV — ela sinaliza, como o anfitrião fazia sem TV. A tela **não joga, não pontua e não conta no "todos prontos"**; quem configura e inicia continua sendo o anfitrião pelo celular.

**Papel do aparelho (desenho do Fábio, 2026-12-19):** "tela da sala" é um papel que qualquer aparelho assume ao entrar, não um aparelho específico. **Ninguém abre por padrão no multiplayer — nem a TV**: todo aparelho abre na página inicial normal (decisão do Fábio em 2026-12-19, 3.0.2); o papel é pré-seleção ao entrar numa sala e o aparelho **lembra o papel escolhido** (🎧 Jogador × 📺 Tela da sala, trocável na tela de entrada). A **TV pode jogar como jogadora** (responde pelo controle/clique, conta no pronto e pontua como pessoa) e um **celular pode ser a tela** (toca o áudio e mostra o jogo, sem pontuar). **Uma tela por sala**: se outra tentar entrar, o jogo oferece assumir com confirmação e a tela antiga sai do papel com aviso. Se a tela cair no meio, o anfitrião pode **continuar sem TV** (áudio volta ao celular dele) ou encerrar. Recarregar a tela volta para a mesma sala sem duplicar (só apertar liberar som de novo). **Nenhum SQL novo**: reaproveita as tabelas/funções das salas da parte 2.


**Som somente na tela da sala (3.3.3):** se existe uma tela da sala marcada (TV ou qualquer aparelho/usuário que entrou como tela) com o som liberado, a música sai **somente nela** — o anfitrião nunca toca por ser anfitrião, nem em paralelo, nem no replay, nem no reveal, nem como fallback silencioso. A presença da tela na sala manda no destino do áudio e corrige o estado do anfitrião na hora (inclusive após reconexão ou se a tela entrar numa sala criada sem TV, que é promovida para Com TV). O anfitrião só toca quando não há tela escolhida ou quando ele escolhe explicitamente “começar/continuar sem TV” no modal.


## Novidades da 3.6.9

- **Ouvir de novo direto por padrão** (pedido do Fábio): no multiplayer e no single, cada jogador clica no próprio celular e o trecho repete na hora, **sem votação** — o som continua saindo no destino (TV/tela ou anfitrião sem TV). Votação continua como opção do anfitrião no lobby; quem já configurou votação mantém a escolha.

## Novidades da 3.6.8

- **Mostrar pontuação ao compartilhar** (pedido do Fábio): liga/desliga nas Configurações, padrão ligado. Desligado, o texto compartilhado (single e multiplayer) traz só **Acertos, Erros e Desistências**, sem pontos. A opção **só aparece se a pontuação estiver ativa**; partida sem pontuação não mostra nem a opção nem pontos no texto.

## Novidades da 3.6.7

- **Bandeirinha 🏳️ no compartilhar**: no single, a grade de resultados usa 🏳️ para rodada desistida (🟩 acertou, 🟥 errou, 🏳️ desistiu) e e o texto traz **Acertos, Erros e Desistências**; no multiplayer, cada jogador do ranking compartilhado traz **Acertos, Erros e Desistências** (🏳️), com erros sem contar desistência em dobro. Igual ao placar, que já mostrava.

## Novidades da 3.6.6

- **"Encerrar a rodada" saiu** (decisão do Fábio): fazia a mesma coisa que todos desistirem. Saíram botão, votação, liga/desliga, limite e contador — do single, do perfil e das configurações da sala. Ficam **ouvir de novo**, **🏳️ desistir** (individual, sem votação; se todos desistirem, a rodada acaba e vai à próxima) e **⏭️ pular música** (votação no multiplayer, não conta, continua na mesma rodada). Salas e configurações antigas com campos de encerrar são ignoradas sem quebrar.

## Novidades da 3.6.5

- **Três coisas separadas** (decisão do Fábio): ⏭️ **pular música** troca a música sem contar (continua na mesma rodada, ex.: 1 de 10); 🏳️ **desistir** é só para o próprio jogador, sem votação, conta para quem desistiu e a partida vai à próxima rodada quando todos responderem/desistirem; 🛑 **encerrar a rodada** acaba a rodada para todos (votação >50% no multiplayer, direto no single), conta a rodada e vai à próxima música.
- **Encerrar com liga/desliga + limite 1–9999** (9999 = ilimitado, padrão 9999 ligado), mesmo padrão de pular/ouvir de novo — no perfil (Configurações), na montagem do single e nas configurações da sala (anfitrião). Contador de encerramentos usados/restantes visível na rodada; esgotado, o botão desabilita.
- **Placar mostra quem desistiu**: “🏳️ fulano desistiu” no placar/reveal e nas estatísticas da partida (acumulado “desistiu N vezes”), nos celulares e na TV; no single, estatísticas também mostram as desistências.

## Novidades da 3.6.4

- **Ouvir de novo de 1 a 9999 com liga/desliga**, igual aos pulos: desligado = sem ouvir de novo; ligado = 1–9999, e **9999 = ilimitado ∞**. **Por padrão, os dois nascem 9999 (ilimitado), ligados** — perfil novo, single e lobby; quem já configurou mantém a escolha salva. Valor 0 salvo (da 3.6.3) migra para desligado, guardando 9999 para quando religar.
- **Desistir ≠ encerrar a rodada**: **desistir** é individual e **sem votação** (só o próprio jogador fica "não respondeu"; os outros continuam). **Encerrar a rodada** é opção separada do multiplayer, por **votação** (mais de 50% encerra para todos e vai à próxima música). O anfitrião liga/desliga cada um nas configurações da sala; a interface explica a diferença. No single, desistir continua com opção de ter ou não.

## Novidades da 3.6.3

- **Ouvir de novo com número digitável** (9999 = ilimitado ∞), igual aos pulos, no perfil, no single e no lobby — com **liga/desliga** nos dois (pular e ouvir de novo): desligado, o número fica com opacidade de inativo e não dá para digitar. Os limites são separados e a interface diz isso ao lado de cada campo. Ilimitado antigo (99) migra para 9999. Contador sem redundância: "resta 1" / "restam 3" / ∞.
- **Alternativas no centro**: as 4 visíveis sem rolar no celular; textos informativos (áudio, fonte, contadores, votações) abaixo das alternativas.
- **🏆 Estatísticas da partida** no canto superior direito da rodada (acertos/erros/pontuação; no multiplayer, todos os jogadores), com configuração para mostrar ou não o botão e opção de aparecer na TV. Só rodadas concluídas — não vaza a resposta atual.
- **🏳️ Desistir da rodada** (antes "Encerrar rodada agora"): no single, liga/desliga nas configurações e na montagem. No multiplayer, desistir é **individual** (na 3.6.4 ficou sem votação, e encerrar para todos virou votação separada): só quem desistiu fica "não respondeu" e não responde mais na rodada; os outros continuam até todos responderem ou desistirem. A TV mostra quem desistiu. Pular continua diferente: troca a música sem contabilizar.

## Novidades da 3.6.2

- **Botão de ouvir de novo sempre nos celulares:** com ou sem TV, o botão fica no celular de cada jogador (anfitrião e jogadora) — nunca só na TV. No modo direto, qualquer jogador clica no próprio celular e o trecho repete na hora no destino do som (TV ou anfitrião sem TV); no modo votação, continua precisando de mais de 50%. A TV só mostra o contador e a votação.
- **Contador de ouvir de novo para todos:** TV, jogadora e anfitrião veem quantas vezes ainda podem ouvir de novo na rodada, atualizando para todos quando alguém usa. Ilimitado mostra **∞ (ilimitado)**.
- **Bug do “3” corrigido:** o ilimitado é o valor 99; quando ele vinha como texto (“99”) de configurações antigas, a validação caía no padrão 3. Agora o valor é normalizado com número em todo o caminho (perfil, lobby e sala).

## Novidades da 3.6.1

- **Sessão expirada não bloqueia mais a sala:** o token da conta da casa é renovado automaticamente antes das chamadas (entrar/criar sala, sincronização/carimbo, histórico, convites); se o servidor responder que expirou, o jogo renova e repete a chamada uma vez. Token vencido nunca é anexado — era ele que fazia aparecer “Jwt expired” ao entrar na sala. Se a renovação falhar de verdade, a sala ainda entra sem a sessão vencida e as telas que exigem login pedem para entrar de novo em português claro, sem perder dados locais nem o código digitado.

## Novidades da 3.6

- **Sincronização otimizada (carimbo):** o aparelho guarda a "versão" da biblioteca da casa que já conhece. Ao abrir e de minuto em minuto, o jogo faz só a perguntinha leve "mudou?" (uma linha por tabela: contagem + maior `atualizado_em` de pacotes, músicas, vínculos, preferências, histórico e admins). **Igual: não baixa nada. Diferente: sincroniza como sempre e atualiza o carimbo.** Falha de rede não mexe em nada e tenta de novo depois; o botão **Sincronizar** continua forçando a sincronização completa. Nada do que já estava sincronizando se perde, sem SQL novo, e o desenho leve (só REST comum) já pensa numa futura migração para Supabase local.

## Novidades da 3.5.2

- **Busca nos filtros retirada:** a barra de pesquisa por categoria que entrou na 3.5.1 bugou no uso real; a pedido do Fábio ela saiu e o **Filtrar Músicas voltou a ser como na 3.5** (single e lobby).
- **Pular música coerente (mantido da 3.5.1):** sem botão de “ilimitado” — só o número, de **1 a 9999** (9999 = ilimitado, padrão; quem tinha ilimitado migra para 9999), com o aviso ao lado. Se “poder pular música” estiver desativado, a quantidade (e, no lobby, o modo de pular) fica com **opacidade de inativo** e não dá para digitar valor. Vale perfil, single e lobby.

## Novidades da 3.5

- **Loading até sair música de verdade:** a causa do trecho vazio de ~10s era o jogo liberar a rodada quando o YouTube reportava estado "playing", ainda bufferizando/buscando o ponto inicial. Agora "começou" só quando o tempo da mídia passou do ponto inicial e está avançando; cronômetro/trecho só contam depois. **Tempo máximo de espera configurável de 1 a 60s (padrão 20s)** no perfil, no single e no lobby (anfitrião, vale para todos); estourou sem tocar, tenta a fonte reserva sem contar erro. Sem detecção de anúncio/keepalive.
- **Trecho de 5 a 30s** (presets: Fácil 20s, Normal 15s, Hardcore 5s) e **quantidade padrão de 10 músicas/rodadas** no single e multiplayer para quem nunca configurou.
- **Pular música:** botão no single; no multiplayer, **votação dos jogadores por padrão** (mais de 50% pula; modo direto opcional no lobby). **A TV não tem botão de pular** — só mostra a votação. Música pulada **não é contabilizada**: sem erro, sem ponto, não conta como rodada respondida; entra outra no lugar (sem substituta, a rodada sai do total). Ativar/desativar (padrão ligado) e quantidade de pulos de 1 a 9999 — para pulos ilimitados é só colocar 9999 (padrão); sem botão de ilimitado. Com pular desativado, as opções dependentes ficam com opacidade de inativo e não funcionam.
- **Ouvir de novo com opções próprias, separadas do pular:** ativar/desativar pelo limite de replays (padrão +3), modo **direto** (padrão desde a 3.6.9: qualquer jogador clica no próprio celular e repete na hora, sem votação) ou **votação** (cada jogador vota no celular, >50% repete; opção do anfitrião no lobby); o botão fica sempre nos celulares, com ou sem TV, e a TV só mostra contador/votação). O som sempre reproduz no destino (TV/tela ou anfitrião sem TV), nunca no celular de quem votou.
- **Contagem regressiva automática por padrão** quando todos estão prontos (5–30s, padrão 10s; anfitrião pode voltar para confirmar na mão; desfazer pronto/entrar/sair/cancelar cancela), com **números verdes bem grandes** no meio da tela, pouca transparência, em todos os aparelhos e na TV.
- **TV Bro:** ativar “reprodução automática de mídia” nas configurações do navegador é o passo recomendado (Fábio ativou na TV Box dele em 2026-12-20). Forçar/diagnosticar som na TV ficou fora da 3.5 a pedido dele; o desenho está guardado no dossiê para uma próxima, se precisar.
- **Admin busca completa:** qualquer informação da música e do pacote (autor inclusive), vários termos, filtros combináveis de pacote, autor, gênero, ano/década, idioma, tag, estado ✅/⚠️/❌ e fonte disponível, junto de ordenar/paginação, sem travar com 5.500 músicas.


## Novidades da 4.1

- **Pacote de até 1.000 músicas** (antes 500): um pack de 1.000 importa inteiro sozinho, com prévia e diff de atualização iguais; o teto por importação continua 1.000 no total (vários pacotes no mesmo arquivo somam até 1.000). Pack de 1.001 é recusado com aviso para dividir.
- **Leitura rápida com biblioteca grande** (medição headless, biblioteca sintética de 6.500 músicas + pack de 1.000, mediana antes → depois): autocomplete sem resultado 129 → 6 ms a cada 5 teclas; lista do Admin com busca/ordenação 88 → 8 ms; tela de pacotes 71 → 3 ms; prévia de importação do pack de 1.000 105 → 12–17 ms; aplicar a importação 510 → 80–110 ms; montar alternativas sem erradas cadastradas 38 → 3 ms (10 rodadas). Como: cache de normalização/chave de comparação, índices Map/Set (pacotes, vetos, filtro, agrupamento por pacote numa passada), ordenação do Admin com chave pré-calculada e collator reutilizado, tamanho da biblioteca estimado por amostra (o medidor já dizia "≈"), pausas de importação por tempo em vez de a cada 100 músicas, não reescrever o IndexedDB inteiro a cada abertura e aquecimento dos índices em segundo plano (idle) depois de abrir. A primeira leitura fria da biblioteca também caiu (normalizar 6.500: 92 → 50 ms); o restante é o custo real de montar os objetos.

## Novidades da 4.0.1

- **Ordem das opções corrigida**: **Pular + campo de pulos + Desistir** na montagem da partida, nas Configurações e no lobby — cada interruptor colado no seu número (ouvir de novo e avanço automático conferidos no mesmo padrão).

## Novidades da 4.0

- **Barrinha do trecho no topo**: abaixo do gênero (sem gênero, sobe para o lugar dele), na largura do botão de tocar — single, multiplayer e TV.
- **Reveal no topo**: capa → gênero → barrinha → reveal (acertou/errou/desistiu, música, artista, ano e pontos) → alternativas no centro; só “Não quero esta música” e “Próxima/Ver resultado” ficam embaixo.
- **Compartilhar as músicas da partida** no fim (single e multiplayer): lista copiável/compartilhável de todas as músicas, com checkboxes independentes de mostrar pontuação e de mostrar acertou/errou/desistiu (✅/❌/🏳️).
