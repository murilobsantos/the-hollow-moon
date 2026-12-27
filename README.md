# The Hollow Moon

*When the moon remembers what man has forgotten.*

RPG de ação lycan em dark fantasy, low-poly noturno, feito em **Godot 4.7**.
O jogador alterna entre três formas — humano, híbrido e fera — num vale
medieval esquecido: de dia (e como humano) ele pertence à vila; à noite,
a fera caça. A fantasia central: **gostar de ser humano e gostar de ser
lobisomem**, com a transformação como mecânica e identidade, não só um botão.

## Estado atual

Fundação jogável v0.1 (dez/2026): vila/floresta/santuário em blockout com
assets low-poly, três formas com transformação, corrida quadrúpede da fera,
trilha de cheiro até a presa, caçador de bruxas com tocha, HUD de
instinto/exposição. Marco atual: fazer a tela ler "estou controlando um
lobisomem" (silhueta, peso de movimento/câmera, identidade da floresta)
antes de adicionar sistemas novos.

## Como rodar

1. Abra `game/project.godot` no Godot 4.7 (Forward+).
2. Rode a cena principal (`scenes/main.tscn`).

Controles: WASD mover · mouse câmera · Shift correr (na fera: quadrúpede) ·
1/2/3 ou F transformar · V faro (híbrido/fera) · Espaço pular ·
clique esquerdo atacar · Esc soltar o mouse.

Objetivo do protótipo: seguir a trilha de cheiro da vila até a presa,
caçá-la como fera e voltar sem elevar a exposição. Instinto drena nas
formas lycan e regenera como humano; exposição sobe perto da vila/caçador.

Teste headless:

```text
godot --headless --path game -s res://tests/test_foundation.gd
```

## Estrutura

- `game/` — projeto Godot (cenas, scripts, assets integrados, testes).
- `docs/` — fundação de design v0.1, análise inicial e estudo de engine/assets.

## Créditos e licenças

Ver [CREDITS.md](CREDITS.md). Resumo: modelos do elenco e do mundo gerados
com Meshy (CC BY 4.0, atribuição devida); peças de vila/floresta do
0 A.D. / Wildfire Games (CC BY-SA 3.0, atribuição e share-alike sobre os
derivados desses assets — ver `game/assets/0ad/MANIFESTO.md`).

Código e design: Murilo Barbosa dos Santos. Projeto em desenvolvimento,
sem licença de código definida por enquanto — todos os direitos reservados
sobre o código e o design originais.
