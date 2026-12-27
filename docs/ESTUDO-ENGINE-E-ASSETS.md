# Estudo — Assets livres para o Echoes e troca de engine para Unity/Unreal

Data: 2026-12-22. Perguntas do Murilo:

1. O que de recursos livres é utilizável no **Echoes of Divinity** (metroidvania
   2D pixel-art, Godot 4.7, paleta greys/bronze/mármore branco/ouro velho/roxo,
   catedral grega em ruínas, demo Steam de 25–45 min)?
2. Vale mudar **The Hollow Moon** (action RPG 3D low-poly, Godot 4.7, dev solo +
   agente de IA, GTX 1660 Ti) ou o Echoes para **Unity** ou **Unreal** para
   aproveitar assets de estúdio grande?

---

## Parte 1 — Echoes of Divinity: o que dá para usar

### 1.1 A regra que não muda

Assets de **Castlevania, Blasphemous, Kingsbane** e qualquer jogo comercial
continuam sendo **só referência/molde** — regra do próprio Murilo
(`docs/REFERENCIAS-MOLDE.md` no repo do Echoes). Isso vale também para
"packs Castlevania-like" do itch.io que sejam ripados ou traçados de sprites
comerciais: se o pack é fan-art/rip de um jogo existente, a licença que o
autor declara não vale nada, porque ele não tinha o direito de licenciar.
Personagens do Echoes são 100% originais; o protagonista é imutável.

### 1.2 Fontes utilizáveis, por categoria

**Glitch (Tiny Speck, fechado em 2012) — domínio público de verdade.**
Mais de 10.000 assets 2D liberados em domínio público quando o MMO fechou.
Legalmente é a fonte mais limpa que existe. Na prática, para o Echoes, serve
pouco: o estilo é cartoon vetorial colorido, o oposto da paleta dessaturada
da Bíblia. Uso realista: **referência de composição/UI** e, no máximo, formas
base para re-desenhar por cima em pixel art. Não resolve a parede de arte.

**OpenGameArt — utilizável com leitura de licença item a item.**
O site aceita CC0, CC-BY, CC-BY-SA, OGA-BY e GPL, e o FAQ afirma que tudo pode
ir para jogo comercial fechado desde que a licença de cada item seja seguida.
Na prática, para um jogo Steam fechado:

- **CC0**: livre, sem crédito. Prioridade máxima.
- **CC-BY / OGA-BY**: livre com crédito ao autor. OGA-BY existe justamente
  para remover a cláusula anti-DRM do CC-BY, que conflita com plataformas.
- **CC-BY-SA**: derivados daquela arte precisam sair na mesma licença.
  Evitar em arte central; aceitável em peça isolada e creditada se o Murilo
  aceitar liberar a peça derivada.
- **GPL em arte**: a própria OGA admite que não há orientação clara de como a
  GPL se aplica a sprite sheet. Tratar como só para projeto open source.
  Evitar.

O problema da OGA não é licença, é **coerência**: milhares de autores, tamanhos
e estilos diferentes. É exatamente a armadilha que o Echoes já viveu —
"assets desconexos e jogados". Peça solta da OGA só entra se passar pelo mesmo
funil de sempre: options board, uma família por sala, nascer na atmosfera da
sala, paleta da Bíblia.

**Kenney — CC0, mas estilo errado para o Echoes.**
Todos os assets do Kenney são CC0 (uso comercial, sem crédito obrigatório).
É a fonte mais segura juridicamente depois do Glitch. Porém o estilo é limpo,
claro e "toy-like": serve para protótipo, UI genérica, ícones e placeholder,
não para a catedral grega em ruínas. Útil nos bastidores (ferramentas, testes),
não na tela final.

**itch.io — maior oferta de pixel art dark/gothic, licença por pack.**
Não existe licença única do itch.io: cada criador define a sua, e dois packs
do mesmo autor podem ter regras diferentes. Existem packs gratuitos com uso
comercial permitido (inclusive CC0, ex.: packs do ansimuz como SunnyLand) e
packs "free" que são só amostra de pack pago, ou só para uso não comercial.
Regra operacional: ler a página do pack, salvar o texto da licença junto do
download, e só usar se disser explicitamente uso comercial. Packs de
tileset gótico/castelo/catedral existem em quantidade e são a fonte externa
mais próxima do tema do Echoes — mas quase nenhum nasce na paleta
greys/bronze/mármore/ouro velho nem no grid e na escala de personagem de
88px que o projeto definiu. Entram como **matéria-prima para paint-over e
re-paleta**, não como peça final colada.

