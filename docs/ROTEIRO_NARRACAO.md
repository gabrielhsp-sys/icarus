# Roteiro da narração

Decisão 5 de Gabriel (2026-11-27): as frases das cutscenes passam a ser narradas com a voz dele.
A regra (PROPOSTA, G-087):
- um arquivo por quadro;
- se o arquivo existe, o quadro dura a fala mais 0,8 s, e a música abaixa enquanto a voz fala;
- se não existe, o quadro segue como antes, só com o texto.

## Onde gravar

- **Pasta:** `assets/audio/narracao/`.
- **Nome do arquivo:** o da coluna "Arquivo"; a extensão pode ser `.wav`, `.ogg` ou `.mp3` (exemplo: `abertura_01.wav`).
- **Para entrar no jogo:**
  1. abra o editor (ou rode `godot --headless --path . --import`), para o Godot gerar o `.import`;
  2. faça o commit do áudio com o `.import`; o áudio vai pelo Git LFS.
- **Gravação:** mono ou estéreo, 44,1 ou 48 kHz, sem silêncio longo no começo nem no fim. O silêncio
  conta como fala e alonga o quadro.
- **Duração-alvo:** o tempo de hoje do quadro menos a folga de 0,8 s. Gravando nesse tempo, o ritmo
  da cena fica igual ao de hoje. Mais curto encurta o quadro, e mais longo o alonga; os dois
  funcionam.

## Abertura (8 quadros)

| Arquivo | Frase | Duração-alvo |
|---|---|---|
| `abertura_01` | Antes do céu, havia o Labirinto. | até 7,2 s |
| `abertura_02` | Dédalo o construiu para o rei Minos. E, por conhecer o caminho, foi trancado nele com seu filho. | até 9,2 s |
| `abertura_03` | Nenhuma porta se abre para quem conhece todas. | até 7,2 s |
| `abertura_04` | Então Dédalo olhou para cima. | até 5,7 s |
| `abertura_05` | Penas, fio e cera. | até 5,7 s |
| `abertura_06` | Nem perto demais do mar, que a água pesa as penas. Nem perto demais do Sol, que o calor desfaz a cera. | até 9,2 s |
| `abertura_07` | E lá no alto, alguém ouviu. | até 7,2 s |
| `abertura_08` | Voe, Ícaro. | até 10,2 s |

## Final do mito (sem as relíquias)

| Arquivo | Frase | Duração-alvo |
|---|---|---|
| `mito_01` | Ícaro subiu mais alto do que qualquer um antes dele. | até 5,7 s |
| `mito_02` | Perto do Sol, a cera amoleceu e as penas se soltaram. | até 5,7 s |
| `mito_03` | E o céu o devolveu ao mar. | até 5,2 s |
| `mito_04` | Quem voa perto demais do sol aprende o caminho de volta. | até 6,2 s |

## Final das asas de ouro (com as 3 relíquias)

| Arquivo | Frase | Duração-alvo |
|---|---|---|
| `coracao_01` | E as asas de ouro o levaram ao coração do Sol. | até 4,2 s |
| `ouro_01` | As relíquias de Dédalo seguraram a luz do Sol. | até 5,7 s |
| `ouro_02` | O Sol se apagou devagar, e a cera não derreteu. | até 5,7 s |
| `ouro_03` | Desta vez, a cera aguentou. Ícaro voa livre. | até 6,2 s |

O quadro `creditos_01`, onde os créditos sobem, não tem frase. Uma gravação com esse nome também
tocaria.

## De onde vêm as frases e os tempos

- **Frases:**
  - `Textos.ABERTURA`, `Textos.FINAL_DO_MITO` e `Textos.FINAL_DAS_ASAS`, em `scripts/textos.gd`.
  - Mudou uma frase lá? Atualize esta tabela.
- **Tempos de hoje:**
  - `Ajustes.TEMPOS_DOS_QUADROS_DA_ABERTURA`, `TEMPOS_DO_FINAL_DO_MITO` e `TEMPOS_DO_FINAL_DAS_ASAS`, em `scripts/ajustes.gd`.
  - Valores atuais: 8,0 / 10,0 / 8,0 / 6,5 / 6,5 / 10,0 / 8,0 / 11,0 s; 6,5 / 6,5 / 6,0 / 7,0 s; e 5,0 / 6,5 / 6,5 / 7,0 s.
- **Folga e música:**
  - `Ajustes.FOLGA_DEPOIS_DA_FALA` (0,8 s);
  - `Ajustes.MUSICA_DEBAIXO_DA_VOZ` (−12 dB).
