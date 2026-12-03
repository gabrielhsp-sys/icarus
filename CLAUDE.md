# Icarus — instruções para agentes

Jogo em Godot 4.7.2 + GDScript, com elementos 3D modelados no Blender. Começou como trabalho do grupo;
desde 2026-10-31 Gabriel desenvolve sozinho e o design que vale é o de `docs/REWORK.md` (G-025).
Leia só o que a tarefa pedir.

## Onde está cada coisa

- **design do jogo: `docs/REWORK.md`** — conceito, glossário (partida, fase, pedaço, bênção, relíquia,
  carga de asa), mecânicas, ordem das etapas, ritmo medido e o que está **PENDENTE (Gabriel)**
- histórico do grupo: `docs/GROUP_SCOPE.md`, `docs/GROUP_SCOPE_COMPLEMENT.md` (transcrições fiéis;
  não editar) e `docs/GROUP-DECISIONS.md`; o que o rework substituiu está em G-025 de
  `docs/DECISIONS.md`
- pastas e padrões de assets (`.glb`, fundos PNG 1920×1080, sons), estilo visual e quem faz o
  quê: `README.md`, "Guia rápido"
- registro de decisões: `docs/DECISIONS.md` (decisões novas entram no fim); créditos: `docs/CREDITOS.md`
- estado atual e mudanças: `docs/CURRENT_STATE.md`, `docs/CHANGELOG.md`
- cenas, scripts, números de ajuste (`scripts/ajustes.gd`), efeitos e como desligar, e testes:
  `docs/ARQUITETURA.md`; referências de game feel: `docs/GAME-FEEL.md`
- como abrir, rodar e estrutura de pastas: `README.md`; passo a passo para integrantes:
  `docs/COMO-COMECAR.md`

Rótulos usados nos docs: **DECIDIDO (grupo)** · **PENDENTE (grupo)** · **TÉCNICO (verificado)**
(significado em `docs/GROUP-DECISIONS.md`) e, desde G-025, **DECIDIDO (Gabriel)** ·
**PENDENTE (Gabriel)** · **SUBSTITUÍDA (G-025)**.

## Regras

1. O escopo vem de `docs/REWORK.md`. Decisões do grupo (G-001 a G-024) só valem onde G-025 diz que
   valem. Não pare por "decisão do grupo": se a tarefa depender de um item **PENDENTE (Gabriel)** do
   `REWORK.md`, pare e diga que falta a decisão de Gabriel.
2. Use o Godot 4.7.2; outra versão pode reescrever os arquivos do projeto.
3. As decisões criativas (mecânicas, fases, arte, áudio, cronograma) são de Gabriel. Não invente
   design fora do `REWORK.md`; o que não estiver lá, proponha e pergunte. Ícaro, plataformas e
   inimigos em 3D; fundos em 2D (G-004, vale).
4. Valores de física, distâncias e tempos são tuning: implementar, testar, ajustar. Não registrar
   números "finais" nos docs.
5. Binários (`*.blend`, `*.glb`, `*.png`, `*.wav`, `*.ogg`) só via Git LFS. Nunca commitar
   `.godot/`, `.blend1`, builds exportados ou `.env`.
6. Arquivos `.import` e `.uid` gerados pelo Godot são versionados junto com o recurso.
7. Scripts em GDScript, em `scripts/`; cenas em `scenes/`; assets em
   `assets/{models,textures,audio,fonts,shaders,interface}/`. Fonte e asset só com licença livre
   (CC0 de preferência; CC-BY com crédito), com fonte e licença em `docs/CREDITOS.md`.
8. Não instalar pacotes de sistema, plugins ou serviços; não criar remoto, fazer push, alterar
   configurações do GitHub nem reescrever histórico sem pedido explícito.
9. Trabalhe numa branch; nunca commite nem faça push direto na `main`. Gabriel aprova (G-025). Sem
   push nem Pull Request até o rework estar pronto e aprovado por ele.
10. Antes de concluir uma mudança, rode a validação (abaixo) e exija código de saída 0.
11. Ao fim de uma mudança relevante, atualize `docs/CURRENT_STATE.md` e `docs/CHANGELOG.md`.

## Comandos

```bash
godot --path . --editor           # abre o editor
godot --path .                    # roda o jogo (ESC fecha)
godot --headless --path . --import # importa recursos; gera .uid/.import para commitar
godot --headless --path . --quit  # validação sem janela; exige código 0
godot --headless --path . --script res://scripts/testes/rodar_testes.gd  # regras; exige código 0
godot --headless --path . --script res://scripts/testes/fumaca_fluxo.gd  # fluxo inteiro; exige código 0
```

Com Godot via Flathub: `flatpak run org.godotengine.Godot` no lugar de `godot`.
