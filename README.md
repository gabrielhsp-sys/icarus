# Icarus

![Ícaro salta do penhasco rumo ao Sol, na cutscene de abertura](docs/imagens/abertura.png)

Icarus é um jogo de plataforma vertical em 3D inspirado no mito grego de Ícaro, feito em Godot para
a disciplina de Computação Gráfica (UNIFAL-MG). Ícaro foge de Creta subindo por cinco fases, da
Terra ao Céu, com asas de cera: pula, plana, atira flechas nos guardas e nas criaturas do caminho e
junta bênçãos dos deuses e engenhocas de Dédalo. No alto espera o Senhor do Sol; com as três
relíquias de Dédalo há um final secreto, e sem elas o mito termina como todo mundo conhece.

## Baixar e jogar

1. Baixe o `Icarus-1.0.zip` (ou só o `Icarus.exe`) na
   [Release 1.0](https://github.com/gabrielhsp-sys/icarus/releases/tag/v1.0).
2. Descompacte e abra o `Icarus.exe` com dois cliques. Não precisa instalar nada.
3. O Windows pode mostrar "O Windows protegeu o computador", porque o `.exe` não tem assinatura
   digital. Clique em **Mais informações** e depois em **Executar assim mesmo**.

Feito para Windows de 64 bits (testado no Windows 11). O jogo usa Vulkan e, num computador sem
Vulkan nem Direct3D 12, passa sozinho para o OpenGL.

## Controles

| Tecla | O que faz |
|---|---|
| A e D | andar |
| Espaço | pular (segure para ir mais alto); no ar, aperte para bater as asas e segure para planar |
| Shift | dash |
| Mouse | mirar; clique para atirar (segure para atirar sem parar) |
| Q e E | usar as engenhocas de Dédalo |
| Esc | pausar (volume, menos clarões, menos tremor, refazer o tutorial) |
| Espaço segurado | pular a cutscene |
| F1 (dentro do jogo) | menu de demonstração: ir a qualquer fase, ao chefe, aos finais e às cutscenes; F1 de novo fecha |

No voo de ouro (o final com as 3 relíquias), Ícaro sobe sozinho: A e D (ou as setas) o levam para
os lados, para passar pelo vão das faixas de fogo.

| | |
|---|---|
| ![A subida em Creta, com o tutorial de A e D](docs/imagens/subida.png) | ![A batalha contra o Senhor do Sol](docs/imagens/chefe.png) |

## O grupo

Icarus, um jogo do grupo de Computação Gráfica, UNIFAL-MG.

| Área | Quem |
|---|---|
| Programação | Gabriel Henrique Silva Pereira e Guilherme Falcucci |
| Modelos 3D | Danilo Firme e Luiz Augusto; Ícaro modelado por Guilherme Falcucci |
| Arte 2D (fundos e telas) | Diogo Peixoto e Gabriela Caproni |
| Efeitos sonoros e música tema | Gabriel Henrique Silva Pereira |

Músicas, sons, modelos de terceiros e fontes, com autor e licença, estão em
[`docs/CREDITOS.md`](docs/CREDITOS.md). As ilustrações das cutscenes foram geradas com o Gemini
(Google) e editadas pelo grupo.

## Abrir o projeto no Godot

Use o **Godot 4.7.2** (outra versão pode regravar os arquivos do projeto) e o
[Git LFS](https://git-lfs.com/), que guarda os arquivos grandes (modelos, imagens e sons).

1. `git lfs install` e `git clone https://github.com/gabrielhsp-sys/icarus.git`.
2. No Godot 4.7.2, **Importar** e escolha o `project.godot` da pasta `icarus`.
3. **F5** roda o jogo. O menu de teste (**F1**, dentro do jogo) leva a qualquer fase, ao chefe,
   aos finais, deixa invencível e tem outros atalhos. Ele existe no editor e no `.exe` 1.0, que é um
   export de debug (G-102); um export de release não o tem.

Pelo terminal (no Windows, troque `godot` pelo caminho do executável do Godot):

```bash
godot --path . --editor                                                 # abre o editor
godot --path .                                                          # roda o jogo
godot --headless --path . --quit                                        # valida; deve sair com código 0
godot --headless --path . --script res://scripts/testes/rodar_testes.gd # testes das regras
godot --headless --path . --script res://scripts/testes/fumaca_fluxo.gd # o fluxo inteiro, do menu aos finais
```

## Guia rápido

Para quem for mexer no projeto. O passo a passo de instalação e do dia a dia com Git está em
[Como começar](docs/COMO-COMECAR.md).

### Onde colocar cada coisa

| O quê | Pasta | Como |
|---|---|---|
| modelos 3D | `assets/models/` | `.glb` exportado do Blender: File → Export → glTF 2.0, formato `.glb`. Nome em minúsculo e sem espaço (ex.: `icaro.glb`). Escala real: 1 unidade = 1 metro |
| texturas e imagens 2D | `assets/textures/`, `assets/interface/` | PNG ou JPG |
| sons e músicas | `assets/audio/` | `.ogg` ou `.wav`; candidatos de cada som em `assets/audio/sons/<ação>/`, com fonte e licença em `fontes.cfg` |
| fontes | `assets/fonts/` | só com licença livre (OFL) |
| shaders | `assets/shaders/` | `.gdshader` |

Quando você põe um arquivo no projeto, o Godot cria um `.import` (e às vezes um `.uid`) ao lado
dele. Faça commit dos dois juntos. Asset de fora só com licença livre e uma linha em
[`docs/CREDITOS.md`](docs/CREDITOS.md).

### Estilo visual

Grécia estilizada (G-031): low-poly com paleta de mito grego (terracota, mármore, azul do Egeu,
dourado), formas simples e contorno nos personagens. As cores ficam numa fonte única,
`scripts/paleta.gd`. Ícaro, plataformas e inimigos são 3D; fundos e telas são 2D.

### Onde está cada coisa

| Pergunta | Onde |
|---|---|
| Qual é o design do jogo? | [`docs/REWORK.md`](docs/REWORK.md) |
| Por que cada decisão foi tomada, em ordem? | [`docs/DECISIONS.md`](docs/DECISIONS.md) |
| O que existe hoje e como foi verificado? | [`docs/CURRENT_STATE.md`](docs/CURRENT_STATE.md) |
| Como o código está montado e onde ficam os números de ajuste? | [`docs/ARQUITETURA.md`](docs/ARQUITETURA.md) |
| De onde vêm os efeitos e o game feel? | [`docs/GAME-FEEL.md`](docs/GAME-FEEL.md) |
| O que mudou e quando? | [`docs/CHANGELOG.md`](docs/CHANGELOG.md) |
| Quem fez o quê e as licenças | [`docs/CREDITOS.md`](docs/CREDITOS.md) |
| O texto original do grupo e as decisões do grupo | [`docs/GROUP_SCOPE.md`](docs/GROUP_SCOPE.md), [`docs/GROUP_SCOPE_COMPLEMENT.md`](docs/GROUP_SCOPE_COMPLEMENT.md), [`docs/GROUP-DECISIONS.md`](docs/GROUP-DECISIONS.md) |
| Regras para agentes de IA (Claude Code) | [`CLAUDE.md`](CLAUDE.md) |

### Estrutura de pastas

```text
project.godot     configuração do projeto Godot
scenes/           cenas (.tscn); scenes/telas/tela_inicial.tscn é a cena principal
scripts/          scripts GDScript (.gd); scripts/ajustes.gd guarda os números de ajuste
scripts/testes/   testes, fumaça, sondas e a captura de telas
assets/           modelos, texturas, interface, áudio, fontes e shaders (binários via Git LFS)
docs/             design, decisões, estado, arquitetura, créditos e o LEIAME do .zip
```

A pasta `.godot/` é cache local e fica fora do Git.
