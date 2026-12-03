<div align="center">

<img src="docs/imagens/readme/banner.webp" alt="Icarus: Ícaro salta do penhasco rumo ao Senhor do Sol" width="100%">

<h3>Um jogo de plataforma vertical em 3D inspirado no mito grego de Ícaro</h3>

<p>
  <a href="https://github.com/gabrielhsp-sys/icarus/releases/tag/v1.0"><img src="https://img.shields.io/badge/BAIXAR-Icarus%201.0%20(.exe)-E8A33D?style=for-the-badge&logo=windows&logoColor=white" alt="Baixar o Icarus 1.0"></a>
</p>

<p>
  <img src="https://img.shields.io/badge/status-entregue%20%C2%B7%20v1.0-2EA043?style=flat-square" alt="Status: entregue, versão 1.0">
  <img src="https://img.shields.io/badge/Godot-4.7.2-478CBF?style=flat-square&logo=godotengine&logoColor=white" alt="Godot 4.7.2">
  <img src="https://img.shields.io/badge/GDScript-355570?style=flat-square&logo=godotengine&logoColor=white" alt="GDScript">
  <img src="https://img.shields.io/badge/Blender-modelos%203D-F5792A?style=flat-square&logo=blender&logoColor=white" alt="Blender">
  <img src="https://img.shields.io/badge/Windows-64%20bits-0078D6?style=flat-square&logo=windows11&logoColor=white" alt="Windows 64 bits">
  <img src="https://img.shields.io/badge/testes-302%20passando-2EA043?style=flat-square" alt="302 testes passando">
  <img src="https://img.shields.io/badge/UNIFAL--MG-Computação%20Gráfica-8B2E1F?style=flat-square" alt="UNIFAL-MG, Computação Gráfica">
</p>

<p>
  <a href="#-baixar-e-jogar"><b>Jogar</b></a> ·
  <a href="#-a-história"><b>História</b></a> ·
  <a href="#-como-é-uma-partida"><b>Partida</b></a> ·
  <a href="#-o-jogo"><b>O jogo</b></a> ·
  <a href="#-controles"><b>Controles</b></a> ·
  <a href="#-computação-gráfica-por-dentro"><b>Computação Gráfica</b></a> ·
  <a href="#-o-grupo"><b>Grupo</b></a> ·
  <a href="#-documentação"><b>Docs</b></a>
</p>

</div>

---

## 🏛️ Sobre

Ícaro e Dédalo estão presos no Labirinto do rei Minos. Com penas, fio e cera, Dédalo faz asas, e
Ícaro sobe: **cinco fases, de Creta até o céu**, pulando, planando, atirando flechas em guardas,
harpias, grifos e espíritos de fogo, juntando bênçãos dos deuses e engenhocas de Dédalo. Lá no alto
espera o **Senhor do Sol**. Com as três relíquias de Dédalo existe um **final secreto**; sem elas, o
mito termina como todo mundo conhece.

Feito em **Godot 4.7.2** para a disciplina de **Computação Gráfica da UNIFAL-MG**: personagens,
plataformas e inimigos em 3D, com modelos do Blender, sobre cenários 2D desenhados em shader.

## 📥 Baixar e jogar

<table>
<tr>
<td width="55%">

