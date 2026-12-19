# SongGuess

Jogo web de adivinhar músicas ouvindo um trecho. Versão 2.2, publicado via GitHub Pages:

**https://fabinhooh.github.io/SongGuess/**

Repositório: `Fabinhooh/SongGuess`

É um web app sem backend por enquanto: perfis, banco de músicas, configurações e conquistas ficam salvos no navegador, em `localStorage`. Não é preciso conta nem servidor para jogar.

## Como jogar

### Single player

1. Escolha o filtro das músicas: tudo misturado, por gênero, por artista, por década, idioma ou playlist/tag.
2. Ajuste a quantidade de músicas, a duração do trecho e, se quiser, um preset de dificuldade.
3. Ouça o trecho e tente adivinhar.

Há dois modos de resposta:

- **Alternativas** — escolha entre 4 opções (1 certa e 3 erradas).
- **Digitar nome** — escreva o título e/ou o artista.

Recursos da partida:

- **Modo da capa** — escolha nas configurações: capa visível; borrada que revela ao responder (padrão); borrada sempre, até no reveal; ou sem capa. Nos modos borrados dá para ajustar a intensidade do borrão. Os presets já vêm com um modo: Fácil = visível, Normal = borrada que revela, Hardcore = sem capa.
- **Avanço depois de responder** — por padrão a partida avança sozinha em **5 segundos**; nas configurações dá para escolher de 1 a 10 segundos ou **Manual** (só avança no botão Próxima). Quem já tinha escolhido um tempo mantém a escolha.
- **Ouvir de novo** — limite configurável por rodada (só uma vez, +1, +2, +3 ou sem limite).
- **Pontuação opcional** — pode jogar com pontos (acertos mais rápidos valem mais) ou só por diversão, sem placar.
- **Presets de dificuldade** — conjuntos prontos de duração do trecho, tempo para responder e dicas, do mais fácil ao mais difícil; tudo continua ajustável manualmente depois de escolher um preset.
- No fim, uma tela de resultados mostra os acertos, erros e o placar, com opção de copiar o resultado para compartilhar.

### Multiplayer (prévia local)

A tela de multiplayer já existe no cliente como **prévia local, sem servidor**: dá para ver o fluxo da sala, dos jogadores e das rodadas com jogadores de exemplo, marcados como prévia. Ainda não há partidas reais entre aparelhos diferentes — isso depende da camada de servidor descrita em [`MULTIPLAYER.md`](MULTIPLAYER.md).

O desenho previsto: uma TV como tela de exibição/anfitriã visual e o celular de cada jogador como controle; sem TV, o anfitrião também joga e a música toca no celular dele.

No lobby, o anfitrião escolhe: quantidade de rodadas, duração do trecho, **filtro de músicas** (tudo misturado, gênero, artista, década, idioma ou playlist/tag), modo de resposta, **tempo no reveal de 1 a 10 segundos (padrão 5, avanço simultâneo para todos)** e **quantas vezes pode tocar de novo por rodada** (0, +1, +3 ou sem limite). **Com TV, o áudio sai na TV** e o celular de cada um é só alternativas e reações — o botão “🔁 Tocar de novo” fica na tela da TV. **Sem TV, o áudio sai no celular do anfitrião** e o botão de repetir fica nele; nos outros celulares aparece só o aviso de que o anfitrião pode repetir. Se o filtro tiver menos músicas que as rodadas pedidas, a partida usa só as músicas do filtro, sem repetir.

## PWA instalável

O SongGuess é um PWA: no celular ou no computador, use a opção **“Adicionar à tela inicial” / “Instalar aplicativo”** do navegador para instalar e abrir como aplicativo, em tela cheia e com ícone próprio.

## Importação de músicas

Na área Admin é possível importar músicas em **JSON** ou **CSV**, além de exportar o banco atual nos mesmos formatos.

A importação sempre mostra uma **prévia com validação** antes de gravar: linhas com erro são apontadas e não entram, e músicas **duplicadas são detectadas pelo mesmo vídeo/link** (`audio_url`) — importar a mesma música de novo não cria cópia.

### Campos de uma música

Todos os campos são opcionais, **exceto `titulo`, `artista` e `audio_url`** (o link).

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
| `audio_url` | texto | **Obrigatório.** Para YouTube: o ID do vídeo **ou** o link completo do YouTube (o jogo extrai o ID). Para MP3: a URL direta do arquivo de áudio. |
| `inicio_segundos` | número | Segundo em que o trecho começa a tocar (ex.: `42`). Padrão: `0`. |
| `imagem_capa` | texto | URL da imagem da capa (exibida conforme o modo da capa escolhido). |
| `opcoes_erradas` | array de 3 textos | Alternativas erradas no formato `"Título - Artista"`. Se faltar, o jogo gera as opções erradas a partir do próprio banco. |

### JSON

O JSON aceito é um **array de músicas** ou um **objeto** com a chave `musicas`:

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
id;titulo;artista;genero;ano;idioma;tags;provedor;audio_url;inicio_segundos;imagem_capa;erro1;erro2;erro3
```

- `tags`: várias tags na mesma célula, separadas por **vírgula** (ex.: `favoritas,anos-90`).
- `erro1`, `erro2`, `erro3`: as três opções erradas, cada uma no formato `Título - Artista`. Podem ficar vazias; nesse caso o jogo gera do banco.
- O **formato antigo**, sem as colunas `ano`, `idioma` e `tags`, continua aceito.

Exemplo:

```csv
id;titulo;artista;genero;ano;idioma;tags;provedor;audio_url;inicio_segundos;imagem_capa;erro1;erro2;erro3
exemplo-1;Exemplo Nacional;Artista Exemplo;MPB;1998;pt-BR;favoritas,anos-90;youtube;https://www.youtube.com/watch?v=ID_DO_VIDEO;42;https://exemplo.com/capa.jpg;Outra Música - Outro Artista;Mais Uma - Alguém;Terceira Opção - Banda Exemplo
;International Example;Example Artist;Pop;2015;en;festa;mp3;https://exemplo.com/musica.mp3;10;;;;
```

## Multiplayer

O desenho completo do multiplayer — papéis, código de sala, máquina de estados, reações, camada de transporte e a proposta de servidor — está em [`MULTIPLAYER.md`](MULTIPLAYER.md). Resumo honesto: **ainda não existe servidor**; o que há hoje é a prévia local no cliente.
