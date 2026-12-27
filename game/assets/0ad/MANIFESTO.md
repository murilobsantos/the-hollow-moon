# Garimpo 0 A.D. — The Hollow Moon (2026-12-22)

Peças selecionadas do **0 A.D.** (Wildfire Games) via API do Gitea oficial
(`gitea.wildfiregames.com/0ad/0ad`, branch `main`), **sem clonar o repo**:
os `.dae`/texturas são Git LFS — o endpoint `/raw/` devolve só o ponteiro
(~130 bytes); o conteúdo real vem de `/media/branch/main/<path>`.
Textura de cada peça confirmada no actor XML correspondente
(`art/actors/...` → `art/textures/skins/...`). DDS convertidos para PNG
(PIL) e embutidos no GLB. Conversão: Blender 4.5.17 headless
(`bpy.ops.wm.collada_import` + export glTF binário).

**Licença: CC BY-SA 3.0** (arte do 0 A.D.). Uso comercial permitido;
exige atribuição (Wildfire Games / 0 A.D.) e share-alike sobre as
obras derivadas destes assets. Registrar a atribuição nos créditos do jogo.

## Escala — ler antes de integrar

Os GLBs estão nas **coordenadas cruas do 0 A.D.** (escala de RTS, não
metros reais): casa ≈ 13 de altura, pinheiro ≈ 19, barril ≈ 2,2.
Relação entre as peças é consistente; no Godot, aplicar escala uniforme
~**0,35–0,5** para casar com personagem humanoide (~1,8 m) e ajustar a
gosto. (O Blender aplica a conversão de unidade declarada no DAE —
cm/polegada — o que encolhia metade das peças 39–100×; isso foi
desfeito na conversão.)

## Peças (14)

| GLB | Origem (mesh) | Textura | Tris | Dimensões (unid. 0 A.D.) | Tamanho | Uso sugerido |
|---|---|---|---|---|---|---|
| `casa-gaulesa.glb` | `meshes/structural/gaul_house_a.dae` | `structural/celt_struct_1.dds` | 1336 | 10,7 × 14,3 × 13,1 | 643 KB | casa principal da vila (madeira/palha, escada externa) |
| `casa-britona.glb` | `meshes/structural/brit_house_01.dae` | `structural/brit_struct_1.png` | 1073 | 11,4 × 13,5 × 13,2 | 683 KB | casa redonda de palha — variação da vila |
| `cabana-celta.glb` | `meshes/structural/celt_hut.dae` | `structural/celt_struct_1.dds` | 247 | ~8,3 × 8,1 × 5,3 | 557 KB | cabana/celeiro pequeno, borda da vila |
| `pinheiro.glb` | `meshes/gaia/pine1.dae` | `gaia/pine.dds` (alpha) | 58 | 16,3 × 16,4 × 19,2 | 529 KB | floresta — instanciar em massa (58 tris!) |
| `carvalho.glb` | `meshes/gaia/oak_tree_a.dae` | `gaia/oak_tree_a.png` (alpha) | 436 | 22,2 × 21,9 × 20,0 | 121 KB | árvore grande da praça/clareira |
| `arvore-morta.glb` | `meshes/gaia/tree_dead_a_1.dae` | `gaia/tree_dead.dds` | 168 | 9,1 × 7,1 × 26,2 | 111 KB | árvore morta alta e fina — clima sombrio |
| `rocha-highland.glb` | `meshes/gaia/wrld_rock_highland1.dae` | `gaia/wrld_rock_highlands.dds` | 40 | 2,7 × 2,0 × 1,7 | 39 KB | rocha de floresta/encosta, repetir com rotação/escala |
| `cerca-pedra.glb` | `meshes/props/rock_fence_medium.dae` | `structural/stone_wall_diff.png` | 10 | 10,1 × 0,9 × 3,4 | 524 KB | muro/cerca de pedra da vila (segmento reto) |
| `barril.glb` | `meshes/props/wrld_barrel_a.dae` | `props/celt_prop_1.png` | 82 | 1,7 × 1,7 × 2,2 | 431 KB | prop de rua/celeiro |
| `poco.glb` | `meshes/props/wrld_well_a.dae` | `props/wrld_well_a_1.dds` | 60 | 4,0 × 3,8 × 1,3 | 13 KB | poço de pedra da praça (só o anel; sem a estrutura de madeira do prop `well_woodbit`) |
| `coluna-caida.glb` | `meshes/props/column_fallen_a.dae` | `props/hele_props_a.dds` | 214 | 2,3 × 9,6 × 4,1 | 230 KB | ruína no santuário/floresta — mármore claro, escurecer no pós |
| `carroca.glb` | `meshes/props/special/wagon_two_wheel_empty.dae` | `props/wooden_wagon.png` | 1236 | 3,6 × 9,8 × 4,3 | 277 KB | carroça de duas rodas abandonada na rua/estrada |
| `pilha-lenha.glb` | `meshes/props/wood_pile.dae` | `props/wood_b.png` | 110 | 4,1 × 7,2 × 1,2 | 140 KB | lenha encostada nas casas |
| `fogueira.glb` | `meshes/props/special/campfire.dae` | `structural/celt_struct.dds` (embutida em 512²) | 552 | 5,1 × 4,8 × 2,2 | 701 KB | fogueira de pedra+troncos — falta só partícula/luz no Godot |

