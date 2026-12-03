# Estado atual

Atualizado em: 2026-12-03

## Projeto entregue (2026-12-03)

**Icarus 1.0 é a versão final entregue** para a disciplina de Computação Gráfica (UNIFAL-MG),
apresentada em 2026-12-03.

- código na `main` (PRs #8 e #9); repositório público desde 2026-12-03;
- `.exe` na [Release v1.0](https://github.com/gabrielhsp-sys/icarus/releases/tag/v1.0) (export de
  debug com o F1, G-102), um arquivo só, sem instalação;
- README de vitrine com a história, os finais, o fluxo da partida, os controles e as técnicas de CG.

Mudanças depois da entrega entram numa branch nova e num Pull Request para a `main`.

## Icarus 1.0: abertura, bug do A/D, ícone, `.exe` final com o F1 e repositório organizado (decisões 1–7 de Gabriel e G-102, 2026-12-02)

Branch `rework/teste-amigos`. Prints, vídeos, logs e o plano (`PLANO.md`) ficam fora do repositório,
em `C:\Users\DarkOS\Dev\tests\icarus-fechamento-2026-12-02\`.

| Bloco | O quê | Situação |
|---|---|---|
| 0 | base em `92f245b`: `--quit` 0, 303 testes, fumaça 266; a branch não existia no `origin` (140 commits à frente de `origin/main`) | feito |
| 1 | abertura (G-097): o save do computador de Gabriel já a marcava como vista; sem save, o `.pck` exportado abre a abertura com as 8 ilustrações e a trilha; etapa nova na fumaça (`a4a5f1c`) | feito |
| 2 | A/D (G-096): `RESET` como referência da mistura; regressão nas 20 trocas; vídeo antes e depois (`10087b8`) | feito |
| 3 | trilhas fixadas (G-094) e narração removida (G-095) (`7f1e1f6`) | feito |
| 4 | ícone (G-098) e queda para OpenGL (G-099) (`e766a54`) | feito |
| 5 | aviso de conquista no clarão (G-100); robô do chefe nos 3 modos (`22263eb`) | feito |
| 6 | README, LEIAME, créditos, decisões G-093 a G-101, `VERSAO` "1.0", varredura de segredos (`a92024d`) | feito |
| 7 | `.exe` de release e `Icarus-1.0.zip` em `C:\Users\DarkOS\Dev\builds\icarus\2026-12-02-final\` | feito |
| 8 | verificação final; revisão em dois eixos aplicada (`RESET` salvo como `.tres`, a etapa da versão na fumaça); push, Pull Request "Icarus 1.0" (sem merge) e Release `v1.0` | feito |
| 9 | `.exe` final com o F1 (G-102): `--export-debug` do mesmo código em `C:\Users\DarkOS\Dev\builds\icarus\2026-12-02-final-f1\`, LEIAME com a seção do F1, zip e `SHA256SUMS.txt` novos; os 3 anexos da Release `v1.0` trocados | feito |

Verificação final:
- **base:** `--quit` 0; 302 testes, 0 falhas; fumaça 269 etapas, 0 falhas.
- **robô do chefe atento, com as 3 relíquias, uma semente por processo:** Fácil 2/2 e Normal 2/2.
  No Difícil, a semente 1 venceu e a semente 2 perdeu no coração. Rodada sozinha, a semente 2 venceu
  uma vez (105 s) e perdeu outra, com o mesmo código de jogo: é variação do robô. O voo leva 18,7 s,
  com 0 golpes e 0 empurrões.
- **`.exe` 1.0 final, com o F1 (G-102)** (`C:\Users\DarkOS\Dev\builds\icarus\2026-12-02-final-f1\`, é o que está na Release):
  - `Icarus.exe`: 127.808.672 bytes, `--export-debug` de `63a0778` (o código de jogo é o de `d0c2d13`), um arquivo só, ícone próprio, sem console (nenhum `Icarus.console.exe`);
  - `Icarus-1.0.zip`: 56.754.461 bytes, com o `LEIAME.txt` (seção do F1, aviso do SmartScreen); `SHA256SUMS.txt` ao lado;
  - copiado sozinho para uma pasta nova, com `APPDATA` vazio: `--headless --quit-after 600` sai 0; com janela e gravando: tela inicial com "1.0", "Jogar", abertura pulada, subida e o F1 aberto (`f1-limpo\exe_f1.mp4` na pasta de testes);
  - o ícone aparece no Explorer (`f1-icone\explorer_icone.png`);
  - `--quit` 0; 302 testes, 0 falhas; fumaça 269 etapas, 0 falhas (com "o menu de teste existe na build de debug");
  - o debug imprime ao fechar "2 resources still in use" (o achado da música, abaixo); não aparece para quem joga.
- **`.exe` 1.0 de release, sem o F1** (`C:\Users\DarkOS\Dev\builds\icarus\2026-12-02-final\`, fica guardado, fora da Release desde G-102):
  - `Icarus.exe`: 133.900.448 bytes (exportado de `d0c2d13`), release (sem o F1), subsistema de janela (sem console);
  - `Icarus-1.0.zip`: 60.393.414 bytes, com o `LEIAME.txt`;
  - o ícone aparece no arquivo e na janela (extraído pelo Windows);
  - copiado sozinho para uma pasta nova, com `APPDATA` vazio, `--headless --quit-after 600` sai 0;
  - com janela e gravando, abre a abertura no primeiro "Jogar", pula com o Espaço segurado e entra
    na subida;
  - com `--rendering-driver opengl3`, roda em OpenGL 3.3.

**Próximo passo (Gabriel):**
- dar acesso ao professor: o repositório é privado (colaborador ou visibilidade, decisão dele);
- revisar e fazer o merge do Pull Request "Icarus 1.0" (G-012);
- se quiser outro ícone, os candidatos (a) e (b) estão na pasta de testes;
- confirmar duas coisas: a abertura só no primeiro "Jogar" (G-097) e o `RESET` salvo como exceção à
  regra "sem animação por script" (G-096).

Achados:
- **repositório privado:** o professor só abre a Release com acesso ao repositório (mudar a
  visibilidade ou chamar colaborador é com Gabriel);
- **saída do jogo:** o Godot acusa "resources still in use" quando o jogo fecha com a música tocando
  (a `musica_tema.ogg` e a reprodução dela); não aparece para quem joga; parar a música no
  `_exit_tree` do `Sons` não resolveu e saiu;
- **robô do chefe:** a semente 2 do Difícil perde quando roda depois da semente 1 no mesmo processo
  e vence sozinha (variação conhecida, uma semente por processo);
- **Compatibility (OpenGL):** a arena do chefe fica sem o brilho e com o céu branco;
- **caminhos com o usuário do Windows** (`C:\Users\DarkOS\...`) aparecem em docs (pastas de teste e
  de build); não há log versionado nem segredo.

## Ícaro novo com as animações antigas, voo vertical, clarão, trilhas e narração, créditos do grupo e `.exe` (decisões 1–9 de Gabriel, 2026-11-27), feito

Branch `rework/teste-amigos`, sem push. Prints, vídeos, logs, o plano (`PLANO.md`), a spec da revisão,
a auditoria de interface e o resumo dos termos do Gemini ficam fora do repositório, em
`C:\Users\DarkOS\Dev\tests\icarus-icaro-novo-voo-vertical-2026-11-27\`.

| Bloco | O quê | Situação |
|---|---|---|
| 0 | base em `85fde62`: `--quit` 0, 298 testes, fumaça 257; vídeo de referência do Ícaro (`ref/movimento.mp4`) | feito |
| 1 | modelo novo preparado (G-083): 8 peças achadas por posição e forma e renomeadas; normais para fora em 11 malhas espelhadas e 7 com faces misturadas; `.glb` válido, 73 mil triângulos (`9cacfe7`) | feito |
| 2 | clipes antigos convertidos para o repouso novo; troca no jogo e na tela inicial; vitrine e vídeo lado a lado; `teste_icaro_novo` (`fd15114`) | feito |
| 3 | voo vertical (G-084, G-085): faixas que empurram 2 m e atrasam; causa das rodelas inertes; testes forçando a colisão; robô e fumaça (`656a14e`) | feito |
| 4 | clarão sem as relíquias (G-086), fumaça primeiro (`1376f5e`) | feito |
| 5 | trilhas (G-088), 3 candidatas por momento no F1, e narração (G-087) com `ROTEIRO_NARRACAO.md` (`514b22d`) | feito |
| 6 | créditos só do grupo e cartão da pontuação (G-089); auditoria de interface aplicada (`a494df8`) | feito |
| 7 | LEIAME, preset sem os `.glb` fora de uso (G-090), as duas intermitências da fumaça, termos do Gemini (`9816e38`) | feito |
| 8 | revisão em dois eixos aplicada; arco a 4,00/s de verdade (G-092); docs; `.exe` (`3a4bcb2`) | feito |

Verificação final:
- **base:** `--quit` 0; 303 testes, 0 falhas; fumaça 266 etapas, 0 falhas (~160 s).
- **robô do chefe atento, com as 3 relíquias, sementes 1 e 2:** 2/2 nos 3 modos (Fácil, Normal e
  Difícil). O voo leva 18,7 s, sendo 3 s das relíquias e 15,7 s de voo, com 0 empurrões e 0 golpes, e
  ninguém morre. Sem relíquias, no Normal: chega ao mito.
- **subida no Normal, uma semente por processo:**
  - ingênuo: 401 e 401 m (base: 406 e 401 m);
  - atirador: 885 e 898 m (base: 816 e 898 m).
- **`.exe` de debug:** `C:\Users\DarkOS\Dev\builds\icarus\2026-11-28-b\Icarus.exe`, versão "teste
  2026-11-28", 136.180.448 bytes (o de 2026-11-27 tinha 143.857.864).
  - `Icarus-teste-2026-11-28-b.zip`: 64.725.066 bytes, com o `LEIAME.txt`.
  - `Icarus.exe --headless --quit-after 600` sai 0.

Achados:
- **arco:** desde `d4bf62e` dava 3,75 flechas/s, não 4. O motivo era um resto de ponto flutuante no
  `== 0.0`; a fumaça antiga não via (G-092).
- **intermitências da fumaça:**
  - a do escudo era uma plataforma do nível sorteado no caminho da flecha (~10% dos lugares);
  - a da abertura era o limite único de 3 s somando o pulo ao carregar do `Jogo`.
  - As duas foram corrigidas na própria fumaça.
- **aviso de conquista:** fica por cima do branco do clarão.
- **créditos:** os docs do grupo só têm os primeiros nomes. Os sobrenomes (Firme, Augusto, Peixoto,
  Caproni) vêm do texto-base de Gabriel (**needs-verification**).

**Próximo passo (Gabriel):**
- jogar o `.exe`: o Ícaro novo, o voo vertical (se o vão lê a tempo, se o empurrão se sente, se
  15–16 s é bom), o clarão e os créditos;
- escolher no F1 a trilha da abertura e a dos finais;
- gravar a narração (`docs/ROTEIRO_NARRACAO.md`);
- confirmar ou trocar o "como" de G-083 a G-090.

## Ícaro de `d4bf62e`, final pelo caminho real, voo com a câmera atrás, pena recuperável, cutscenes ilustradas e `.exe` de teste (decisões 1–7 de Gabriel, 2026-11-27), feito

Branch `rework/teste-amigos`, sem push. Prints, vídeos, logs e o plano (`PLANO.md`) fora do repo em
`C:\Users\DarkOS\Dev\tests\icarus-final-cutscenes-2026-11-27\`.

| Bloco | O quê | Situação |
|---|---|---|
| 0 | base em `3f7db5b` (`--quit` 0, 288 testes, fumaça 245); vídeo de referência do Ícaro de `d4bf62e` (worktree descartável, já removido): 4,00 flechas/s; modo `movimento` na captura (`1a2f2f2`) | feito |
| 1 | Ícaro (G-077): as animações antigas não encaixam no modelo novo (hipóteses a e b refutadas); plano B, o Ícaro de `d4bf62e` inteiro; vídeo lado a lado igual; as partes pretas do modelo novo eram malhas espelhadas com as normais invertidas (`36df021`) | feito |
| 2 | final pelo caminho real (G-078): no código ele já chegava ao voo; a frase antiga vinha do `.exe` de 17/11 no Desktop; fumaça nova sem F1 (`f1c2c31`) | feito |
| 3 | Voo de Ouro com a câmera atrás (G-079): `VooDeOuro` (5 testes), anéis com vão, asas com `Subindo` mais rápido (`a3afa7e`) | feito |
| 4 | pena recuperável (G-080) no lugar do estouro branco e da pena que caía; `PenaPerdida` (3 testes); halo na pena (`859f0a1`) | feito |
| 5 | cutscenes com as 17 ilustrações (G-081) (`ff38f6a`) | feito |
| 6 | verificação, revisão em dois eixos, docs | feito |
| 7 | `.exe` de teste (G-082): versão "teste 2026-11-27", `--export-debug` (o F1 só existe em debug), `C:\Users\DarkOS\Dev\builds\icarus\2026-11-27\Icarus.exe` (144 MB) e `Icarus-teste-2026-11-27.zip` (73 MB, com `LEIAME.txt`); `Icarus.exe --headless --quit-after 600` sai 0 (`fcfde68`) | feito |

Verificação final: `--quit` 0; 298 testes, 0 falhas; fumaça 257 etapas. Robô do chefe atento, com
as 3 relíquias, 6 sementes: Fácil 6/6, Normal 5/6 (a derrota é no coração, antes do que mudou),
Difícil 6/6; voo de ouro de 19,7 s (3 s das relíquias + ~16,7 s de voo) nos 3 modos, 0 golpes, 0
empurrões, nunca morre. Sem relíquias, semente 1: Fácil e Normal chegam à supernova e caem (mito);
Difícil perde na ascensão. Subida no Normal, uma semente por processo: ingênuo 406/401/421 m e
atirador 816/898/898 m (base 372/353/401 e 851/898/898). A diferença é toda da pena recuperável:
com ela desligada, a semente 1 dá 372 m e 851 m, iguais à base.

Achados:
- a falha intermitente da fumaça em "segurar o Espaço pula a abertura" é a espera de 3 s pelo `Jogo`:
  segurar 0,5 s + escurecer 0,4 s + carregar o `Jogo` ~2,4 s (medido, com ou sem as ilustrações) +
  clarear 0,4 s. Passou nas 2 últimas rodadas; o limite não foi alargado. Em `Telas.trocar_para`, um
  pedido feito enquanto outra troca ainda clareia é ignorado (e a abertura já marcou que pulou);
- numa rodada da fumaça falhou uma vez "a flecha de frente bate no escudo e quica", sem relação com o
  que mudou; não reproduziu em 4 rodadas;
- a revisão em dois eixos deixou em aberto (julgamento): a pergunta "o quadro tem ilustração?" em 5
  lugares (cada uma faz um `load`); a onda como `Dictionary` e os eventos como strings em `VooDeOuro`;
  números de efeito soltos em `batalha_do_sol.gd` e `quadros_narrados.gd`; `ArcoDoIcaro` fora de uso;
  `captura_de_telas.gd` com ~990 linhas. Na spec: o teste do caminho real usa invencível e acerta as
  partes direto (não usa F1 nem relíquias de teste); "a pena não cobre o chefe" não tem teste (a pena
  fica a ~1,5 m de Ícaro);
- o `.exe` exporta todos os recursos (`all_resources`), inclusive o `icaro_animado.glb` fora de uso.

**Próximo passo (Gabriel):** jogar o `.exe` novo: o Ícaro de volta, o voo com a câmera atrás (se os
anéis com vão leem e se 15–20 s é bom), a pena recuperável (se dá vontade de voltar para pegar) e as
cutscenes; confirmar ou trocar G-079 a G-081 (o "como"); dizer se os termos de uso do Gemini cobrem o
uso no jogo (**needs-verification**).

## Ícaro animado, escudo legível e Voo de Ouro (decisões 1–4 de Gabriel, 2026-11-26), feito

Branch `rework/teste-amigos`, sem push. Prints, vídeos, logs, plano (`PLANO.md`) e a spec da revisão
fora do repo em `C:\Users\DarkOS\Dev\tests\icarus-icaro-escudo-voo-2026-11-26\`.

| Bloco | O quê | Situação |
|---|---|---|
| 0 | base em `d4bf62e`: `--quit` 0, 281 testes, fumaça 229; FPS 1080p sem vsync: subida 366/371, arena 332/325; modos `icaro` e `fps` na captura (`6c3403e`) | feito |
| 1 | Ícaro animado (G-070, G-073, G-074): `icaro_animado.glb` como veio, cópia parada e `Text` fora pela importação; Idle + OneShot de pulo (pernas) e de arco (braços); flecha na soltura (0,55 s), uma por puxada; FPS subida 377 (sem queda), arena mediana 298 em 5 rodadas (−9%, uma rodada a 229) (`5a116c9`) | feito |
| 2 | escudo legível (G-071, G-075): aspis de 0,55 m do lado que bloqueia, virado para a câmera, aro que pulsa; quique com faíscas e o som do bronze, sem dano; escudete sobre a cabeça; dica uma vez por save; auditoria de interface aplicada (`155aba8`) | feito |
| 3 | Voo de Ouro (G-072, G-076): vida zero → supernova; sem as 3 relíquias, mito; com elas, relíquias → asas de ouro → voo (WASD/setas, ondas empurram, não se morre) → tocar o coração → asas de ouro; frase das relíquias e fase "exausto" saem (`323f4be`) | feito |
| 4 | verificação, revisão em dois eixos, docs | feito |

Verificação final: `--quit` 0; 288 testes, 0 falhas; fumaça 245 etapas. Sonda do chefe, robô atento,
com 3 relíquias, 6 sementes: Fácil 6/6, Normal 5/6, Difícil 3/6 (17/11: 6/6, 6/6, 4/6; as derrotas
são no coração e na ascensão, antes do que mudou; o robô já variava de 3 a 6 de 6 no Normal);
voo de ouro de 17,1 a 17,2 s nos 3 modos, 0 golpes, nunca morre; sem relíquias, 3/3 chegam à
supernova e caem (mito). Subida no Normal, uma semente por processo: ingênuo 372/353/401 m e
atirador 851/898/898 m, iguais à base.

Achados: a fumaça falhou 1 vez em 5 rodadas em "segurar o Espaço pula a abertura" (intermitente,
antes de qualquer etapa nova; não reproduziu); a captura em 1080p com `--write-movie` parou uma vez no
giro das relíquias sem erro (não reproduziu em 1080p sem filme nem em 720p com filme). Os robôs das
sondas criam a flecha sozinhos a cada 0,25 s: não medem o ritmo novo do arco (1,25 flecha/s).

**Próximo passo (Gabriel):** jogar o guarda com escudo (se agora se lê), o arco (o ritmo de 0,8 s
por flecha, G-073) e o Voo de Ouro (a sensação do voo e das ondas); confirmar ou trocar G-073 a
G-076; dizer quem fez o Ícaro animado e de onde vieram os clipes (créditos, **needs-verification**).

## Visual integrado (2026-11-17, o que Gabriel viu jogando), em andamento

Pedido de 2026-11-17: 12 itens (linhas de "carregamento" fora, chefe e efeitos integrados ao céu,
chuva de raios como em `34a3e5c`, câmera da arena, corrente de vento como a ventania, relâmpago da
subida, raio giratório esquivável, finais e abertura em 2D fluidos). Branch `rework/teste-amigos`,
sem push. Prints, vídeos e logs fora do repo em
`C:\Users\DarkOS\Dev\tests\icarus-visual-integrado-2026-11-17\`.

| Bloco | O quê | Situação |
|---|---|---|
| 0 | linha de base em `01d1f13`: 275 testes, fumaça 227 etapas; sonda ingênuo (uma semente por processo) 372/353/401 m; robô do chefe atento Fácil 6 de 6, Normal 3 de 6 (ontem 4 de 6: o robô varia), Difícil 0 de 6 (todas na ascensão), ingênuo 0 de 3; 77 prints "antes" (modo `visual` da captura) e o vídeo da abertura | feito |

| 1 | "PNG cortado": das três causas, as três eram reais e a visível era o brilho dentro do quad cortado na borda (o corpo de luz mostrava duas bordas verticais retas, achadas pelo laço `borda_reta.py` em x 122–128 e 1159–1167); a máscara das partes era quadrada; sem névoa nem tinta da cena; o shader nunca passava de 1,0 (limiar do glow), então o bloom nunca tocava o chefe. Agora cada parte tem matéria (mistura alfa, névoa, tinta do eclipse) e luz (aditiva em HDR, some em círculo antes da borda); malha 1,8 × a forma; partículas de estouro são pontos macios (não quadrados); o raio de luz some nas beiras e nas pontas; "menos clarões" reduz a luz | feito |

| 2 | item 1: sem linhas brancas; o aviso é a fonte acesa e pulsando e o som subindo de tom (G-063). Item 3: chuva de volta ao `RaioDeLuz` de `34a3e5c`, de cima a baixo da tela, sem marca vermelha nem fio (G-065). Item 8: corrente de vento com os riscos da ventania. Item 9: relâmpago com galhos e clarão de luz; aviso com nuvem escura e faíscas | feito |
| 3 | item 5: câmera da arena enquadra pelo piso (chão nas fases 1 a 3; última plataforma pisada na ascensão e no alto), 2,5 m de folga embaixo, a 15,5 m (G-066); teste da regra | feito |
| 4 | item 10: feixes em janelas (aviso na fonte 1,6 s, acesos 1,6 s, apagados 1,2 s), cada janela deixa um lugar seguro a um pulo (G-067); teste do caminho seguro e do aviso mínimo (as duas regras caem com mutação) | feito |
| 5 | item 11: os dois finais em 2D (QuadrosNarrados, FiguraDeVaso), créditos subindo sobre o último quadro com score e recorde (G-068); a tela de créditos separada saiu | feito |
| 6 | item 12: abertura fluida (camadas Node2D, curvas suaves, MSAA 2D: no vídeo, 75 → 8 quadros parados em 179), uma cena por frase, texto sobre faixa escura (G-069) | feito |
| 7 | verificação: `--quit` 0; 281 testes; fumaça 229 etapas; sonda no Normal (uma semente por processo): ingênuo 372/353/401 m (= base), atirador 898/898/898 m (a semente 1 varia de 851 a 898 m também na base `01d1f13`: 851/885/851 em 3 rodadas); robô atento (6 sementes): Fácil 6/6, Normal 6/6, Difícil 4/6 (base 6/6, 3/6, 0/6); ingênuo 0/3 nos três modos; auditoria de interface das cutscenes e revisão em dois eixos aplicadas | feito |

Tabela da abertura e dos finais (quadro → frase → imagem → fonte; toda imagem é silhueta desenhada no
projeto, `FiguraDeVaso` + `SilhuetasDaAbertura`, sem asset de terceiros):

| Quadro | Frase | Imagem |
|---|---|---|
| abertura 1 | Antes do céu, havia o Labirinto. | Creta à noite, os muros do Labirinto na ilha, lua |
| abertura 2 | Dédalo o construiu para o rei Minos… trancado nele com seu filho. | o salão de Minos (colunas cretenses): Minos no trono, Dédalo e Ícaro menino diante dele |
| abertura 3 | Nenhuma porta se abre para quem conhece todas. | dentro do Labirinto, muros e portas escuras; Dédalo e Ícaro |
| abertura 4 | Então Dédalo olhou para cima. | Dédalo no alto da torre, olhando os pássaros |
| abertura 5 | Penas, fio e cera. | a oficina: Dédalo prendendo penas numa asa, a vela, as penas, asas penduradas; Ícaro olhando |
| abertura 6 | Nem perto demais do mar… Nem perto demais do Sol… | Dédalo e Ícaro com as asas abertas sobre o mar, o Sol no alto |
| abertura 7 | E lá no alto, alguém ouviu. | a máscara do Senhor do Sol abre o olho (2D) |
| abertura 8 | Voe, Ícaro. | Ícaro salta da beira da torre, Dédalo atrás; título ICARUS |
| mito 1–4 | Ícaro subiu… / Perto do Sol, a cera amoleceu… / E o céu o devolveu ao mar. / Quem voa perto demais do sol… | Ícaro voando perto do Sol; penas soltas; Ícaro caindo; o mar e Dédalo voando sozinho, créditos |
| asas 1–3 | As relíquias de Dédalo seguraram a luz… / O Sol se apagou devagar… / Desta vez, a cera aguentou. Ícaro voa livre. | Ícaro de asas de ouro diante do Sol; saltando; voando sobre o mar, créditos |

**Próximo passo (Gabriel):** jogar o chefe (as janelas dos feixes, a câmera, o aviso na fonte), a
tempestade, a abertura e os dois finais; confirmar ou trocar G-063 a G-069. Decidir: as pontas curtas
de luz no aviso dos feixes e as sombras desenhadas no chão do raio da morte contam como "linha no
caminho"? Folhas: `folhas/FOLHA_1_itens_1_a_7.png` e `FOLHA_2_itens_8_a_12.png`. Sem push.

## Sun Lord, efeitos, acessibilidade e cutscene (2026-11-16, decisões A–L de Gabriel), em andamento

Pedido de 2026-11-16 (segunda sessão): modelos voltam ao de `9ce027d`, bloco 8 do polimento,
efeitos (linha de mira, chuva de raios, bolas de fogo), Sun Lord redesenhado (Moon Lord + Radiance),
acessibilidade (tutorial visual, Como jogar, opções, pulo automático), dificuldade em 3 modos e
cutscene de abertura. Branch `rework/teste-amigos`, sem push. Prints, plano e downloads fora do repo
em `C:\Users\DarkOS\Dev\tests\icarus-sun-lord-acessibilidade-2026-11-16\`.

| Bloco | O quê | Situação |
|---|---|---|
| 0 | linha de base em `34a3e5c`: 249 testes, fumaça 207 etapas; sonda ingênuo 372/353/401 m, atirador 851/898/898 m (sementes 1 2 3); chefe ingênuo 0 de 3, atento 1 de 8 (5 quedas aos 16–17 s); prints "antes" | feito |
| 1 | os 16 `.glb` de G-056 voltaram ao de `9ce027d` (iguais byte a byte; a torre serve ao guarda e à abertura); `inimigo_voador.gd` sem o clipe `voar`; créditos sem Platformer, Nature, Retro Fantasy e Quaternius (`teste_creditos`); `rodar_testes.gd -- <prefixo>` roda só alguns arquivos | feito |
| 2 | bloco 8 do polimento: "menos clarões" vale para raio de luz, raio de Zeus e bloom da supernova e do olhar (`teste_menos_claroes`); o aviso de conquista espera a faixa da fase sair; 38 cores soltas passaram para a `Paleta`; `PontaDaLinha` (a ponta segue Ícaro suave, sem salto; travada, desliza até onde a flecha vai) no lugar do teste tautológico de `LinhaDeAviso.ponta`; voadores mostram a trava (a mira nascia sem ela). Robô atento caindo aos 16 s: defeito da arena (o golpe desliga as plataformas e o chão da arena é de plataformas), conserto no bloco 4 | feito |
| 3 | linha de mira fina e contínua, dourada → branca na trava, sem setas (captura `alvo`: ponta sobre o corpo de Ícaro em todo movimento); chuva com `RaioDoCeu` (brilho no alto + fio branco, raio que nasce acima da tela e acompanha a câmera; `teste_raio_do_ceu`); bolas de fogo e orbes em `Cometa` (shader); G-058 PROPOSTA. Subida: a diferença vista na sonda neste bloco era da forma de rodar (sementes em sequência num processo só deixam estado de uma batalha para a outra), não dos modelos nem do código; corrigido no bloco 6 (`diagnostico/SUBIDA_POS_DECISAO_A.md` na pasta de saída) | feito |
| 4 | Senhor do Sol novo (decisão E, detalhes G-059): máscara de Hélios, mãos com olho na palma, coração com casca de 6 placas, corpo de luz, tudo em `senhor_do_sol.gdshader` (só formas); fases mãos → máscara (raio da morte que varre; a coluna protege, sombras desenhadas) → coração (Olhos do Sol, orbes) → ascensão (chão some, feixes girando) → alto → supernova e os dois finais; eclipse; telegrafia branca; chão firme (o golpe não derruba Ícaro pela arena); 18 testes de regra, fumaça 211 etapas; robô: ingênuo 0 de 3 (morre na máscara), atento 1 de 6 (morre no coração 3×, ascensão 2×); o "olhar do Sol" saiu; sol.gd, fogo e lança de luz e 4 texturas do Particle Pack saíram | feito |
| 5 | tutorial com ícones das teclas e do mouse pulsando (Kenney Input Prompts, CC0, 5 PNG; Espaço/Shift/Esc em cerâmica com a palavra); "Como jogar" (tela inicial e pausa); opções iguais na tela inicial e na pausa (dificuldade, pulo automático, volumes, menos clarões e tremor) em `user://opcoes.cfg`; pulo automático (desligado de começo); auditoria de interface feita e corrigida; G-060 PROPOSTA; 270 testes, fumaça 221 etapas | feito |
| 6 | `ModoDeDificuldade` (G-061), um ponto só lido pela subida e pelo chefe; escolha na tela inicial e nas opções. Normal: nenhuma constante da subida mudou desde `34a3e5c`; sonda ingênuo (uma semente por processo) 372/353/401 m, igual à base. Fácil: ingênuo 468/591/526 m, atirador 898 m (céu); Difícil: ingênuo 376/352/328 m, atirador 811 m. Chefe, robô atento: Fácil 6 de 6, Normal 5 de 6, Difícil 0 de 6; ingênuo 0 de 3 em todos. O robô do chefe mudava de alvo no ar e caía no vão (corrigido) | feito |
| 7 | abertura nova (decisão L, G-062): cena 2D, 8 quadros narrados, 69 s, num AnimationPlayer; 6 recortes de vasos do Met Open Access (domínio público) passados a figura negra por shader, silhuetas de cenário, câmera lenta, parallax, poeira, penas, brasas; a máscara do Senhor do Sol abre o olho; segurar Espaço/Enter/Esc/clique 0,9 s pula; o Espaço que vinha apertado não faz Ícaro pular ao entrar no jogo; `torre.glb` não entra na abertura | feito |
| 8 | verificação: `--quit` 0, 275 testes, fumaça 227 etapas (4 fases do chefe e os dois finais, os 3 modos, pulo automático, Como jogar, abertura com segurar para pular); subida no Normal, uma semente por processo: ingênuo 372/353/401 m e atirador 851/898/898 m, iguais à base (atirador 3: 493 s e 4 golpes contra 492 s e 3, base rodada em sequência); chefe, robô atento: Fácil 6 de 6, Normal 4 de 6, Difícil 0 de 6; ingênuo 0 de 3 em todos. Revisão em dois eixos desde `34a3e5c`: números do chefe, da arena, dos modos e da abertura passaram para `ajustes.gd`, cores da abertura para a `Paleta`, ícones com nome em português; lanças caem ao mesmo tempo que o raio da morte (sem cair no abrigo), fio branco nos Olhos do Sol e nos orbes, máscara parada na abertura, pai e filho no alto da torre. Auditoria de interface: o coração fica à vista na ascensão; 3 feixes | feito |

**Próximo passo (Gabriel):** jogar o Senhor do Sol nos três modos e a abertura; confirmar ou trocar as propostas G-058 a G-062; ver a folha `FOLHA_DE_CONTATO.png` na pasta de saída. Sem push nem `.exe` até ele mandar. Referência da subida no Normal: ingênuo 372/353/406 m, atirador 851/898/898 m (sementes 1 2 3).

## Polimento depois do teste do Gabriel (2026-11-16), concluído até o bloco 7 (o 8 entrou na sessão acima)

Pedido de 2026-11-16 (Sun Lord, arte de packs, sons, tela final, conquistas, linha de ataque), em
blocos com commit, branch `rework/teste-amigos` (sem push). Prints, plano e downloads fora do repo em
`C:\Users\DarkOS\Dev\tests\icarus-polimento-2026-11-16\`.

| Bloco | O quê | Situação |
|---|---|---|
| 0 | linha de base: 236 testes, fumaça 198 etapas, sonda ingênuo 353–401 m; 48 prints "antes" | feito |
| 1 | busca dos packs de arte: Kenney (Platformer, Nature, Retro Fantasy, Castle, Particle) e Quaternius (Animated Monsters, Animal Pack Vol.2, Stylized Nature), CC0, lista em `PACKS.md` da pasta de saída | feito |
| 2 | linha de ataque: causa raiz = o guarda desenhava o ponto antecipado da flecha (até 3,5 m fora de Ícaro em movimento); agora segue o peito e, travada, mostra o caminho da flecha (`LinhaDeAviso.ponta`); visual novo na paleta (afina no inimigo, setas, contorno de nanquim, mira que fecha); captura `alvo` mede com Ícaro se mexendo | feito |
| 3 | 16 dos 27 modelos feitos por script trocados por Kenney (Platformer, Nature, Retro Fantasy) e Quaternius (Eagle, Dragon, Bat), na paleta pelo nome do material; voadores tocam o clipe `voar`; ficam do projeto nuvem, espinhos, templo, ânfora, autômato, elmo, banca, boneco e relíquias (nenhum pack livre serviu) | feito |
| 4 | Sun Lord (G-052): núcleo, olho e duas mãos, cada parte no seu ritmo, fúria; raios de luz com volume (`RaioDeLuz`); robô `sonda_do_chefe.gd`: ingênuo 0 de 5 (morre em ~14 s), atento 4 de 10 (vence em 74–79 s) | feito |
| 5 | tela final (G-054): o "quadrado cinza" era o `FundoDosCreditos` vazio durante a frase; saiu, os créditos rolam com contorno desde o 1º segundo e citam os packs (teste `teste_creditos.gd`); clipes de voo com os braços fora da horizontal, malha igual | feito |
| 6 | aviso de conquista no topo direito (G-053): medalhão, nome e penas douradas, desce e sobe sozinho, fila uma de cada vez (`FilaDeConquistas`, 5 testes), no autoload Telas; fumaça confere | feito |
| 7 | 27 candidatos novos (3 por ação) em `chefe_orbe`, `chefe_chuva_aviso`, `chefe_chuva`, `chefe_feixe_aviso`, `chefe_feixe`, `raio`, `raio_aviso`, `trovao` e `ventania`, Freesound CC0/CC-BY 4.0, critério medido (taxa ≥ 44,1 kHz, sem clique, chiado, sopro nem clipe; vento gravado); nomes `0a_`/`0b_`/`0c_` tocam primeiro; as escolhas rejeitadas de `raio` e `trovao` saíram do `escolha_dos_sons.cfg` (item 7) | feito |
| 8 | auditoria "parece beta", verificação, revisão, docs | a fazer |

**Próximo passo (agente):** bloco 8 (auditoria "parece beta", verificação final, revisão, docs).

## Reta final (G-030 a G-035), em andamento

Sessão de 2026-11-13 na branch local `rework/teste-amigos` (sem push), em blocos com commit:

| Bloco | O quê | Situação |
|---|---|---|
| 0 | linha de base (188 testes, fumaça, sonda) e plano de verificação, fora do repositório em `C:\Users\DarkOS\Dev\tests\icarus-reta-final-2026-11-13\` | feito |
| 1 | decisões de 2026-11-13 em `DECISIONS.md` e `REWORK.md`; G-021 histórico; caminhos `C:\Users\DarkOS`; `CREDITOS.md` com os sons CC-BY conferidos na fonte | feito |
| 2 | linha vermelha do aviso consertada (G-032) | feito, `1022008` |
| 3 | Luz e Sombra fora da subida (G-030) | feito, `b2c643b` |
| 4 | visual Grécia estilizada (G-031) | feito, `9ce027d` |
| 5 | chefe Sol, finais, Oficina, Conquistas, abertura, fim de partida, tutorial, clipes, áudio (G-033) | feito: regras `3326978`, cena e telas `a1ede20`; propostas G-046 a G-051 |
| 6 | verificação e revisão | feito (2026-11-14): `--quit` 0, 236 testes, fumaça 198 etapas, sonda antes/depois, auditoria de interface, revisão desde `aa6e8dd` |

**Próximo passo (Gabriel):** jogar a batalha do chefe e os dois finais (F1 → "Chefe sem relíquias"
/ "Chefe com as 3 relíquias"); escolher na galeria (F1) os sons das 12 ações novas (G-051); confirmar
ou trocar as propostas G-036 a G-051; decidir os clipes de voo (pendência de arte em `DECISIONS.md`);
dificuldade com o retorno dos amigos (G-034); push e `.exe` novo só quando ele mandar.

**Achado do bloco 6:** os saves de `%APPDATA%\Godot\app_userdata\Icarus\` (`oficina.cfg`,
`conquistas.cfg`, `recorde.cfg`, `tutorial.cfg`) foram alterados em 2026-11-14 às 15:18 e 15:36 por
uma rodada que não usava arquivos próprios; a origem exata não foi isolada (os testes, a fumaça, a
captura e a sonda foram conferidos depois e não mexem neles). Nada foi apagado: Gabriel decide se zera
a Oficina e as Conquistas. As duas sondas não isolavam Oficina e Conquistas: corrigido com
`Partida.usar_arquivos_de_teste`.

Bloco 5, como ficou (2026-11-14): depois do Céu vem a **batalha do chefe Sol** (`scenes/chefe/batalha_do_sol.tscn`):
arena com duas colunas que fazem sombra, subida com o fogo, o alto, supernova; sem as 3 relíquias,
o **final verdadeiro** (cutscene da queda e créditos); com as 3, o **final secreto**
(`scenes/cutscene/voo_livre.tscn`, asas de ouro, créditos ao lado). O F1 tem "Chefe sem relíquias",
"Chefe com as 3 relíquias" e "Sol a um golpe da supernova". Ao morrer, a **tela de fim de
partida** (penas douradas, conquistas novas, jogar de novo, Oficina). Na tela inicial, **Oficina**
e **Conquistas** (`user://oficina.cfg`, `user://conquistas.cfg`). A **abertura**
(`scenes/cutscene/abertura.tscn`, figuras negras) aparece no primeiro "Jogar". Créditos dentro do
jogo com Kenney e os sons CC-BY. Tutorial do começo (A/D, Espaço, clique, Esc) e clipes
Subindo/Caindo já existiam desde G-027 e estão cobertos pela fumaça e pelos testes. As 12 ações de
som novas estão na galeria com o 1º candidato reaproveitado (G-051).

O que vem abaixo descreve o jogo até G-029 e vai sendo atualizado bloco a bloco; onde disser "Luz e
Sombra" na subida ou "low poly cartoon (G-021)", vale o que está em `REWORK.md` e em G-030/G-031.

## Escopo e engine

- **desde 2026-10-31, Gabriel desenvolve sozinho e o design é o de [`REWORK.md`](REWORK.md)**
  (G-025): roguelite de subida em 5 fases (Terra/Creta, Cidade, Subida, Nuvens, Céu) montadas com
  pedaços sorteados, chefe Sol, dois finais, bênçãos, relíquias, Oficina, Conquistas e tutorial em
  Creta. O que o rework substituiu das decisões do grupo está em G-025 de
  [`DECISIONS.md`](DECISIONS.md); o histórico do grupo fica em [`GROUP-DECISIONS.md`](GROUP-DECISIONS.md)
- etapa atual: **build de teste para os amigos (G-029)**, na branch local `rework/teste-amigos` (a
  partir de `rework/subida-completa`; sem push): loja sem travar, flechas param no sólido, inimigos
  mais difíceis, dracmas em lugares arriscados, `.exe` de Windows. Próxima: os amigos jogarem e
  Gabriel confirmar a regra da sombra contra inimigos e a trava da mira (`REWORK.md`, Teste com amigos)
- etapa anterior: **etapa 2, a subida completa (G-028)**, na branch local `rework/subida-completa`
  (a partir de `rework/creta-ajustes`; sem push). G-027 em `rework/creta-ajustes`, etapa 1 em
  `rework/fatia-creta`, etapa 0 em `rework/fundacao`. Próxima: Gabriel jogar, ajustar a
  dificuldade e escolher os sons novos na galeria; depois a etapa 3 (chefe Sol e finais)
- **DECIDIDO (Gabriel), G-028:** uns 10 min até o céu (6 pedaços por fase, 900 m), céu lá pela 3ª a
  5ª partida, batida de asas no quadro do aperto, tabela de fases e inimigos nova, elite,
  relíquias na Cidade, Subida e Nuvens, eventos (altar por fase, loja de Hermes, baú, ventania,
  tempestade), mola portátil, boneco de cera, umas 10 bênçãos
- **DECIDIDO (Gabriel), G-027:** pulo manual (Espaço; segurar = mais alto; no ar, toque bate as
  asas e segurar plana), subida de cerca de 8 minutos, inimigos que endurecem com a altura,
  sons escolhidos numa galeria dentro do jogo, ESC pausa
- **DECIDIDO (Gabriel), G-026:** mecânica central Luz e Sombra com penas; fio de Ariadne;
  engenhocas; relíquia guardada entre partidas; lugares sorteados para os poderes temporários
  (registrado, **ainda não implementado**: os pedaços têm 0 ou 1 lugar de poder)
- continuam valendo: Godot 4.7.2 + GDScript (G-002), Ícaro, plataformas e inimigos em 3D com fundos
  2D (G-004), modelos `.glb` com 1 unidade = 1 metro (G-015), câmera em perspectiva (G-014), low
  poly cartoon (G-021), janela 1920×1080
- guia para quem vai mexer no projeto (Windows, Git, Godot 4.7.2): [`COMO-COMECAR.md`](COMO-COMECAR.md)

## Projeto — TÉCNICO

- **protótipo jogável** com arte provisória: tela inicial → partida → cutscene final → créditos →
  tela inicial; mapa das cenas, números de ajuste e como trocar cada peça em
  [`ARQUITETURA.md`](ARQUITETURA.md)
- `project.godot`: cena principal `res://scenes/telas/tela_inicial.tscn`; janela 1920×1080 (G-022),
  escala `canvas_items`, proporção mantida; autoloads `Partida`, `Sons`, `Telas` e `Efeitos`; tema
  da interface `assets/interface/tema.tres`; ações
  `mover_esquerda` (A), `mover_direita` (D) e `atirar` (botão esquerdo **e** direito do mouse);
  nomes das camadas de física
- mundo 3D travado no plano do jogo (z = 0), câmera em perspectiva que só sobe (G-014)
- uma cena por elemento; cada elemento 3D tem um nó `Visual` com a forma provisória, menos Ícaro,
  que já usa o modelo de Guilherme Falcucci (abaixo)
- todos os números de ajuste da jogabilidade em `scripts/ajustes.gd` — valores iniciais, para
  testar e mudar; as animações provisórias têm os números no próprio script
- regras sem cena em `scripts/logica/`, com testes em `scripts/testes/`
- formas provisórias low poly feitas por script no Blender, em `assets/models/_provisorio/` (Git
  LFS): as quatro plataformas chanfradas (topo em y = 0), o inimigo genérico com olhos e a flecha.
  O Ícaro provisório ficou na pasta, sem uso
- Ícaro: modelo de Guilherme Falcucci, `assets/models/icaro.glb` (Git LFS, 16 nós), no jogo, na
  cutscene final e na tela inicial, pela mesma cena (`scenes/icaro/modelo_do_icaro.tscn`), que
  guarda a escala, para ele ter a altura da colisão com os pés na origem. **Desde 2026-11-26
  (G-070) o jogo e a tela inicial usam o Ícaro animado** (`icaro_animado.glb`): Idle em loop com o
  pulo e o arco por cima (AnimationTree); os finais são 2D. O texto acima sobre `icaro.glb` é
  histórico. Como trocar e de quais nomes o código depende:
  [`ARQUITETURA.md`](ARQUITETURA.md#o-modelo-de-ícaro)
- subida: 25 pedaços desenhados à mão (5 por fase, `scripts/logica/pedacos.gd`), sorteados a cada
  partida por `Fases.montar`; desde G-027, 5 pedaços de 30 m por fase, 750 m até o céu (antes 9
  pedaços e 1350 m). A regra de alcance (`scripts/logica/alcance.gd`) conta o pulo máximo, sem asas
  nem dash, e confere os pedaços sem abrir o jogo. A conta dos 7,5 minutos e a tabela antes/depois:
  [`REWORK.md`](REWORK.md#ritmo-com-o-pulo-manual-g-027)
- **apresentação provisória** (branch `feat/vibe-indie`): toon shading e contorno, paleta por
  cenário, luz e bloom na subida, game feel (squash, poeira, boing, tremor, hit stop, partículas),
  recorde salvo, marcas de altura, faixa de cenário, fonte Lilita One (OFL), frases do mito e
  cutscene com câmera lenta. Cada camada tem liga/desliga em `scripts/ajustes.gd`; a tabela está
  em [`ARQUITETURA.md`](ARQUITETURA.md#efeitos-e-como-desligar) e as referências em
  [`GAME-FEEL.md`](GAME-FEEL.md)
- recorde em `user://recorde.cfg` (onde fica em cada sistema:
  [`ARQUITETURA.md`](ARQUITETURA.md#onde-fica-o-recorde))
- **etapa 1 (Creta)** (números iniciais em `scripts/ajustes.gd`, para ajustar jogando): 5 penas; Luz e Sombra (Sol no alto, sombra em tempo real que bate
  com o teste de sombra, olhar do Sol a cada 15 s); dash, bater asas e planar; fio de Ariadne;
  engenhocas (gancho e escudo de bronze) em 2 baús; altar com 5 bênçãos; guardas de Minos;
  tutorial em painéis de cerâmica; céu de amanhecer e paisagem com parallax; menu de teste no F1
  (só debug). Nas outras 4 fases, as mecânicas novas valem, mas o conteúdo é o da etapa 0
- sons (G-027): os 30 da Kenney saíram; cada ação tem candidatos de som natural em
  `assets/audio/sons/<ação>/` e toca o escolhido na galeria de sons (F1), guardado em
  `assets/audio/escolha_dos_sons.cfg`; até haver escolha, o primeiro (lista, fontes e licenças em
  `CREDITOS.md`; som próprio: `ARQUITETURA.md`)
- pausa (G-027): ESC pausa; volumes da música e dos efeitos guardados em `user://opcoes.cfg`
- menu de teste (F1, só debug): bênçãos, engenhocas, penas, olhar do Sol, teste de sombra e, desde
  G-027, ir para qualquer fase, pular para o fim da fase, invencível, altura e FPS, galeria de sons
- modelos de Creta em `assets/models/creta/`: guarda e baú (Kenney, CC0), coluna e altar
  provisórios gerados por script
- música tema (`assets/audio/musica_tema.ogg`, 4 min 9 s, de Gabriel, no FL Studio) tocando da tela
  inicial aos créditos, sem recomeçar na troca de cena. Normalizada na etapa 0 para −16,0 LUFS
  integrado e pico real de −1,6 dBTP (antes −31,3 LUFS e −15,4 dBTP), a partir do `.ogg`; o mp3
  original não está no projeto. Loop decidido por Gabriel em 2026-09-28:
  repete o arquivo inteiro, e o silêncio de 1,2 s do fim foi cortado no próprio `.ogg`, então o
  fade-out emenda direto no fade-in
- fundos: 5 nomes prontos para PNG em `assets/textures/`; nenhum PNG ainda. Creta usa a paisagem
  procedural (`assets/shaders/paisagem_de_creta.gdshader`); as outras fases, o degradê provisório
- `.gitignore` do Godot 4 (`.godot/`, `/android/`, saídas de exportação: `/build/`, `/export/`,
  `*.pck`, `*.exe`, `*.x86_64`, `*.apk`, `*.aab`, `*.dmg`, `/*.zip`), backups do Blender,
  `renders/`, `tmp/`, `*.log`, editores e `.env`
- Git LFS para `*.blend`, `*.glb`, `*.png`, `*.jpg`, `*.jpeg`, `*.wav`, `*.ogg`, `*.mp3`, `*.ttf`,
  `*.otf` e `*.fbx`, verificado com `git check-attr`

### Padrões provisórios

Implementados para o protótipo funcionar; desde G-025 são decisões de Gabriel e mudam nas próximas
etapas do rework:

- inimigo genérico: um tipo só, andando de um lado para o outro (os inimigos de cada fase entram
  nas etapas 1 e 2)
- atirar com o botão esquerdo e com o direito do mouse; segurar o botão atira de novo a cada
  intervalo; a flecha vai na direção do cursor
- plataformas atravessáveis por baixo; Ícaro não passa das bordas laterais
- um poder por vez: pegar outro item substitui o poder ativo
- cada inimigo causa um contato por encontro (ao começar a encostar), não um por quadro
- o score nunca fica abaixo de zero
- as 5 fases têm a mesma altura (5 pedaços de 30 m desde G-027)
- o som `asas` toca só no início da cutscene final; andando, tocam os passos (`passo`)
- os créditos listam a divisão de tarefas (G-013); "Voltar ao início" volta à tela inicial
- ESC pausa só dentro da partida (G-027); na tela inicial e nos créditos não faz nada, e o jogo
  fecha pela janela
- nomes dos arquivos de fundo (`fundo_1_terra_creta.png` …) e de som (`pulo.ogg` …)
- todos os números de `scripts/ajustes.gd`
- depois do dano, Ícaro atravessa as plataformas por um instante (`TEMPO_SEM_QUIQUE_DEPOIS_DO_DANO`),
  para o empurrão de G-018 ter efeito
- toda a apresentação e a meta da branch `feat/vibe-indie` (tabela em `ARQUITETURA.md`)

### Para Gabriel aprovar

- o texto curto sobre a tela preta ao cair (altura e recorde); G-020 fala só de tela preta e
  reinício. Desliga com `TEXTO_NA_TELA_PRETA = false`
- as frases do mito em `scripts/textos.gd` (desliga com `FRASES = false`)
- as animações `Subindo` e `Caindo` refeitas na etapa 0, e o ritmo novo, jogando
- a fonte Lilita One (OFL) e o estilo toon com contorno

## Validação — TÉCNICO (verificado)

Em 2026-11-02, build de teste (G-029, branch `rework/teste-amigos`, commit `8b24112`), um Godot de
cada vez, depois de o notebook travar e desligar com duas sondas em paralelo:

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 188 testes de regra, 0 falhas, código 0
- `fumaca_fluxo.gd`: "fumaça ok", 159 etapas, código 0
- `sonda_do_guarda.gd`, sementes 1 a 3, antes e depois: tabela em `REWORK.md`, Sonda do guarda
- `.exe` exportado (118 MB, `.zip` de 45 MB em `C:\Users\DarkOS\Dev\builds\icarus\`), aberto com um robô
  temporário e controles de verdade: build de release; versão no canto; música tocando (pico de
  -31,2 dB no barramento); F1 não abre; 3 compras seguidas na loja, sem travar; 0 erros de script ou
  do motor
- **Não provado:** o robô subiu só até 38 m numa rodada e 97 m noutra, porque empaca, e Creta vai até
  180 m. Terminar Creta no `.exe` e ouvir o som de verdade ficam para quem jogar. A sonda não
  substitui jogar

Em 2026-11-02, etapa 2 (G-028, branch `rework/subida-completa`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 175 testes de regra (39 novos: batida instantânea e previsão de pouso, tipos
  de inimigo e elite, fênix que renasce, montagem das fases da tabela, largura por fase, lugares
  de inimigo, espinhos longe do caminho, plataformas mais instáveis, móveis e espaçadas subindo,
  relíquias guardadas, caminho lateral e desafio sem golpe, sorteio de eventos, loja de Hermes,
  raridade das bênçãos, engenhocas novas, olhar mais frequente), 0 falhas, código 0
- `fumaca_fluxo.gd`: "fumaça ok", 144 etapas (92 antes), código 0; etapas novas: Sair e "Sair do
  jogo?", F1 inteiro na tela, batida no quadro e pulo guardado com o raio para baixo, coluna que
  desmorona, nuvem que some e volta, espinhos, corrente, rajada, harpia (cega na sombra, aviso,
  mergulho), elite, grifo, espírito de fogo, fênix que renasce, guarda em torre, relíquia
  guardada, desafio partido por um golpe, loja, ventania, tempestade, mola, boneco, bênçãos novas,
  F1 com relíquias, elite, eventos e loja
- sonda do pulo duplo (apagada): 25 de 25 apertos no ar sem batida no mesmo quadro antes do fix,
  0 de 25 depois
- sonda de dificuldade (`sonda_de_dificuldade.gd`): números em `REWORK.md`, Dificuldade
- 14 `.glb` novos gerados por script no Blender 5.2 e validados (`validate_glb.py`: GLB VÁLIDO),
  importados e medidos no Godot (topo das plataformas em y = 0, asas nomeadas)
- quadros gravados com janela (`--write-movie`, 10 fps, pasta temporária fora do repositório,
  apagada): menu inicial e "Sair do jogo?", as 5 fases com o fundo próprio e inimigos de elite,
  harpia e grifo de perto, a relíquia pega com o aviso e o losango no HUD, a tempestade, a loja e
  o F1. Achados corrigidos: botões curtos do F1 vazios; ventanias de fases de baixo disparando ao
  começar uma fase pelo F1
- revisão em dois eixos (padrões e spec, `pocock-code-review`) antes do último commit; achados
  corrigidos: Éolo aplicado duas vezes à ventania; voador que encostava dava golpe sem aviso (a
  harpia acertava na sombra); fração de instáveis e móveis não crescia subindo; regra do desafio
  só na cena; sorteio de poder mexia em Creta; comentários fora do lugar
- sons: 98 candidatos novos (94 CC0 1.0, 4 CC-BY 4.0) para 33 ações, maior pico −1,2 dBFS
- a fumaça imprime "SCRIPT ERROR" de corrotina sem falhar o código de saída (comportamento antigo,
  não mudou); conferi a saída de cada rodada com `grep "SCRIPT ERROR"` (0)

Desde 2026-10-22 a validação roda no Windows com WSL2, usando o Godot 4.7.2 instalado pelo winget
(`%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe`),
e não mais com o Godot do Flathub no Fedora. Em 2026-10-30, nessa instalação, `--quit`, os testes
de regra e o teste de fumaça deram o mesmo resultado descrito abaixo.

Em 2026-10-31, ajustes de Gabriel em Creta (G-027, branch `rework/creta-ajustes`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 136 testes de regra (38 novos: pulo manual e tolerâncias, 5 clipes, alcance
  do pulo manual, opções de volume, mira do guarda, vida dos inimigos, escudo por fase, visão com a
  espessura da flecha, galeria de sons), 0 falhas, código 0
- `fumaca_fluxo.gd`: "fumaça ok", 92 etapas (66 antes), código 0. Etapas que dependiam do salto
  automático mudaram: "Ícaro salta sozinho" virou "sem o Espaço fica parado", "segurado pula alto"
  e "soltar cedo pula mais baixo"; os pulos antes da lição do dash agora são apertados; depois do
  teste do D, Ícaro volta à plataforma (sem quicar, andar para fora é cair); os inimigos sorteados
  saem antes das etapas de movimento (parado, Ícaro é alvo dos guardas); a batida de asas é
  esperada depois da tolerância do pouso. Novas: tutorial do começo, pausa e volume, refazer o
  tutorial, voltar ao menu, guarda com escudo, F1 ampliado, galeria
- sondas temporárias (apagadas): guardas nos 5 pedaços de Creta antes e depois (tabela no
  `CHANGELOG.md`); o que a tela mostra em cada altura (score, não metros); conta do ritmo
- `icaro.glb`: 5 clipes conferidos no Blender (nenhum braço encosta na cabeça, juntas presas ao
  corpo como no `Caindo` aprovado), validado com `validate_glb.py`; transições sem pulo de pose
  (teste); renders em `C:\Users\DarkOS\Dev\tests\icaro-clipes\r2\`
- quadros gravados com janela (`--write-movie`, pasta temporária apagada): tutorial em ordem,
  Subindo, Planar e Parado de perto, guarda mirando com a linha vermelha e acertando Ícaro parado na
  luz em 2,1 s (penas 5 → 4), guarda com escudo e barrinha, pausa, F1 e galeria
- sons: 87 candidatos, maior pico −1,0 dBFS

Em 2026-10-31, etapa 1 do rework (branch `rework/fatia-creta`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 98 testes de regra (43 novos), 0 falhas, código 0
- `fumaca_fluxo.gd`: "fumaça ok", 66 etapas (31 antes), código 0, com etapas novas para penas, dash, asas, planar, fio,
  engenhocas, baú, guarda, altar, bênçãos, tutorial e menu de teste
- sonda com janela e `--write-movie` (pasta temporária fora do repositório, apagada): com o fundo
  de luz e sombra em preto e branco, 3969 pontos da tela comparados com o teste de sombra: 3938
  batem, 31 divergem só a até 0,15 m de uma borda de sombra (o serrilhado do shadow map), 0
  longe das bordas. Olhar forçado com Ícaro na sombra: penas 5 → 5; na luz: 5 → 4, com o sol de
  "exposto" sobre ele no aviso. A lição do dash aparece depois de alguns pulos e some depois do dash
- `.glb` de Creta validados com `validate_glb.py`; sons medidos (RMS ativo e pico ≤ −0,8 dBFS)

Em 2026-10-31, etapa 0 do rework (branch `rework/fundacao`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 55 testes de regra (20 novos), 0 falhas, código 0
- `fumaca_fluxo.gd`: 31 etapas, "fumaça ok", código 0, sem mudar nenhuma etapa
- `icaro.glb` refeito: validado (`validate_glb.py`), mesmos 16 nós, 21 materiais e 2 clipes; nas
  poses extremas de `Subindo` e `Caindo` todo membro cruza o corpo, com a junta a no máximo 0,011
  unidade dele (antes os braços nunca encostavam e ficavam a até 0,52); renders de perto de ombros e
  quadris, de frente e de lado, fora do repositório
- sondas temporárias no jogo: giro máximo de um membro num quadro no topo do salto, de 89° para 15°;
  altura do pulo medida 3,30 m; com o `icaro.glb` antigo um olho aparecia coberto pela cor do
  contorno, com o novo os dois aparecem; robô jogando a subida nova a 2,0 m/s (antes 2,8 m/s, mas
  morrendo antes de 225 m em 6 de 6 corridas)
- música medida com `ffmpeg` (`ebur128`): −16,0 LUFS, −1,6 dBTP
- quadros gravados com janela (`--write-movie`, numa pasta temporária já apagada): Ícaro de perto
  passando por `Subindo` e `Caindo`, com os ombros presos e os dois olhos; a subida de longe, com as
  plataformas espaçadas, itens e pula-pula

Em 2026-10-31, depois de juntar o modelo de Ícaro numa cena só (`modelo_do_icaro.tscn`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 35 testes de regra, 0 falhas, código 0
- `fumaca_fluxo.gd`: 31 etapas, "fumaça ok", código 0
- sonda temporária: nas três cenas o modelo fica com a mesma escala e o mesmo deslocamento de
  antes; no jogo, com impulsos para cima, 17 trocas de clipe e nenhum reinício no meio; tela
  inicial tocando `Subindo` em loop; cutscene tocando `Caindo`, com as duas asas cor de fogo

Em 2026-10-30, depois da troca do Ícaro pelo `icaro.glb` (branch `feat/icaro-animado`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 35 testes de regra (2 novos, da animação de Ícaro), 0 falhas, código 0
- `fumaca_fluxo.gd`: 31 etapas, "fumaça ok", código 0
- sonda temporária no jogo: modelo com 1,600 de altura pelos vértices (a cápsula tem 1,6), pés e
  centro na origem; em 480 quadros de pulos, o clipe tocando sempre bateu com a regra, 14 trocas e
  nenhum reinício no meio de um clipe; os dois clipes repetem; na cutscene, `Asa_Dir` e `Asa_Esq`
  ficam cor de fogo
- quadros gravados com janela (`--write-movie`): tela inicial, subida e queda com as duas poses,
  inclinação ao andar, amassa no pouso, piscada depois do dano, aura e rastro do poder, troca para
  Cidade e Céu, cutscene com fogo, frase final e créditos. Com `--write-movie` o teste de fumaça
  acusa falha na passagem da cutscene para os créditos: os limites de espera dele são em tempo real
  e a gravação deixa o tempo do jogo mais lento; nos quadros a cutscene chega aos créditos

Em 2026-09-28, com Godot 4.7.2 (Flathub):

- `--headless --path . --import`: código 0, sem ERROR/WARNING
- `--headless --path . --quit`: código 0. Com a música tocando, o Godot imprime ao fechar 1
  WARNING (4 instâncias vazadas) e 1 ERROR (2 recursos em uso): a reprodução ainda está presa no
  servidor de áudio, que só a solta uns quadros depois de a música parar. Aparece em qualquer saída
  com a música tocando: no `--quit`, no fim do teste de fumaça e também no ESC (conferido com e sem
  janela). Fica só no console, com código de saída 0; aceito por Gabriel em 2026-09-28
- `--script res://scripts/testes/rodar_testes.gd`: 33 testes de regra, 0 falhas, código 0
- `--script res://scripts/testes/fumaca_fluxo.gd`: 31 etapas, 0 falhas, código 0, em 5 execuções
  seguidas (mesmo aviso ao fechar que o `--quit`)
- música: sem janela, o mixer do Godot produziu som não nulo, a posição continuou na troca da tela
  inicial para o jogo e para os créditos, e passou do fim do arquivo para o início sem parar; os
  picos medidos batem com os do `ffmpeg` no mesmo trecho
- recorde salvo numa execução e lido igual numa segunda execução separada
- 7 `.glb` provisórios validados (`validate_glb.py`), importados sem erro e medidos no Godot
- com janela, todos os efeitos ligados, numa AMD Radeon RX 580 com monitor de 180 Hz e V-Sync: jogo
  entre 171 e 180 FPS, cutscene com mínimo de 177, tela inicial em 180

Só dá para conferir jogando: a sensação do salto e do movimento, a dificuldade, se os efeitos
ajudam ou cansam, a leitura do HUD e das faixas, e o desempenho em computadores mais fracos.

## Próximos passos

- **para Gabriel decidir (escolhas da etapa 2, todas fáceis de mudar):**
  - jogar e ajustar a dificuldade (o que mexer primeiro: `REWORK.md`, Dificuldade)
  - os sons das 33 ações novas, na galeria (F1 → Galeria de sons)
  - os modelos novos são provisórios gerados por script (harpia, grifo, espírito, fênix, torre,
    plataformas, banca, relíquias, mola, boneco); trocar por prontos de licença livre é trocar o
    nó `Visual`
  - nomes das relíquias (proposta): Compasso de Dédalo (Cidade), Esquadro de Dédalo (Subida), Pena
    de bronze (Nuvens); a da Subida é o desafio "subir sem levar golpe" (um golpe a parte nesta
    partida); as outras ficam no fim de um caminho lateral
  - dracmas vêm só de inimigo derrubado (elite × 3); preços da loja 8/12/18 (bênção por raridade),
    10 (engenhoca), 6 (2 penas); 2 lojas por partida
  - colunas de sombra também na Cidade (de Subida para cima, nenhuma: "menos sombra lá no alto")
  - a rajada virou obstáculo das Nuvens e a ventania é evento; Éolo faz as duas empurrarem 40%
  - a tempestade respeita a sombra (o raio vem do céu); com Q e E cheios, baú e loja não dão
    engenhoca
  - os pedaços das 4 fases altas foram gerados por um roteiro offline com a regra de alcance;
    desenhar à mão os favoritos é editar `pedacos.gd` e rodar `teste_pedacos.gd`

- Gabriel: jogar a fatia de Creta e ajustar os números de `scripts/ajustes.gd` (olhar do Sol,
  ângulo do Sol, dash, asas, planar, guardas, recargas)
- **para Gabriel decidir (escolhas desta etapa, todas fáceis de mudar):** o que o baú dá quando
  Ícaro já tem as duas engenhocas (hoje só abre; proposta: repor uma pena); encostar no guarda não
  dá golpe (só a flecha dele); o golpe de luz não empurra Ícaro; a luz ignora o poder escudo (só a
  sombra protege); se a última plataforma segura já saiu da tela, o fio leva à mais baixa ainda à
  vista; os guardas tomaram o lugar do inimigo genérico em Creta (tabela de inimigos do
  `REWORK.md`); o intervalo do olhar já tem valores para as 5 fases; raridades iniciais (Hermes e
  Ártemis comuns, Zeus e Poseidon raras, Atena épica); a lição do fio aparece depois que ele
  salva, e some sozinha
- **para Gabriel decidir (G-027, nada foi trocado):**
  - os sons, na galeria (F1 → Galeria de sons). Ficaram com 1 candidato só: `bencao`,
    `engenhoca_sem_alvo`, `escudo_bloqueou` e `guarda_mira`; 29 de 33 ações têm 2 ou 3
  - o modelo do guarda: o atual (Kenney, CC0) contra três soldados low poly do Poly Pizza, renders
    lado a lado em `C:\Users\DarkOS\Dev\tests\guarda-candidatos\guardas_frente.png` e
    `guardas_tres_quartos.png`: "Roman Centurion" de blaeksprut (CC-BY, 2876 triângulos,
    https://poly.pizza/m/g2ckFsGszB), "Warrior" de mastjie (CC0, 4300, https://poly.pizza/m/Z6ZUtm6kc1) e
    "Warrior" de mastjie (CC0, 4222, https://poly.pizza/m/RaWl2GJ0NZ). Nenhum grego/hoplita livre
    apareceu; os três têm proporção realista (o atual é cartum como Ícaro) e não têm animação
  - propostas desta etapa: escudo bloqueia até 45° acima da horizontal e o guarda com escudo gira
    devagar; o altar passou para a entrada do 4º pedaço de Creta (90 m, desde G-028). O atraso de
    0,12 s da batida saiu em G-028; o ESC fora da partida, desde G-028, pergunta "Sair do jogo?" no
    menu inicial
  - jogar e cronometrar a subida: os 10 min são conta (`REWORK.md`, Ritmo da subida completa)
- os 2 ou 3 lugares sorteados de poder temporário valem nos pedaços das fases altas (os de Creta
  têm um lugar só, que fica como era)
- etapa 3 do rework: chefe Sol e os dois finais
