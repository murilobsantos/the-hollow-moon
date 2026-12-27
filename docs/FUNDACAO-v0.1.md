# THE HOLLOW MOON — Fundação v0.1

Registro a partir do Game Development Brief v0.1 enviado por Murilo em 2026-12-22
(versão completa recebida no mesmo dia; análise inicial em ANALISE-INICIAL-v0.1.md).

## Identidade preservada
- Tagline: "When the moon remembers what man has forgotten."
- Action RPG / exploração / survival / narrativa, dark fantasy medieval gótica.
- Fantasia central: existir entre humanidade e condição lycan; nenhuma forma é inferior,
  cada natureza percebe e interage com o mundo de um jeito.
- Referência anatômica: lobisomem de Van Helsing (2004) como linguagem — ombros largos,
  braços longos, cintura estreita, focinho alongado, postura inclinada, locomoção
  bípede e quadrúpede. Identidade final original, sem reproduzir modelo/textura do filme.
- Paleta: preto, carvão, marrom escuro, ferro envelhecido, terrosos, azul frio,
  luar prateado, vermelho escuro pontual. Névoa, fogueiras, contraste frio/quente.

## Três formas (proposta do brief)
- The Man: sociedade, armas, parry/esquiva, furtividade, investigação, diálogo, alquimia.
- The Hybrid: transformação parcial, garras, sentidos, rastreamento, intimidação.
- The Beast: anatomia lupina completa, investida/mordida/agarrão, quadrúpede fundamental,
  salto, escalada, destruição de obstáculos.
- Variáveis conceituais (não aprovadas): Instinto, Ciclo lunar, Exposição social.

## Crítica de escopo (Muse, 2026-12-22)
- A parede do Echoes foi produção de arte/composição. Em 3D ela muda de lugar:
  vira modelo + rig + animação da fera. Anatomia tipo Van Helsing com pelagem densa
  e locomoção quadrúpede convincente é o item mais caro do projeto inteiro.
- Três formas completas = três personagens: três modelos, três conjuntos de animação,
  três linguagens de combate. É escopo de equipe, não de protótipo.
- Action RPG + survival + narrativa + mundo com vilas/castelos/criptas é a soma de
  vários jogos. A identidade cabe num recorte menor sem perder a fantasia central.
- Saída: low-poly estilizado noturno. Silhueta, névoa, luar e som carregam a atmosfera;
  pelagem sugerida por camadas/shader, não simulada. Modelo da fera construído por
  primitivas compostas e animação procedural (IK simples, balanço, respiração) antes
  de qualquer modelo final.

## Protótipo proposto — "Uma Noite" (vertical slice)
Objetivo: provar feel de transformação e locomoção antes de qualquer sistema grande.
- Um mapa: borda de vila + floresta densa, lua cheia, névoa, fogueiras.
- Duas formas jogáveis: humano (simples, sem combate completo) e fera
  (bípede lento e poderoso / quadrúpede rápido), transformação responsiva entre elas.
- Híbrido entra como estado de transição e sentidos (faro), não como terceiro modelo.
- Faro: trilhas de cheiro visíveis que levam a presas e perigo.
- Um tipo de presa e um tipo de ameaça (caçador com tocha).
- Sem inventário, sem diálogo ramificado, sem progressão ainda.
- Critério de sucesso: transformar e correr de quatro pela floresta sob a lua
  precisa ser gostoso por si só. Se não for, nenhum sistema salva.

## Arquitetura (Godot 4.7, GDScript)
- Cenas em texto, testes headless e render de prova na VM, sync para o PC de Murilo.
- Formas como dados (Resource): atributos, habilidades e interações por forma,
  máquina de estados de transformação separada do modelo visual.
- Componentes: locomoção (bípede/quadrúpede), sentidos, combate, exposição.
- Instinto / Ciclo lunar / Exposição só entram depois do slice provar o núcleo.

## Pendências
- Restante do brief a partir da seção 6.
- Decisão de Murilo: aprovar o recorte "Uma Noite" ou ajustar.
- Nome provisório mantido; identidade visual final original.

## Decisão visual (2026-12-22)
Murilo aprovou o conceito low-poly noturno gerado em
`conceitos/media-generation-low-poly-3d-video-game-screens-0-e5b7fbca-08b5-4a99-9aa2-e8a5a1533d9a.webp`
("Aprovado esse visual, segue com ele"). É alvo de direção, não screenshot:
no jogo, facetas maiores, vegetação simples, atmosfera por névoa/luz/som.
Meshy é a rota planejada para peças low-poly de cenário/props e teste da fera,
conferindo saldo de créditos antes de qualquer geração.

