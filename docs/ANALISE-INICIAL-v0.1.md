# THE HOLLOW MOON — Análise Inicial (resposta à seção 15 do brief)

Data: 2026-12-22. Base: Game Development Brief v0.1 completo, enviado por Murilo.
Nada aqui transforma sugestão preliminar em decisão definitiva.

## 1. Diagnóstico

### Pontos fortes
- Fantasia central clara e diferenciada: duas maneiras de existir no mesmo mundo,
  nenhuma forma inferior. Isso é identidade, não feature.
- Transformação como estratégia (exemplo do cavaleiro com escudo) evita o erro comum
  de três árvores de combate independentes.
- Percepção como informação de gameplay (cheiro, audição, sangue), não filtro decorativo.
- Mitologia com três leituras conflitantes (Igreja = maldição, Alcateias = herança,
  Antigos = origem) gera conflito narrativo sem precisar de vilão único.
- Região contida (Forsaken Valley) e missão de desaparecimentos são recorte certo
  para validar identidade antes de mundo grande.
- Diretrizes de desenvolvimento maduras: protótipo jogável antes de documento extenso,
  testes em sistemas críticos, nada de conteúdo de preenchimento.

### Riscos principais
1. **Modelo/rig/animação da fera é a parede do projeto.** Anatomia tipo Van Helsing,
   pelagem volumosa e locomoção bípede + quadrúpede convincentes custam mais que
   todos os sistemas de gameplay juntos. Sem artista 3D, a saída é estilização
   low-poly noturna: silhueta, névoa, luar, som e animação procedural.
2. **Três formas completas = três personagens.** Modelos, animações, combate,
   interações. O híbrido é o mais caro em relação ao retorno se virar modelo próprio
   desde o início; como estado de transição + sentidos + garras sobre a base humana
   ampliada, custa uma fração e preserva a função.
3. **Equilíbrio entre formas.** Se a fera é mais rápida, forte e percebe mais,
   o humano vira forma de falar com NPC. O brief acerta ao exigir complementariedade,
   mas isso precisa de custos reais: exposição social, instinto, prata, fogo,
   espaços onde a fera não cabe, mecanismos que só mãos operam.
4. **Transformação livre demais apaga a lua e o instinto.** Se transformar é grátis
   e instantâneo sempre, ciclo lunar e instinto viram enfeite. Precisa de regra:
   custo, tempo, risco ou consequência — sem retirar controle do jogador.
5. **Escopo narrativo.** Igreja, alcateias, antigos, quatro linhagens, vampiros,
   origem suprimida: é mitologia de trilogia. No slice, só uma camada aparece;
   o resto é horizonte, não conteúdo.
6. **Câmera e locomoção quadrúpede.** Velocidade alta + floresta densa + terceira
   pessoa = câmera colidindo em árvore e enjoo. Precisa de protótipo cedo,
   com FOV, distância e colisão de câmera testados no feel, não no papel.

### Inconsistências / pontos a definir
- Híbrido é forma estável jogável ou estado de transição com duração/custo?
- Transformação pode acontecer em qualquer lugar/hora? O que a lua muda de fato?
- Instinto é recurso, medidor de risco ou estado que altera controles/percepção?
- Exposição é simulada por NPC ou é um medidor global com eventos?
- Protagonista humano: identidade, gênero, voz, passado — nada definido ainda.
- Combate: lock-on, câmera livre, stamina compartilhada entre formas?
- Morte/falha: o que acontece ao cair em cada forma?

## 2. Recomendação técnica — engines

Critério decisivo: quem constrói é Muse (código, cenas, testes, renders de prova)
com Murilo julgando feel e direção no PC (GTX 1660 Ti). Não é uma equipe com
artista 3D e animador em tempo integral.

| Critério | Godot 4.7 | Unity | Unreal |
|---|---|---|---|
| Cenas editáveis por código | Texto (.tscn), diff limpo | YAML hostil/binário | Binário, editor obrigatório |
| Testes headless / CI | Sim, já é nosso pipeline | Parcial, pesado | Pesado |
| Render de prova sem editor | Sim (VM, Xvfb) | Não prático | Não |
| Animação 3D | AnimationTree, IK, procedural viável | Mecanim maduro, Asset Store | O melhor, mas exige artista |
| Transformação de modelo | Morph/scale/material por código | Possível, mais editor | Possível, mais editor |
| Combate 3ª pessoa | Construímos; sem framework pronto | Assets prontos pagos | Templates fortes |
| Desempenho 1660 Ti | Leve, low-poly sobra | Leve/médio | Pesado p/ nosso escopo |
| Custo/licença | Grátis, MIT | Grátis até receita alta | Royalties após limite |
| Curva p/ Murilo | Já conhece do Echoes | Nova | Nova e íngreme |
| Risco | Sem asset store grande | Depender de asset genérico | Escopo visual inalcançável |