1. Baixe o **`Icarus.exe`** (ou o `Icarus-1.0.zip`) na
   **[Release 1.0](https://github.com/gabrielhsp-sys/icarus/releases/tag/v1.0)**.
2. Abra com dois cliques. **Não precisa instalar nada**: é um arquivo só.
3. Se o Windows mostrar *"O Windows protegeu o computador"* (o `.exe` não tem assinatura digital),
   clique em **Mais informações** → **Executar assim mesmo**.

Windows de 64 bits. Sem Vulkan nem Direct3D 12, o jogo passa sozinho para o OpenGL.

> **Apresentação:** dentro do jogo, **F1** abre o menu de demonstração, que leva direto a qualquer
> fase, ao chefe, aos finais e às cutscenes.

</td>
<td width="45%">

<img src="docs/imagens/subida.png" alt="Ícaro em Creta, com o tutorial de A e D" width="100%">

</td>
</tr>
</table>

## 📜 A história

<div align="center">
<img src="docs/imagens/readme/historia.gif" alt="A cutscene de abertura do jogo, quadro a quadro" width="720">
<br><sub>A abertura do jogo: oito ilustrações contam o mito antes da primeira fase.</sub>
</div>

<details>
<summary><b>Os dois finais (spoiler)</b></summary>
<br>

| 🌊 Final verdadeiro: o mito | ✨ Final secreto: o Voo de Ouro |
|:---:|:---:|
| <img src="docs/imagens/readme/mito_02.webp" width="100%"> | <img src="docs/imagens/readme/coracao_01.webp" width="100%"> |
| <img src="docs/imagens/readme/mito_03.webp" width="100%"> | <img src="docs/imagens/readme/ouro_03.webp" width="100%"> |
| Sem as três relíquias, a supernova do Sol derrete a cera. Ícaro cai, e o céu o devolve ao mar. | Com as três relíquias, elas viram asas de ouro: Ícaro sobe na vertical, atravessa a supernova e dá o golpe final no coração do Sol. |

</details>

## 🧭 Como é uma partida

```mermaid
flowchart LR
    A([🏛️ Abertura]) --> B[Creta]
    B --> C[Cidade]
    C --> D[Subida]
    D --> E[Nuvens]
    E --> F[Céu]
    F --> G{{☀️ Senhor do Sol}}
    G -- sem as 3 relíquias --> H([🌊 O mito: Ícaro cai])
    G -- com as 3 relíquias --> I([✨ Voo de Ouro]) --> J([🌅 Final secreto])
    B -. sem penas .-> K[Fim da partida]
    K -. penas douradas .-> L[🔨 Oficina de Dédalo]
    L -.-> B
```

Cada partida monta as fases com pedaços desenhados à mão e sorteados, no estilo de Dead Cells. Morrer
faz parte: o que você ganhou vira melhoria permanente na Oficina, e as relíquias achadas ficam
guardadas para as próximas partidas.

## 🏹 O jogo

<div align="center">
<img src="docs/imagens/chefe.png" alt="A batalha contra o Senhor do Sol" width="80%">
<br><sub>O Senhor do Sol: acerte o olho das mãos quando abrir.</sub>
</div>
<br>

| | |
|---|---|
| 🪶 **Penas** | são a vida de Ícaro: sem nenhuma, ele cai. |
| 🧵 **Fio de Ariadne** | um carretel que puxa Ícaro de volta numa queda para fora da tela. |
| ⚙️ **Engenhocas de Dédalo** | duas habilidades ativas em Q e E, achadas em baús. |
| ⚡ **Bênçãos do Olimpo** | escolha 1 entre 3 nos altares: Hermes, Zeus, Ártemis, Atena e Éolo. |
| 🏺 **Relíquias de Dédalo** | três, escondidas em caminhos arriscados; decidem o final. |
| 🪙 **Dracmas e penas douradas** | a moeda da partida (loja de Hermes) e a moeda permanente (Oficina). |
| 🏆 **Conquistas** | cada uma dá penas douradas. |
| ♿ **Acessibilidade** | três dificuldades, tutorial com ícones das teclas, menos clarões e menos tremor na pausa. |

<details>
<summary><b>Inimigos por fase</b></summary>
<br>

| Fase | Inimigos |
|---|---|
| Creta | guarda; guarda com escudo |
| Cidade | guarda; com escudo; guarda em torre, que atira de longe |
| Subida | harpia, que mergulha com aviso |
| Nuvens | grifo, que investe na horizontal com aviso |
| Céu | espírito de fogo; fênix, que renasce uma vez |

Todo ataque inimigo é anunciado antes de acertar. A partir da Cidade aparecem inimigos de elite, com
borda dourada.

</details>

## 🎮 Controles

| Tecla | O que faz |
|:---:|---|
| <kbd>A</kbd> <kbd>D</kbd> | andar |
| <kbd>Espaço</kbd> | pular (segure para ir mais alto); no ar, bater as asas e, segurando, planar |
| <kbd>Shift</kbd> | dash |
| 🖱️ Mouse | mirar; clique para atirar (segure para atirar sem parar) |
| <kbd>Q</kbd> <kbd>E</kbd> | engenhocas de Dédalo |
| <kbd>Esc</kbd> | pausa: volume, menos clarões, menos tremor, refazer o tutorial |
| <kbd>Espaço</kbd> segurado | pular a cutscene |
| <kbd>F1</kbd> | dentro do jogo: menu de demonstração (fases, chefe, finais, cutscenes) |

No Voo de Ouro, Ícaro sobe sozinho: <kbd>A</kbd> e <kbd>D</kbd> (ou as setas) o levam para os lados,
para passar pelo vão das faixas de fogo.

## 🧪 Computação Gráfica por dentro

O jogo foi feito para mostrar técnicas de Computação Gráfica. Algumas delas:

| Técnica | Onde |
|---|---|
| toon shading em faixas, borda de luz (rim) e sombra colorida | [`toon.gdshader`](assets/shaders/toon.gdshader) |
| contorno por casca invertida (inverted hull) | [`contorno.gdshader`](assets/shaders/contorno.gdshader) |
| céu procedural por altura: fBm, ruído "ridged", nuvens com distorção de domínio, parallax e perspectiva atmosférica | [`ceu_por_altura.gdshader`](assets/shaders/ceu_por_altura.gdshader) |
| sombra em tempo real (shadow map ortogonal) e geometria só-sombra | [`luz_e_sombra.tscn`](scenes/chefe/luz_e_sombra.tscn), [`faz_sombra.gd`](scripts/chefe/faz_sombra.gd) |
| função de luz própria (`light()`) e raios de luz (god rays) procedurais | [`luz_e_sombra.gdshader`](assets/shaders/luz_e_sombra.gdshader) |
| teste de visibilidade por raio contra caixas (ray–AABB, método dos slabs) | [`sombra.gd`](scripts/logica/sombra.gd) |
| bloom em HDR, tonemap Filmic e névoa por altura | [`ambiente_da_subida.gd`](scripts/efeitos/ambiente_da_subida.gd) |
| desenho por distância (SDF) em shader | [`aviso_de_ataque.gdshader`](assets/shaders/aviso_de_ataque.gdshader), [`medalhao.gdshader`](assets/shaders/medalhao.gdshader) |
| billboard no shader de vértice | [`icone_do_sol.gdshader`](assets/shaders/icone_do_sol.gdshader) |
| malha gerada por código (triangulação de polígono) | [`forma_de_pena.gd`](scripts/efeitos/forma_de_pena.gd) |
| animação por quadros-chave do Blender (glTF) com mistura entre clipes | [`modelo_do_icaro.gd`](scripts/icaro/modelo_do_icaro.gd) |

A lista completa, com mais de 30 técnicas, está em
[Técnicas de CG usadas](docs/REWORK.md#técnicas-de-cg-usadas).

## 👥 O grupo

<div align="center">

| Área | Quem |
|---|---|
| 💻 Programação | Gabriel Henrique Silva Pereira e Guilherme Falcucci |
| 🧊 Modelos 3D | Danilo Firme e Luiz Augusto; Ícaro modelado por Guilherme Falcucci |
| 🎨 Arte 2D (fundos e telas) | Diogo Peixoto e Gabriela Caproni |
| 🎵 Efeitos sonoros e música tema | Gabriel Henrique Silva Pereira |

</div>

Músicas, sons, modelos de terceiros e fontes, com autor e licença, estão em
[`docs/CREDITOS.md`](docs/CREDITOS.md). As ilustrações das cutscenes foram geradas com o Gemini
(Google) e editadas pelo grupo.

## 📚 Documentação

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

<details>
<summary><b>🛠️ Abrir o projeto no Godot</b></summary>
<br>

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

</details>

<details>
<summary><b>📁 Guia rápido para quem for mexer no projeto</b></summary>
<br>

O passo a passo de instalação e do dia a dia com Git está em [Como começar](docs/COMO-COMECAR.md).

**Onde colocar cada coisa**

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

**Estilo visual:** Grécia estilizada (G-031): low-poly com paleta de mito grego (terracota, mármore,
azul do Egeu, dourado), formas simples e contorno nos personagens. As cores ficam numa fonte única,
`scripts/paleta.gd`. Ícaro, plataformas e inimigos são 3D; fundos e telas são 2D.

**Estrutura de pastas**

```text
project.godot     configuração do projeto Godot
scenes/           cenas (.tscn); scenes/telas/tela_inicial.tscn é a cena principal
scripts/          scripts GDScript (.gd); scripts/ajustes.gd guarda os números de ajuste
scripts/testes/   testes, fumaça, sondas e a captura de telas
assets/           modelos, texturas, interface, áudio, fontes e shaders (binários via Git LFS)
docs/             design, decisões, estado, arquitetura, créditos e o LEIAME do .zip
```

A pasta `.godot/` é cache local e fica fora do Git.

</details>

<div align="center">
<br>
<sub>Icarus · um jogo do grupo de Computação Gráfica · UNIFAL-MG · 2026</sub>
</div>