## Marco pós-crítica (2026-12-22)
Critério de Murilo: "olhar para a tela e pensar: agora sim, estou controlando
um lobisomem" — sem sistemas novos, sem aumentar mapa. Aplicado: fera refeita
(ombros altos/largos, braços até perto do chão, pernas digitígradas, juba em
camadas, postura predatória inclinada), peso na movimentação (aceleração/freio
lentos na fera, curva limitada por velocidade, inclinação lateral, squash no
pouso, poeira, câmera com atraso/avanço/FOV), identidade da floresta (árvores
mortas retorcidas, bétulas, terreno irregular, ruína em arco, névoa de chão,
raios de luar, cogumelos luminosos, vaga-lumes). Modelo continua placeholder
procedural; fera convincente depende do teste no Meshy.
Meshy conferido em 2026-12-22 sem gastar: conta free santosheloyse2011,
100 créditos expirando em 31/12/2026, Smart Topology a 10 créditos/geração,
auto-rig aparentemente disponível.

## Fera do Meshy no jogo (2026-12-22)
Primeira geração (Smart Topology/T3, 10 créditos) tinha silhueta perfeita mas
download PRO e uma figura humana incorporada pelo recorte. Investigação: no
Free só baixam modelos Meshy 6 Lite (10/mês). Segunda geração no 6 Lite com
recorte limpo (mais 10 créditos; saldo final 120, expira 31/12/2026) baixou em
GLB: 225.364 faces lisas, sem figura humana. Decimada localmente para 9.000
faces facetadas em `game/assets/fera.glb` e ligada no Godot no lugar do
placeholder (fallback procedural mantido). Licença CC BY 4.0: creditar Meshy
nos créditos do jogo. Sem rig ainda: animação é corporal (bob, inclinação,
quadrúpede); rig é o próximo passo do marco.
Rig aplicado no Meshy a custo 0 (esqueleto Mixamo, animação "Running" gratuita)
e FBX rigado baixado dentro da cota Lite (saldo segue 120). Ligado no Godot:
`game/assets/fera-rigged.fbx`, AnimationPlayer com velocidade proporcional ao
movimento. Malha rigada continua densa (225 mil faces); decimar preservando
skin weights fica para depois, se o desempenho pedir.
Humano e híbrido gerados no Meshy 6 Lite (10+10 créditos; saldo 100), GLBs
estáticos baixados e decimados para 9 mil faces com shader de pós-produção.
Rig dos dois caiu no PRO (o rig grátis era só o primeiro); alternativas:
Mixamo (conta Adobe) ou rig local. Fera ganhou animações Alert (idle) e
Attack gratuitas, ligadas por estado. Fera ampliada (escala 2.08) a pedido
do playtest. Garimpo 0 A.D. (CC BY-SA) aprovado para o mundo.
Casa da vila e santuário gerados no Meshy 6 Lite (10+10; saldo 80),
decimados (12k/10k faces) e integrados com shader de pós-produção.
Rotação de contas para rig grátis recusada: risco de ban e perda dos modelos.
Caçador de bruxas, cervo e árvore morta gerados (10+10+10; saldo 50) e
integrados. COTA de downloads Lite do mês ESGOTADA: não gerar mais até a
cota virar, senão o modelo fica preso sem download. Créditos expiram 31/12;
se a cota virar em 01/01, os 50 restantes vencem antes — usar ou aceitar a
perda, decisão registrada para a checagem de 30/12.
Tripo3D testado 2026-12-22: conta free já existia, 140 créditos; geração
H2.5 quad texturizada custou 45, auto-rig 20, saldo 75. MAS exportar
esqueleto é recurso de assinante: FBX baixado confirmado SEM skeleton no
Godot (só MeshInstance3D). Free é não-comercial e modelos públicos. Veredito:
pior que Meshy para o nosso pipeline; não integrar o modelo do Tripo.
Garimpo 0 A.D.: clone sparse falhou (invalid index-pack) após ~1h; tentar
pacote de dados da release oficial em outra rodada.
Peças do 0 A.D. integradas com aprovação do Murilo (2026-12-22): casas,
props da vila, cerca, poço, carroça, fogueira, colunas, pinheiros, carvalhos,
árvores mortas e rochas, com tinte noturno azulado sobre a textura.
Licença CC BY-SA 3.0, manifesto em game/assets/0ad/MANIFESTO.md.