**Fontes — OFL resolve.**
Fontes sob SIL Open Font License (a maioria do Google Fonts) podem ir em jogo
comercial, inclusive embutidas, sem royalty. O HUD do Echoes usa Jacquard 24
(Title Case, decisão registrada); qualquer fonte nova de menu/estela deve ser
OFL ou CC0, com o arquivo de licença guardado no repo.

**Som — Freesound CC0/CC-BY.**
Cada som do Freesound tem licença própria: CC0 (livre, sem crédito), CC-BY
(comercial com crédito) e CC-BY-NC (**proibido** em jogo pago). Filtrar por
CC0/CC-BY e guardar a linha de crédito de cada CC-BY. Para o Echoes: vento em
ruína, pedra, água, sinos distantes, passos em mármore — tudo achável em CC0.
Música: trilhas CC-BY de compositores independentes existem, mas música é
identidade; melhor tratar como encomenda/geração própria do que pegar trilha
genérica de biblioteca.

### 1.3 Asset pronto resolve a "parede de arte" do Echoes?

**Não. E essa é a conclusão mais importante desta parte.**

O histórico do projeto mostra que a parede nunca foi falta de peças: a
biblioteca chegou a ~236 imagens, salas foram montadas e remontadas, e as
correções do Murilo foram sempre sobre **composição, pertencimento
arquitetônico, atmosfera e coerência de família** — "assets desconexos e
jogados", "plataformas flutuando sem motivo", "não é sobre só o tom de cor, é
a atmosfera". A Entrada v4 só foi aprovada ("quase perfeito") quando a
composição foi refeita a partir de options board, uma família por vez.

Asset pronto de terceiros ataca o problema errado e ainda agrava o certo:
cada pack novo é uma família visual nova disputando com as outras, fora da
paleta e fora da escala. O que asset livre **pode** fazer pelo Echoes, se um
dia ele retomar:

1. **Áudio** (Freesound CC0/CC-BY) — ganho real, risco zero de incoerência.
2. **Fontes OFL** e ícones/UI CC0 — ganho real, risco baixo.
3. **Matéria-prima de paint-over** (tilesets góticos do itch.io com licença
   comercial clara) — ganho possível, mas só dentro do processo já definido:
   options board, uma família, re-paleta para a Bíblia, peça nascendo na
   atmosfera da sala. Sem esse processo, vira mais uma camada de desconexão.
4. **Referência** (Glitch, packs comerciais) — já é o uso atual.

Ou seja: se o Echoes voltar, o gargalo continua sendo direção/composição e
mão no Aseprite nas peças sensíveis — não inventário de sprites.

---

## Parte 2 — Trocar de engine para aproveitar asset de estúdio grande?

### 2.1 O que cada ecossistema realmente oferece (e o que prende)

**Unreal / Epic.**
- **Paragon**: 39 heróis AAA + 1.500+ assets de ambiente, grátis e comerciais,
  mas licenciados **só para Unreal Engine**. Fora do Unreal, não pode.
- **Infinity Blade, Soul City e demais assets criados pela Epic**: mesma
  regra — conteúdo da Epic é UE-only. Assets de terceiros no Fab, em geral,
  podem ser usados em outras engines sob a Fab Standard License.
- **Quixel Megascans**: sob a Fab Standard License, os assets individuais
  podem ser usados em qualquer engine/ferramenta compatível, inclusive
  comercialmente, sem redistribuir os arquivos crus. Ou seja: **Megascans não
  exige migrar para Unreal** — dá para baixar FBX/glTF e usar no Godot. O
  problema dele para nós não é licença, é estilo e peso: fotogrametria
  fotorrealista contra uma direção low-poly facetada aprovada.
- **MetaHuman**: pela página oficial de licença, personagens e animações
  podem ser usados em qualquer engine, sem royalty fora do Unreal (são
  "Non-Engine Products"); a criação exige Unreal 5.6+. Mas é humano
  fotorrealista — não serve para fera low-poly nem para pixel art, e o
  pipeline de exportação é pesado para o nosso tamanho de equipe.
