# SongGuess — Ativação do Supabase (parte 1: login + biblioteca da casa)

Passo a passo curto para o Fábio. É a **parte 1** da fase Supabase:
login com a conta da casa (EMOHOUSE) e biblioteca de pacotes
compartilhada — se um importa, aparece para o outro. O multiplayer
real entre aparelhos é a parte 2 e a TV participando é a parte 3;
nada disso entra agora.

Sem login, nada muda: dá para jogar como **convidado**, só com
nome/perfil neste aparelho, com a biblioteca local normal.

## O que você precisa fazer (uma vez)

### 1. Rodar o SQL no Supabase

1. Abra o painel do Supabase do projeto do EMOHOUSE.
2. Vá em **SQL Editor** → **New query**.
3. Cole todo o conteúdo do arquivo
   [`schema-supabase-songguess.sql`](schema-supabase-songguess.sql)
   deste repositório e clique em **Run**.
4. Deve terminar sem erro. Pode rodar de novo quando quiser: ele não
   apaga nada (é idempotente).

Isso cria só as gavetas do SongGuess (`songguess_pacotes`,
`songguess_musicas`, `songguess_pacote_musicas`,
`songguess_pacote_preferencias`) no mesmo projeto/casa do EMOHOUSE.
Nada do EMOHOUSE é alterado.

### 2. Adicionar a URL do jogo nas Redirect URLs

Para o link do **"Esqueci minha senha"** voltar para o jogo:

1. No painel do Supabase, vá em **Authentication → URL Configuration**.
2. Em **Redirect URLs**, clique em **Add URL** e adicione exatamente:

   ```
   https://fabinhooh.github.io/SongGuess/
   ```

3. **Não apague as URLs que já estão lá** (são as do EMOHOUSE).
4. Salve.

Sem esse passo, o e-mail de redefinição chega, mas o link não volta
para o SongGuess.

### 3. Entrar no jogo com a conta da casa

1. Abra o SongGuess: https://fabinhooh.github.io/SongGuess/
   (confira o selo **versão 2.4**; se abrir a antiga, espere uns
   minutos e recarregue).
2. Toque em **"Entrar com a conta da casa (EMOHOUSE)"** — fica na tela
   inicial e também no Admin → Pacotes.
3. Entre com o **mesmo e-mail e senha do EMOHOUSE**. Tem olhinho para
   mostrar/esconder a senha e **"Esqueci minha senha"** (manda e-mail
   com link que volta para o jogo para definir a nova senha).
4. O aviso deve virar **"✅ Biblioteca da casa sincronizada"**.
   Se aparecer que falta rodar o SQL, volte ao passo 1.

A sessão fica lembrada no aparelho até você sair. Em **Conta da
casa** dá para sincronizar na hora, enviar pacotes que já estavam
neste aparelho, **trocar de usuário** e sair — sair não apaga nada
deste aparelho.

## Testar com a Bruna (o teste de verdade)

1. No seu aparelho, logado, importe um pacote de teste qualquer
   (Admin → Import/Export → arquivo JSON/CSV) e confirme na prévia.
2. Deve aparecer o aviso de que o pacote entrou na biblioteca da
   casa, e ele ganha o selo **"🏠 da casa"** na biblioteca.
3. No aparelho da Bruna, ela entra com a conta dela no SongGuess.
4. O pacote aparece na biblioteca dela (na abertura do jogo, ou em
   até ~1 minuto; **Conta da casa → Sincronizar agora** força na hora).
5. Testem também: a Bruna desativar o pacote no aparelho dela **não**
   desativa no seu (ativar/desativar é preferência de cada um).
6. Só quem importou consegue **Excluir da casa** (com confirmação
   digitando o nome do pacote). Para a Bruna, esse botão fica
   desabilitado nesse pacote.

## Regras que valem desde já