Estrutura da pasta: `meshes/` (.dae originais + `_fixed` das 2 peças
antigas), `textures/` (originais DDS/PNG + PNGs convertidos),
`glb/` (prontos, textura embutida), `contato-0ad.png` (folha de contato).

## Notas de conversão

- `cabana-celta` e `pilha-lenha` são DAE de 2010 (exportador FBX,
  `<polygons>`): o importador Collada do Blender os ignora (0 objetos).
  Geometria parseada manualmente (posições/UV/faces + matriz do nó),
  recentrada e assentada no chão. A lenha ainda precisou de rotação
  de 90° (DAE `Y_UP`).
- Alpha ligado só em pinheiro/carvalho/fogueira/árvore-morta. Nas casas
  o alpha da textura estrutural é máscara de cor do jogador no 0 A.D. —
  ligar alpha nelas furaria as paredes.
- Props-filhos dos actors **não** foram trazidos (portas/escudos das
  casas, `well_woodbit` do poço, fumaça/chama da fogueira): cada GLB é
  só o mesh principal. Dá para garimpar depois se fizer falta.
- Texturas são atlas compartilhados (512² na maioria): o GLB carrega o
  atlas inteiro mesmo usando uma fração — por isso barril/cerca pesam
  ~450–550 KB com pouquíssimos tris. Se o tamanho importar, dá para
  recortar o atlas e remapear UV depois.

## Validação

- Blender 4.5.17 reabriu os 14 GLBs e renderizou a folha de contato
  (`contato-0ad.png`, Cycles CPU) — textura e orientação conferidas
  visualmente.
- Godot 4.7.2 headless, projeto temporário: **14/14 GLBs importam e
  instanciam** (`load()` + `instantiate()`), sem erro de import.

## Ficou de fora (de propósito)

- Monumentos greco-romanos, templos, navios, unidades/personagens e
  animais (fora do escopo); a coluna caída é a única peça de origem
  grega, e entra como ruína quebrada.
- `box_pile` (caixas): cortado para fechar em 14 — barril cobre o prop
  de rua; fácil de buscar depois (`props/box_pile_01.dae`, actor
  `props/special/eyecandy/box_pile.xml` compõe caixas via prop `box.xml`).
- Variantes irmãs (gaul_house_b/c/d, brit_house_02–04, pine2–15,
  oak_tree_b, dead_deciduous_*, wrld_rock_*, cercas de madeira
  `wood_fence_*`/`wicker_fence_*`, `hay_cart`, `standing_stones`):
  mesmo caminho de download, se a vila pedir variedade.