- **Royalty**: 5% sobre a receita bruta vitalícia do produto acima de
  US$ 1 milhão (3,5% no programa Launch Everywhere with Epic, lançando na
  Epic Games Store junto/antes das outras lojas); vendas na Epic Games Store
  são isentas. Para a nossa escala atual, royalty é irrelevante — só morde
  se o jogo passar de US$ 1M, cenário em que 5% é um problema bom de ter.

**Unity.**
- **Runtime Fee foi cancelada** em setembro de 2024, antes de ser cobrada de
  alguém. Modelo atual é assinatura por assento: **Personal grátis** até
  US$ 200 mil de receita+financiamento nos últimos 12 meses; acima disso,
  Pro (~US$ 2.200–2.310/ano por assento). Para o Murilo hoje: custo zero.
- **Asset Store**: a própria Unity confirma que assets da loja podem ser
  usados em outras engines, respeitado o EULA (não redistribuir crus, não
  deixar o usuário extrair os arquivos). Ou seja: **também não precisa migrar
  para Unity para usar asset comprado/grátis da Asset Store** — modelos,
  texturas e animações FBX migram; scripts C#, Shader Graph e prefabs, não.
  A loja tem muito low-poly estilizado (inclusive medieval/dark fantasy) bem
  mais próximo da direção aprovada do Hollow Moon do que qualquer coisa da
  Epic.

**Godot (atual).**
- MIT, sem royalty, sem teto, sem assinatura. Asset Library só com itens
  gratuitos open source. O ecossistema de assets prontos é menor, mas o
  pipeline que já funciona (Meshy 6 Lite CC BY + decimation + rig Mixamo +
  Mixamo gratuito) cobre personagem e animação; mundo pode vir de 0 A.D.
  (CC BY-SA), Kenney/Quaternius (CC0), Fab/Megascans (Standard License) e
  Unity Asset Store (EULA permite outra engine).

### 2.2 Custo de migração do que já existe