**Recomendação: Godot 4.7, GDScript, Forward+ no PC e Compatibility para renders
de prova.** Unity só venceria se a estratégia fosse comprar sistemas prontos e
Murilo montar no editor. Unreal entregaria o visual que não temos equipe para
alimentar — é a parede do Echoes com outra roupa.

Direção visual sustentável: low-poly estilizado, noite como aliada. Silhueta da
fera desenhada por proporções (ombros, braços, focinho), pelagem por camadas de
geometria simples e shader de fresnel, névoa e luar fazendo o resto. Nada de
simulação de pelo, nada de textura fotorrealista.

## 3. Arquitetura inicial

Princípio: formas são dados, não classes separadas.

```
the-hollow-moon/
  project.godot
  scenes/
    main.tscn
    world/        # regiões: forsaken_valley, vila, floresta, santuario
    player/       # player.tscn (um corpo, três estados)
    npc/  enemies/  props/
  scripts/
    player/       # locomocao, transformacao, sentidos, combate
    forms/        # FormData (Resource): atributos, habilidades, interacoes
    ai/           # percepcao, patrulha, caca, fuga
    systems/      # instinto, lua, exposicao, save, eventos (signals)
    ui/           # HUD por forma, dialogos simples
  assets/         # modelos low-poly, materiais, audio
  tests/          # testes headless dos sistemas criticos
  docs/           # brief, decisoes, fundacao
```

- **Um Player, três estados.** Máquina de estados de transformação troca FormData,
  modelo visível, locomoção e conjunto de habilidades; atributos vêm do Resource.
- **Componentes separados:** locomoção (bípede/quadrúpede), sentidos (faro/audição),
  combate (hitbox/hurtbox por forma), interação (o que cada forma pode operar).
- **Percepção como sistema:** trilhas de cheiro são dados no mundo (emissores com
  tipo e idade), não partículas decorativas; híbrido/fera leem esses dados.
- **IA simples e legível:** aldeão (rotina, medo, rumor), caçador (patrulha, tocha,
  prata), presa (fuga). Behavior tree só se FSM não der conta.
- **Exposição e instinto como sistemas isolados** com sinais; entram no slice em
  versão mínima (medidor + consequências pontuais), não simulação completa.
- **Testes headless** para transformação, dano por forma, leitura de cheiro e save.
- Sem `#` em arquivos .tscn (regra aprendida no Echoes: corrompe o parse no 4.7).

## 4. Plano de vertical slice — "O Desaparecido"

Menor experiência que valida a identidade: a missão conceitual da seção 11,
condensada numa região pequena (borda da vila + floresta + ruína de santuário),
15–25 minutos.

1. **Humano:** chega à vila, conversa com 2 NPCs, examina a casa do desaparecido,
   encontra evidência que só faz sentido com sentidos lycan.
2. **Híbrido:** segue a trilha de cheiro pela floresta; audição revela caçadores
   ou a criatura antes de vê-los.
3. **Fera:** locomoção quadrúpede na perseguição; confronto em que a forma importa
   (ex.: escudo que só garras híbridas quebram, distância que só a fera fecha).
4. **Escolha:** voltar como humano e mentir, ou deixar a vila ver o que você é —
   exposição muda a reação final dos NPCs.
5. **Gancho:** na ruína, um sinal dos Antigos — a mitologia aparece sem ser explicada.

Etapas com portão de validação (não avançar sem feel aprovado por Murilo):
- E1 Fundação: projeto, humano, câmera, floresta/vila blockout, render de prova.
- E2 Transformação: três estados, quadrúpede, faro mínimo. **Portão: correr de
  quatro sob a lua é gostoso?**
- E3 Combate: um inimigo, transição de forma em luta. **Portão: trocar de forma
  no meio da luta é estratégia ou enfeite?**
- E4 Missão: NPCs, evidência, trilha, escolha de exposição.
- E5 Polimento do slice: áudio, HUD, menu, export Windows para teste.

Fora do slice, explicitamente: inventário completo, economia, progressão longa,
vampiros, linhagens jogáveis, mundo aberto, diálogo ramificado grande.

## 5. Próximas decisões (antes de implementar)

Em ordem de impacto, com minha recomendação marcada — decisão é de Murilo:

1. **Engine:** Godot 4.7 (recomendado) vs Unity/Unreal.
2. **Perspectiva:** terceira pessoa com câmera livre (recomendado); lock-on opcional.
3. **Estilo visual:** low-poly estilizado noturno (recomendado) — define todo o pipeline.
4. **Híbrido:** estado estável com custo vs transição temporária.
5. **Regra de transformação:** livre com custo de instinto/exposição (recomendado)
   vs restrita pela lua.
6. **Protagonista humano:** identidade e direção visual.
7. **Combate:** stamina compartilhada, parry só humano, finalizações só fera.
8. **Diálogo:** simples com escolhas pontuais no slice (recomendado).
9. **Falha/morte:** respawn em santuário/fogueira, custo em exposição ou tempo.
10. **Nome e tagline:** provisórios mantidos até o slice existir.