- **Zerar dados é sempre só neste aparelho.** Nunca apaga pacote
  compartilhado para os outros. Se estiver logado, os pacotes da casa
  voltam na próxima sincronização — é assim mesmo.
- **Apagar pacote da casa** é outra ação, na biblioteca, só para quem
  importou, digitando o nome para confirmar. (Admin da casa poder
  excluir fica para uma parte futura.)
- Veto ("não quero esta"), marca de link com problema, perfil,
  conquistas e configurações continuam **locais** em cada aparelho.
- Sem internet, o jogo segue com a biblioteca já baixada; a
  sincronização tenta de novo depois.

## Como desfazer

- **Só sair:** Conta da casa → Sair da conta. O jogo volta a ser só
  local/convidado, sem apagar nada do aparelho.
- **Desativar no servidor:** no SQL Editor, apagar as tabelas
  `songguess_pacote_preferencias`, `songguess_pacote_musicas`,
  `songguess_musicas` e `songguess_pacotes` (nesta ordem) remove a
  biblioteca compartilhada. O EMOHOUSE não é afetado. Os pacotes já
  baixados continuam nos aparelhos como biblioteca local.

## Item registrado para a fase de polimento

- **PIN local opcional por perfil** (como no EMOHOUSE): ficou fora da
  parte 1 para não atrasar; hoje existe o PIN do Admin do aparelho.
  Entra na fase de polimento, se o Fábio quiser.

## Opcional (2.6): sincronizar as fontes reserva

Desde a 2.6 cada música pode ter fontes reserva (`preview_url` da
Apple/Deezer e `mp3_url` direto). Sem fazer nada, elas valem só neste
aparelho e o jogo funciona igual. Para as reservas também subirem para a
biblioteca da casa, rode uma vez no **SQL Editor** o arquivo
[`schema-supabase-songguess-fontes.sql`](schema-supabase-songguess-fontes.sql)
(só adiciona duas colunas, pode rodar de novo sem apagar nada).

## Tela de acesso e convites (2.6.1) — mesmo mecanismo do EMOHOUSE

A tela inicial mostra as duas opções lado a lado: **com conta da casa**
(e-mail/senha do EMOHOUSE, entra direto com nome/foto da conta, sem
criar perfil) e **sem login** (convidado, perfil local só neste
aparelho). Criar conta, pedir acesso e gerar convite reaproveitam as
mesmas tabelas/funções do hub — nenhum sistema paralelo:

- **Convites** (`house_invites`, `create_house_invite`,
  `redeem_house_invite`): código de 8 caracteres, uso único, vale
  7 dias. Quem é da casa gera em Configurações → Perfil → "Gerar
  convite" (ou na Conta da casa); a pessoa cria a conta com o código
  (ou abre o link `?convite=CODIGO`) e já entra na casa sincronizando.
- **Pedir acesso** (`house_access_requests`, `request_house_access`,
  `check_house_access_request`, `decide_house_access_request`): quem
  não tem convite pede com nome/e-mail, guarda o código de
  acompanhamento, alguém da casa aprova em Configurações → Perfil →
  "Pedidos de acesso aguardando", e a pessoa consulta o pedido para
  pegar o convite.

### Se ainda não ativou (passo exato)

Se a tela disser "ainda não ativados no servidor", é porque um destes
SQLs do EMOHOUSE ainda não foi rodado. Rode **uma vez** no Supabase →
**SQL Editor** → cole o arquivo inteiro → **Run**, nesta ordem:

1. [`schema-supabase-convites.sql`](schema-supabase-convites.sql)
   (cópia do SQL do hub; se já rodou pelo hub/Finanças/Estoque, pule)
2. [`schema-supabase-solicitacoes-acesso.sql`](schema-supabase-solicitacoes-acesso.sql)
   (cópia do SQL do hub; requer o passo 1)

Sem rodar, nada quebra: login, convidado e biblioteca sincronizada
continuam normais; só criar conta com convite / pedir acesso /
gerar convite avisam que falta ativar.