**Hollow Moon**: hoje é uma fundação jogável em Godot — cena principal,
scripts GDScript, fera rigada com corrida, humano/híbrido a caminho, vila/
floresta/santuário procedurais, testes headless, render de prova, sync para o
PC. Migrar significa reescrever gameplay (transformação, faro, instinto/
exposição, câmera, IA simples) em C#/Blueprint/C++, remontar o mundo e
revalidar feel do zero. Estimativa honesta: semanas de trabalho para voltar
ao ponto atual, sem nenhum ganho de gameplay — só troca de prateleira de
assets. E os assets que motivariam a troca (Paragon) são realistas AAA, que
**quebrariam** a direção low-poly aprovada em 2026-12-22 ("Aprovado esse
visual, segue com ele") e exigiriam refazer todo o resto do mundo nesse
nível para não destoar — exatamente a armadilha de incoerência do Echoes,
em escala maior.

**Echoes**: migração é ainda menos defensável. É pixel art 2D 640×360 com
salas, HUD, Bíblia de arte e regras de produção já consolidadas em Godot.
Nenhum asset de estúdio grande (Paragon, Megascans, MetaHuman) é pixel art
2D; Unity/Unreal não oferecem nada para esse jogo que o Godot não ofereça,
e o gargalo dele é composição, não engine.

### 2.3 Capacidade do agente de operar cada engine

Este é o critério decisivo para uma equipe "dev solo + agente de IA":

- **Godot**: cenas `.tscn` são texto, scripts GDScript são texto, tudo é
  editável por arquivo, testável headless, renderizável para prova visual na
  VM e sincronizável para o PC do Murilo. É assim que a fundação do Hollow
  Moon e as salas do Echoes foram construídas e validadas. (Com a regra
  aprendida: nada de comentários `#` em `.tscn`.)
- **Unity**: cenas e prefabs são YAML, mas na prática o fluxo é centrado no
  editor gráfico; referências por GUID, `.meta` files e import settings são
  frágeis de editar na mão. O agente consegue escrever C# bem, mas montar e
  validar cena sem o editor aberto é muito mais limitado, e não há
  equivalente simples ao nosso render headless de prova na VM.
- **Unreal**: assets `.uasset` são binários, Blueprint é visual e binário,
  e o editor é pesado. Para um agente que trabalha por arquivos de texto e
  testes headless, é a pior das três: quase tudo vira "abre o editor e
  clica", que é justamente o gargalo que o Murilo quer evitar ("eu fazer o
  mínimo de coisas possíveis" é a filosofia dele nos projetos).

Trocar de engine, na prática, troca um agente que constrói e prova sozinho
por um agente que escreve código e pede para o Murilo montar cena no editor.

### 2.4 Hardware (GTX 1660 Ti, 6 GB VRAM)

- **Godot low-poly**: leve, roda folgado, build pequena.
- **Unity**: roda bem em low-poly; editor moderadamente pesado.
- **Unreal 5**: editor e Nanite/Lumen pedem muito mais máquina; assets
  Paragon/Megascans em qualidade cheia estouram VRAM e tempo de iteração
  numa 1660 Ti. Dá para usar Unreal "contido", mas aí perde-se justamente o
  visual AAA que motivaria a troca.

### 2.5 Animações

Mixamo é gratuito com Adobe ID, royalty-free para jogos comerciais, e o
esqueleto é o mesmo que o rig do Meshy já gera. Isso é **independente de
engine** — funciona no Godot hoje. Não é motivo para migrar; é motivo para
ficar e usar.

### 2.6 Recomendação

**Não migrar nenhum dos dois projetos. Ficar no Godot.**

O raciocínio em uma frase: os únicos assets que realmente exigem troca de
engine são os da Epic (Paragon, Infinity Blade, Soul City), e eles são
realistas AAA — incompatíveis com a direção low-poly aprovada do Hollow Moon
e irrelevantes para o pixel art do Echoes — enquanto todo o resto
(Megascans/Fab, Unity Asset Store, Mixamo, Kenney, Quaternius, 0 A.D.)
pode ser usado **dentro do Godot** pelas licenças atuais. Migrar pagaria
semanas de reescrita, pioraria a capacidade do agente de construir e provar
sozinho, pesaria no hardware, e entregaria um visual que destoa do que foi
aprovado.

**Condições que mudariam a decisão:**

1. O Murilo decidir mudar a **direção visual** do Hollow Moon para realista
   AAA (aí Paragon + Unreal passa a fazer sentido, aceitando o custo).
2. Um projeto **novo**, nascido já em Unreal/Unity por decisão de design —
   não uma migração de projeto em andamento.
3. Necessidade concreta de console ou de um sistema pronto específico que só
   exista numa loja (ex.: um kit de gameplay Unity muito específico) e que
   custe mais reimplementar do que migrar.
4. Equipe crescer com alguém que opere o editor gráfico em tempo integral,
   removendo o gargalo do agente.

Enquanto nenhuma dessas condições vale, o melhor uso dos "assets de estúdio
grande" é importar o que a licença permite para dentro do Godot — e manter a
identidade visual própria, que é o ativo que nenhum pack entrega.

---

## Fontes

- Unreal Engine — licenciamento e royalty (5% acima de US$ 1M, Epic Games
  Store isenta, Launch Everywhere 3,5%): https://www.unrealengine.com:443/license-5.8
- Unreal Engine — sistema de royalty reporting:
  https://www.unrealengine.com:443/news/unreal-engines-improved-royalty-reporting-system
- Unity — cancelamento da Runtime Fee e teto do Personal em US$ 200 mil:
  https://unity.com/blog/unity-is-canceling-the-runtime-fee
- Unity Support — assets da Asset Store em outras engines:
  https://support.unity.com/hc/en-us/articles/34387186019988-Can-I-use-assets-from-the-Asset-Store-with-other-engines
- Quixel/Megascans e Fab Standard License (uso em qualquer engine):
  https://forums.unrealengine.com/t/megascans-update-march-2025/2419561
- MetaHuman — licença e uso fora do Unreal: https://www.metahuman.com/license
  e https://www.metahuman.com/faq
- Kenney — CC0, uso comercial sem crédito obrigatório:
  https://kenney.itch.io/kenney-game-assets-3
- OpenGameArt — licenças aceitas e uso comercial:
  https://opengameart.org/node/92139
- itch.io — licença por pack, sem licença única da loja:
  https://oryn.dev/blog/itch-io-assets
- Freesound — CC0/CC-BY comerciais, CC-BY-NC proibido em uso comercial:
  https://en.wikipedia.org/wiki/The_Freesound_Project
- Mixamo — gratuito, royalty-free para jogos comerciais, sem redistribuir
  arquivos crus: https://community.adobe.com/questions-696/mixamo-faq-licensing-royalties-ownership-eula-and-tos-589400

Observação: licenças mudam; antes de usar qualquer asset específico, reler a
licença na página dele e guardar uma cópia junto do arquivo no projeto.
