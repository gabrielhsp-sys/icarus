# Referências visuais — Grécia estilizada (G-031)

Fichas no formato da pesquisa de referência: **extrair princípio, nunca copiar composição**. Vieram
da Parte E do diagnóstico de 2026-11-13 (fontes consultadas naquele dia, só resumos de busca; as
citações literais precisam ser conferidas na fonte antes de irem para a apresentação). Nenhum asset
de nenhuma delas entrou no jogo: tudo o que está no Icarus foi feito para o projeto ou tem linha
própria em [`CREDITOS.md`](CREDITOS.md).

| # | Referência | Tipo | Princípio extraído | O que NÃO veio junto | Como virou Icarus | Licença conferida |
|---|---|---|---|---|---|---|
| 1 | Hades (Supergiant, 2020) | visual + fluxo | traço de nanquim sobre blocos de cor; cada ataque tem um aviso com forma própria | câmera isométrica, ilustração 2D, retratos falados | contorno de nanquim (`Paleta.CONTORNO`), mais grosso nos personagens; aviso de ataque com três formas (linha tracejada, risco travado, faixa do grifo) | só referência; nenhum asset |
| 2 | Apotheon (Alientrap, 2015) | visual + mecanismo | cerâmica de figuras negras escolhida por legibilidade; névoa em camadas separa frente e fundo | o jogo todo em 2D chapado, textura de cerâmica por cima de tudo | a cerâmica é a voz de tudo o que é 2D (painéis, botões, cartas, medalhões dos itens); o cenário de fundo é puxado para a cor da névoa | só referência |
| 3 | Jusant (Don't Nod, 2023) | fluxo | jogo vertical em que a mesma rocha atravessa os capítulos e quem os diferencia é a cor, com passagem gradual | ritmo contemplativo, câmera livre | uma laje de mármore só; o céu é um degradê contínuo por altura, sem corte de fase | só referência |
| 4 | RiME (Tequila Works, 2017) | visual | luz mediterrânea: claro sem estourar, sombra azulada | puzzle lento, ilha aberta | sombra do toon em azul-violeta (`Paleta.SOMBRA_DO_TOON`); tonemap e luz mais baixa: o "quase branco" das fases altas caiu de até 31% da tela para 0,1% | só referência |
| 5 | Immortals Fenyx Rising (Ubisoft Quebec, 2020) | visual | cor por deus; criaturas reconhecíveis pela silhueta | mundo aberto, detalhe de AAA | harpia, grifo, fênix e espírito com silhueta e cor próprias; raridade com cor própria | só referência |
| 6 | Monument Valley (ustwo, 2014) | mecanismo | paleta afinada olhando todas as telas lado a lado | isometria, ilusões | as folhas de contato das 5 fases são o roteiro de cor; as cinco paradas do céu foram escolhidas olhando a folha | só referência |
| 7 | Policromia grega (*Gods in Color*, *Chroma*) | visual, fonte primária | o mármore grego era pintado | tratar as reconstruções como verdade fechada | mármore claro com frisos pintados (terracota, azul, preto) em plataformas, colunas, altar, torre e templo | nenhuma foto de museu foi usada |
| 8 | Cerâmica ática de figuras negras e vermelhas | visual, fonte primária | paleta mínima, figura em silhueta, frisos em faixa | copiar cenas de vasos; usar foto de acervo | `PainelDeCeramica`, o meandro, o medalhão dos itens de poder, a ânfora | obra em domínio público; nenhuma foto usada |
| 9 | Documentação do Godot, "Environment and post-processing" | mecanismo | tonemap, glow e névoa num recurso só; glow antes do tonemap | névoa volumétrica | `scripts/efeitos/ambiente_da_subida.gd`: Filmic, branco em 1,6, bloom baixo | documentação oficial; nenhum trecho copiado |

**O que o Icarus faz diferente das referências.** Nenhuma delas é um jogo 3D low-poly de subida
vertical com tiro. O Icarus fica com o que só ele tem: a altura como eixo de cor (do amanhecer de
terracota em Creta ao dourado do Sol), a cerâmica de figuras negras como voz da interface e o Ícaro
de Guilherme Falcucci como único personagem de autor; das referências ficam três decisões: paleta
vista em conjunto, luz clara sem estourar com sombra colorida, e legibilidade por silhueta e contorno.

**Assets externos desta etapa:** só duas fontes (Cinzel e Alegreya Sans, SIL OFL 1.1, do repositório
`google/fonts`), com a licença lida no `OFL.txt` de cada uma. Nenhum modelo, textura ou imagem de fora.
