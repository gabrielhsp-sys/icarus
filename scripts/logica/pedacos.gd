class_name Pedacos
extends RefCounted
## Pedaços desenhados, por fase (docs/REWORK.md, glossário). A cada partida, cada fase sorteia
## uma sequência destes pedaços (Fases.montar). Coordenadas em metros, relativas à base do
## pedaço: x de lado (0 = centro da tela), y = topo da plataforma. Toda plataforma é alcançável a
## partir da anterior (teste_pedacos.gd). A entrada de todo pedaço é uma fixa em (0, 0), sempre
## com a largura cheia; a última plataforma alcança a entrada do próximo, em (0, ALTURA). As
## outras plataformas têm a largura da fase (Ajustes.LARGURA_DAS_PLATAFORMAS_POR_FASE).
##
## Tipos de plataforma: "fixa", "movel", "instavel", "pula_pula" e, desde G-028, "desmoronavel"
## (coluna grega que desmorona depois de pisada, Cidade) e "nuvem" (some depois de pisada e volta,
## Nuvens e Céu).
## Listas opcionais: "itens" (2 ou 3 lugares de poder temporário, [x, y]; a partida sorteia um),
## "penas" (lugares de pena solta, [x, y]), "colunas" (índices das plataformas com uma coluna
## grega, que faz sombra), "bau" (índice da plataforma onde pode ficar um baú) e os lugares de
## inimigo (G-028): "guardas" (índices das plataformas onde fica um guarda), "torres" ([x, y] do
## alto de uma torre na borda, Cidade) e "voos" ([x, y] no ar: harpia, grifo, espírito de fogo,
## fênix). Obstáculos (G-028): "espinhos" ([x, y, largura], bronze que dá golpe, Cidade),
## "ventos" ([x, y, altura], corrente que empurra para cima, Subida) e "rajadas" ([y, altura],
## faixa de vento lateral anunciada, Nuvens).
## Pedaços de relíquia (RELIQUIAS, G-028): "reliquia" ([x, y] da relíquia), e um caminho lateral
## ("lateral": plataformas fora do caminho principal, a primeira alcançável da plataforma
## "lateral_de") ou um desafio ("desafio": [y do começo, y do fim], subir sem levar golpe).
## Fases 1 a 4 geradas em 2026-11-02 por um roteiro offline com a mesma regra de alcance
## (semente 2028, fora do repositório) e conferidas por teste_pedacos.gd; dá para editar à mão.

const ALTURA := 30.0  ## todo pedaço tem esta altura

## Ordem das fases: Terra/Creta, Cidade, Subida, Nuvens, Céu (a mesma de Cenarios.NOMES).
const FASES := [
	# creta
	[
		{"nome": "escadaria",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 3.0, 2.5], ["fixa", -1.0, 5.0], ["fixa", 3.0, 7.5],
				["fixa", -2.0, 10.0], ["fixa", 2.5, 12.5], ["fixa", -2.5, 15.0], ["fixa", 1.5, 17.5],
				["fixa", -3.0, 20.0], ["fixa", 1.0, 22.5], ["fixa", -2.0, 25.0], ["fixa", 2.0, 27.4]
			],
			"inimigos": [],
			"itens": [[-2.0, 13.5]],
			"guardas": [6, 9],
			"bau": 5,
			"colunas": [3, 7, 10],
			"penas": [[0.5, 9.0], [-0.5, 21.5]]},
		{"nome": "muro_de_creta",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -4.0, 2.4], ["fixa", 1.0, 5.0], ["fixa", 6.0, 5.3],
				["fixa", 2.0, 7.9], ["fixa", -3.0, 10.3], ["fixa", -8.0, 10.7], ["fixa", -3.0, 13.2],
				["fixa", 2.0, 15.7], ["fixa", -2.0, 18.2], ["fixa", 3.0, 20.7], ["fixa", 0.0, 23.2],
				["fixa", -1.0, 25.6], ["fixa", 2.0, 27.8]
			],
			"inimigos": [],
			"itens": [],
			"guardas": [3, 10],
			"bau": 6,
			"colunas": [2, 8, 12],
			"penas": [[6.0, 6.6], [-8.0, 12.0]]},
		{"nome": "oliveiras",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 4.0, 2.5], ["fixa", 0.0, 5.0], ["fixa", -4.0, 7.5],
				["fixa", 0.5, 10.0], ["fixa", 5.0, 12.4], ["fixa", 1.0, 14.9], ["fixa", -3.0, 17.4],
				["fixa", -8.0, 17.9], ["fixa", -4.0, 20.5], ["fixa", 1.0, 23.0], ["fixa", -1.5, 25.5],
				["fixa", 1.5, 27.8]
			],
			"inimigos": [],
			"itens": [[5.0, 13.4]],
			"guardas": [3, 8],
			"bau": 4,
			"colunas": [1, 6, 10],
			"penas": [[2.0, 3.8], [-8.0, 19.2]]},
		{"nome": "primeiro_pula_pula",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -3.0, 2.5], ["fixa", 1.0, 5.0], ["pula_pula", -2.0, 7.5],
				["fixa", 1.0, 14.5], ["fixa", -3.0, 17.0], ["fixa", 2.0, 19.5], ["fixa", -2.0, 22.1],
				["fixa", 3.0, 24.7], ["fixa", -1.0, 27.3]
			],
			"inimigos": [],
			"itens": [[1.0, 13.5]],
			"guardas": [4, 7],
			"bau": 5,
			"colunas": [2, 6],
			"penas": [[-2.0, 11.0], [0.5, 23.6]]},
		{"nome": "porto",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 5.0, 2.4], ["fixa", 1.0, 5.0], ["fixa", -3.5, 7.5],
				["fixa", -8.0, 7.8], ["fixa", -4.0, 10.4], ["fixa", 0.0, 12.9], ["fixa", 4.0, 15.3],
				["fixa", 9.0, 15.7], ["fixa", 5.0, 18.2], ["fixa", 1.0, 20.7], ["fixa", -2.0, 23.2],
				["fixa", 1.0, 25.6], ["fixa", -2.0, 27.8]
			],
			"inimigos": [],
			"itens": [],
			"guardas": [4, 9],
			"bau": 8,
			"colunas": [2, 6, 11],
			"penas": [[-8.0, 9.1], [9.0, 17.0]]},
	],
	# cidade
	[
		{"nome": "telhados",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", 5.0, 2.5], ["fixa", 1.5, 4.9], ["fixa", 5.0, 7.4],
				["fixa", -0.5, 10.0], ["fixa", 4.0, 12.5], ["desmoronavel", 1.0, 15.1], ["fixa", 5.5, 17.6],
				["fixa", 8.5, 20.2], ["desmoronavel", 3.5, 22.7], ["instavel", 6.5, 25.1], ["fixa", 3.5, 27.6]
			],
			"guardas": [4, 5, 11],
			"torres": [[-9.5, 12.5], [9.5, 20.5]],
			"colunas": [7, 8],
			"espinhos": [[-5.5, 5.6, 1.6], [-4.5, 9.4, 1.6]],
			"itens": [[-0.5, 11.0], [4.0, 13.5]],
			"penas": [[-1.0, 26.5], [5.5, 21.5]]},
		{"nome": "varais",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", -3.5, 2.4], ["desmoronavel", 0.0, 4.8], ["fixa", -4.0, 7.4],
				["fixa", 0.5, 9.9], ["movel", -0.5, 12.5], ["desmoronavel", 4.5, 15.1], ["fixa", 1.0, 17.6],
				["fixa", 6.5, 20.0], ["movel", 6.5, 22.4], ["movel", 7.0, 25.0], ["fixa", 3.0, 27.5]
			],
			"guardas": [4, 7, 11],
			"torres": [[-9.5, 6.5], [-9.5, 10.0]],
			"colunas": [3, 8],
			"espinhos": [[8.5, 13.4, 1.6], [-8.0, 11.7, 1.6]],
			"itens": [[-4.0, 8.4], [0.5, 10.9], [1.0, 18.6]],
			"penas": [[-7.5, 17.5], [-3.5, 23.0]]},
		{"nome": "torre_do_relogio",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -4.5, 2.5], ["fixa", -7.5, 5.1], ["fixa", -3.5, 7.5],
				["movel", -3.0, 10.0], ["desmoronavel", -6.0, 12.4], ["fixa", -2.0, 15.0], ["fixa", -5.0, 17.6],
				["fixa", -2.0, 20.3], ["instavel", -6.0, 22.7], ["fixa", -1.5, 25.1], ["fixa", -4.5, 27.8]
			],
			"guardas": [1, 7, 8],
			"torres": [[-9.5, 8.5], [9.5, 15.0]],
			"colunas": [3, 10],
			"espinhos": [[7.5, 4.9, 1.6], [8.5, 15.9, 1.6]],
			"itens": [[-7.5, 6.1], [-5.0, 18.6], [-4.5, 28.8]],
			"penas": [[6.0, 6.5], [-8.5, 20.5]]},
		{"nome": "mercado",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -1.5, 2.5], ["fixa", 2.5, 5.1], ["instavel", 7.0, 7.5],
				["fixa", 2.5, 10.0], ["instavel", 7.0, 12.5], ["fixa", 3.0, 14.9], ["fixa", 6.0, 17.5],
				["fixa", 1.5, 19.9], ["desmoronavel", 7.0, 22.5], ["fixa", 2.5, 25.2], ["movel", -0.5, 27.7]
			],
			"guardas": [4, 7, 10],
			"torres": [[-9.5, 19.0], [9.5, 10.0]],
			"colunas": [2, 6],
			"espinhos": [[-6.5, 11.0, 1.6], [-5.0, 19.4, 1.6]],
			"itens": [[3.0, 15.9], [1.5, 20.9]],
			"penas": [[-1.5, 19.5], [-2.5, 15.0]]},
		{"nome": "aquedutos",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -3.5, 2.4], ["fixa", 1.0, 5.0], ["instavel", -3.5, 7.6],
				["desmoronavel", 2.0, 10.1], ["fixa", -1.5, 12.5], ["instavel", 2.0, 15.0], ["fixa", -1.5, 17.6],
				["movel", 1.5, 20.2], ["desmoronavel", -3.0, 22.6], ["desmoronavel", 1.5, 25.1], ["fixa", 4.5, 27.6]
			],
			"guardas": [2, 7, 11],
			"torres": [[-9.5, 10.0], [-9.5, 23.0]],
			"colunas": [5],
			"espinhos": [[7.5, 11.6, 1.6], [-8.0, 24.8, 1.6]],
			"itens": [[1.0, 6.0], [-1.5, 18.6]],
			"penas": [[7.5, 12.0], [6.0, 9.0]]},
		{"nome": "agora",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", -5.0, 2.5], ["fixa", -9.0, 5.1], ["instavel", -5.5, 7.7],
				["fixa", -9.0, 10.3], ["desmoronavel", -5.0, 12.9], ["fixa", -8.5, 15.4], ["desmoronavel", -5.0, 17.9],
				["fixa", -9.0, 20.3], ["fixa", -5.5, 22.9], ["fixa", -9.5, 25.4], ["fixa", -4.5, 27.8]
			],
			"guardas": [8, 9, 11],
			"torres": [[9.5, 9.0], [9.5, 20.0]],
			"colunas": [6, 10],
			"espinhos": [[3.5, 10.8, 1.6], [6.5, 14.4, 1.6]],
			"itens": [[-9.0, 11.3], [-9.0, 21.3]],
			"penas": [[3.0, 5.5], [2.5, 14.5]]},
	],
	# subida
	[
		{"nome": "rochedo",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -3.0, 2.7], ["movel", 2.5, 5.2], ["fixa", -1.5, 8.0],
				["instavel", 2.0, 10.6], ["pula_pula", -2.5, 13.3], ["fixa", 2.0, 20.1], ["fixa", -1.5, 22.8],
				["instavel", 4.0, 25.3], ["fixa", -0.5, 27.8]
			],
			"voos": [[-6.5, 8.0], [-0.5, 13.5], [8.0, 18.5], [8.0, 26.0]],
			"ventos": [[6.5, 10.2, 7.0]],
			"itens": [[2.0, 21.1], [-0.5, 28.8]],
			"penas": [[-5.5, 24.0], [-3.5, 10.5]]},
		{"nome": "ninhos",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 5.0, 2.5], ["fixa", 1.0, 5.0], ["instavel", 6.0, 7.5],
				["instavel", 1.5, 10.0], ["fixa", -1.5, 12.6], ["fixa", 1.5, 15.1], ["fixa", -3.0, 17.9],
				["pula_pula", 2.0, 20.6], ["fixa", -2.5, 27.3]
			],
			"voos": [[-3.5, 8.0], [7.0, 12.5], [6.0, 17.5], [7.5, 22.0]],
			"ventos": [[7.5, 17.9, 7.0]],
			"itens": [[1.0, 6.0], [1.5, 16.1]],
			"penas": [[4.0, 17.5], [4.0, 8.0]]},
		{"nome": "trampolins",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 4.5, 2.7], ["fixa", 8.5, 5.2], ["pula_pula", 4.5, 7.9],
				["fixa", 8.5, 14.5], ["movel", 4.5, 17.0], ["pula_pula", 0.5, 19.7], ["fixa", 6.5, 27.2]
			],
			"voos": [[-4.0, 8.0], [-6.0, 15.0], [7.0, 21.0], [0.5, 25.5]],
			"ventos": [[-7.0, 12.6, 7.0]],
			"itens": [[4.5, 3.7], [8.5, 6.2], [6.5, 28.2]],
			"penas": [[3.0, 22.5], [-1.5, 7.0]]},
		{"nome": "penhasco",
			"plataformas": [
				["fixa", 0.0, 0.0], ["pula_pula", 5.5, 2.5], ["fixa", 1.5, 9.3], ["fixa", -3.0, 12.1],
				["movel", -1.5, 14.7], ["movel", -2.0, 17.4], ["pula_pula", 1.0, 20.2], ["fixa", -4.0, 27.4]
			],
			"voos": [[-3.0, 4.0], [-2.0, 9.0], [8.0, 14.5], [-2.5, 23.5]],
			"ventos": [[7.5, 12.6, 7.0]],
			"itens": [[1.5, 10.3], [-3.0, 13.1], [-4.0, 28.4]],
			"penas": [[1.5, 23.5], [-2.5, 22.0]]},
		{"nome": "ventos_altos",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -4.0, 2.5], ["pula_pula", 1.0, 5.2], ["fixa", 6.0, 11.8],
				["fixa", 0.5, 14.6], ["movel", 5.5, 17.2], ["movel", 1.0, 19.7], ["fixa", 6.0, 22.2],
				["fixa", 2.0, 24.7], ["fixa", 6.0, 27.4]
			],
			"voos": [[6.0, 5.5], [8.0, 12.5], [-4.0, 17.5], [-3.0, 23.0]],
			"ventos": [[-7.5, 7.3, 7.0]],
			"itens": [[2.0, 25.7], [6.0, 28.4]],
			"penas": [[8.0, 21.0], [-6.0, 21.0]]},
		{"nome": "garganta",
			"plataformas": [
				["fixa", 0.0, 0.0], ["pula_pula", 3.5, 2.6], ["fixa", -1.0, 9.9], ["movel", 0.0, 12.4],
				["fixa", -4.0, 15.1], ["instavel", -1.0, 17.7], ["pula_pula", -6.0, 20.5], ["fixa", -2.0, 27.1]
			],
			"voos": [[-0.5, 6.5], [4.5, 13.0], [7.0, 17.5], [2.0, 25.5]],
			"ventos": [[8.5, 14.1, 7.0]],
			"itens": [[-1.0, 10.9], [-4.0, 16.1], [-2.0, 28.1]],
			"penas": [[2.5, 5.0], [1.0, 20.5]]},
	],
	# nuvens
	[
		{"nome": "nuvens_em_fila",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", -3.0, 2.8], ["nuvem", 0.5, 5.6], ["nuvem", 5.5, 8.4],
				["fixa", 9.0, 11.1], ["fixa", 5.0, 13.8], ["instavel", 1.5, 16.6], ["fixa", 6.0, 19.2],
				["nuvem", 1.0, 22.0], ["nuvem", 5.5, 24.6], ["fixa", 1.5, 27.4]
			],
			"voos": [[-7.0, 4.0], [-3.5, 8.5], [-2.5, 16.0], [-5.5, 24.0]],
			"rajadas": [[16.0, 3.0], [21.0, 3.0]],
			"itens": [[5.0, 14.8], [1.5, 28.4]],
			"penas": [[8.0, 8.5], [-5.5, 25.0]]},
		{"nome": "torres_de_nuvem",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -4.0, 2.6], ["nuvem", 0.5, 5.4], ["nuvem", 5.0, 8.1],
				["instavel", 0.0, 10.9], ["nuvem", 4.0, 13.6], ["fixa", 1.0, 16.3], ["movel", 5.0, 19.1],
				["nuvem", 1.5, 21.9], ["nuvem", 4.5, 24.5], ["fixa", 0.5, 27.1]
			],
			"voos": [[-4.0, 6.5], [-3.0, 14.5], [-7.0, 19.0], [7.0, 24.0]],
			"rajadas": [[6.0, 3.0], [21.0, 3.0]],
			"itens": [[-4.0, 3.6], [1.0, 17.3], [0.5, 28.1]],
			"penas": [[-5.0, 11.0], [-7.5, 8.5]]},
		{"nome": "ceu_aberto",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", 5.0, 2.7], ["nuvem", 1.0, 5.5], ["nuvem", 5.0, 8.1],
				["nuvem", 9.0, 10.7], ["instavel", 6.0, 13.5], ["nuvem", 9.5, 16.1], ["fixa", 4.5, 18.8],
				["fixa", 9.0, 21.5], ["fixa", 6.0, 24.3], ["movel", 6.5, 27.1]
			],
			"voos": [[-5.0, 6.0], [4.0, 14.0], [6.5, 19.0], [-5.5, 24.5]],
			"rajadas": [[16.0, 3.0], [21.0, 3.0]],
			"itens": [[4.5, 19.8], [9.0, 22.5], [6.0, 25.3]],
			"penas": [[-1.0, 18.0], [-5.0, 21.0]]},
		{"nome": "granizo",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -1.5, 2.6], ["fixa", 3.5, 5.4], ["fixa", -0.5, 8.2],
				["fixa", 2.5, 10.9], ["instavel", -1.0, 13.7], ["nuvem", 2.5, 16.5], ["fixa", 7.5, 19.3],
				["movel", 2.0, 21.9], ["nuvem", -1.5, 24.7], ["fixa", 3.0, 27.3]
			],
			"voos": [[6.0, 5.5], [-6.5, 10.0], [5.5, 17.0], [7.5, 25.5]],
			"rajadas": [[16.0, 3.0], [21.0, 3.0]],
			"itens": [[-0.5, 9.2], [7.5, 20.3]],
			"penas": [[6.5, 13.0], [-7.0, 5.5]]},
		{"nome": "arco_iris",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -0.5, 2.7], ["nuvem", 3.5, 5.4], ["nuvem", -0.5, 8.2],
				["fixa", 4.0, 10.9], ["fixa", -1.0, 13.7], ["nuvem", 2.0, 16.3], ["instavel", 5.0, 19.0],
				["nuvem", 0.5, 21.7], ["instavel", 5.5, 24.4], ["fixa", 2.5, 27.2]
			],
			"voos": [[4.5, 8.5], [-8.5, 15.0], [-1.5, 20.0], [-2.5, 25.0]],
			"rajadas": [[11.0, 3.0], [16.0, 3.0]],
			"itens": [[4.0, 11.9], [2.5, 28.2]],
			"penas": [[-6.5, 19.5], [-2.0, 24.0]]},
		{"nome": "neblina",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -4.5, 2.8], ["fixa", -9.5, 5.6], ["movel", -5.0, 8.2],
				["nuvem", -1.5, 11.0], ["fixa", -5.0, 13.8], ["instavel", -1.0, 16.5], ["nuvem", -6.0, 19.1],
				["fixa", -9.5, 21.9], ["nuvem", -7.0, 24.6], ["fixa", -4.0, 27.3]
			],
			"voos": [[6.5, 8.0], [7.0, 18.0], [3.5, 22.5], [-2.0, 27.0]],
			"rajadas": [[11.0, 3.0], [21.0, 3.0]],
			"itens": [[-5.0, 14.8], [-9.5, 22.9]],
			"penas": [[-6.0, 22.0], [0.0, 7.0]]},
	],
	# ceu
	[
		{"nome": "raios_de_sol",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -3.0, 2.7], ["fixa", -8.0, 5.4], ["pula_pula", -3.0, 8.1],
				["fixa", -6.0, 14.3], ["fixa", -1.5, 17.2], ["pula_pula", -6.5, 20.0], ["fixa", -3.5, 27.5]
			],
			"voos": [[7.5, 4.0], [6.0, 7.5], [-4.0, 11.0], [2.0, 14.5], [0.0, 23.0]],
			"itens": [[-6.0, 15.3], [-1.5, 18.2]],
			"penas": [[6.5, 10.5], [7.5, 13.5]]},
		{"nome": "plumas",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -3.5, 2.6], ["movel", -3.0, 5.4], ["fixa", 1.0, 8.2],
				["fixa", -4.0, 11.0], ["fixa", -9.0, 13.8], ["instavel", -4.5, 16.5], ["pula_pula", -7.5, 19.4],
				["fixa", -3.0, 27.1]
			],
			"voos": [[8.0, 7.5], [-1.5, 14.0], [0.5, 17.5], [-1.5, 22.5], [8.5, 26.5]],
			"itens": [[-3.5, 3.6], [-4.0, 12.0]],
			"penas": [[-1.5, 22.5], [-8.0, 26.5]]},
		{"nome": "coroa",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -4.0, 2.8], ["nuvem", -9.0, 5.7], ["instavel", -5.5, 8.6],
				["fixa", -1.0, 11.4], ["movel", 3.5, 14.1], ["nuvem", 6.0, 16.9], ["fixa", 9.0, 19.6],
				["instavel", 5.5, 22.4], ["fixa", 2.0, 25.2], ["fixa", 5.0, 27.8]
			],
			"voos": [[-3.5, 5.5], [1.5, 11.0], [-5.5, 15.0], [3.0, 20.5], [-4.5, 25.5]],
			"itens": [[-1.0, 12.4], [2.0, 26.2], [5.0, 28.8]],
			"penas": [[-8.0, 12.0], [6.0, 7.0]]},
		{"nome": "chamas",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -5.0, 2.8], ["fixa", -8.5, 5.4], ["instavel", -4.0, 8.2],
				["fixa", -7.5, 10.8], ["movel", -6.5, 13.6], ["movel", -6.0, 16.2], ["fixa", -1.0, 19.0],
				["instavel", -4.0, 21.7], ["nuvem", -0.5, 24.5], ["fixa", 2.5, 27.2]
			],
			"voos": [[3.0, 6.0], [-5.0, 10.5], [6.0, 17.0], [1.5, 22.0], [5.0, 27.0]],
			"itens": [[-7.5, 11.8], [2.5, 28.2]],
			"penas": [[8.0, 12.5], [1.5, 12.5]]},
		{"nome": "perto_do_sol",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 3.5, 2.8], ["instavel", 0.5, 5.5], ["fixa", 5.0, 8.3],
				["instavel", 2.0, 10.9], ["fixa", 6.5, 13.7], ["instavel", 3.0, 16.6], ["fixa", 7.0, 19.4],
				["movel", 2.0, 22.0], ["fixa", -3.0, 24.7], ["fixa", 1.5, 27.6]
			],
			"voos": [[7.0, 5.0], [0.0, 9.5], [-2.5, 15.5], [7.0, 23.0], [5.5, 26.5]],
			"itens": [[5.0, 9.3], [7.0, 20.4], [1.5, 28.6]],
			"penas": [[-0.5, 17.0], [8.0, 5.0]]},
		{"nome": "ofuscante",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -3.5, 2.8], ["nuvem", 1.5, 5.6], ["instavel", -3.5, 8.3],
				["fixa", -0.5, 11.2], ["fixa", -3.5, 13.9], ["instavel", 0.5, 16.5], ["fixa", -3.0, 19.4],
				["movel", -2.5, 22.0], ["fixa", -6.5, 24.8], ["movel", -6.5, 27.5]
			],
			"voos": [[4.0, 7.5], [3.5, 12.0], [3.0, 15.5], [-5.0, 19.5], [-0.5, 26.5]],
			"itens": [[-3.5, 14.9], [-3.0, 20.4], [-6.5, 25.8]],
			"penas": [[5.5, 8.5], [-6.5, 15.0]]},
	],
]


## Pedaços especiais com as relíquias de Dédalo (G-028), um por fase da Cidade às Nuvens. Entram
## no lugar de um pedaço sorteado enquanto a relíquia não está guardada (Fases.montar).
const RELIQUIAS := {
	1: {"nome": "telhado_do_tesouro",
		"plataformas": [
			["fixa", 0.0, 0.0], ["instavel", 3.0, 2.7], ["desmoronavel", -1.0, 5.1], ["desmoronavel", 3.0, 7.7],
			["desmoronavel", -1.5, 10.2], ["fixa", 3.0, 12.6], ["fixa", -0.5, 15.2], ["fixa", 4.0, 17.8],
			["fixa", 0.0, 20.3], ["desmoronavel", 4.5, 22.8], ["fixa", -1.0, 25.2], ["fixa", -5.5, 27.6]
		],
		"guardas": [6, 10, 11],
		"torres": [[9.5, 18.5], [-9.5, 12.0]],
		"colunas": [7, 8],
		"espinhos": [[-6.0, 13.8, 1.6]],
		"itens": [[3.0, 13.6], [4.0, 18.8], [-5.5, 28.6]],
		"penas": [[5.5, 12.0], [-3.5, 14.0]],
		"lateral_de": 6,
		"lateral": [["desmoronavel", -6.0, 16.4], ["instavel", -6.5, 18.9], ["fixa", -9.0, 21.2]],
		"reliquia": [-9.0, 22.2]},
	2: {"nome": "escalada_de_dedalo",
		"plataformas": [
			["fixa", 0.0, 0.0], ["instavel", -3.0, 2.7], ["pula_pula", 1.0, 5.2], ["fixa", 4.0, 12.4],
			["movel", 3.5, 14.9], ["movel", 0.0, 17.4], ["fixa", 5.0, 20.0], ["fixa", -0.5, 22.6],
			["fixa", 3.5, 25.3], ["fixa", -1.0, 27.8]
		],
		"voos": [[-5.0, 4.5], [-5.0, 10.0], [-3.0, 21.0], [7.5, 26.0]],
		"ventos": [[-8.0, 15.6, 7.0]],
		"itens": [[-0.5, 23.6], [3.5, 26.3]],
		"penas": [[7.0, 20.0], [-3.0, 21.0]],
		"reliquia": [-1.0, 29.0],
		"desafio": [5.0, 27.8]},
	3: {"nome": "nuvens_do_tesouro",
		"plataformas": [
			["fixa", 0.0, 0.0], ["nuvem", -3.0, 2.6], ["nuvem", 1.0, 5.4], ["nuvem", 3.5, 8.0],
			["fixa", 0.5, 10.8], ["movel", 1.0, 13.6], ["nuvem", -3.5, 16.4], ["instavel", 1.0, 19.2],
			["nuvem", -4.0, 21.9], ["instavel", 1.0, 24.6], ["fixa", -3.0, 27.2]
		],
		"voos": [[6.5, 4.5], [-6.5, 12.0], [7.0, 19.0], [-3.0, 24.5]],
		"rajadas": [[10.9, 4.0]],
		"itens": [[0.5, 11.8], [-3.0, 28.2]],
		"penas": [[-6.0, 8.0], [3.5, 26.0]],
		"lateral_de": 4,
		"lateral": [["nuvem", 5.5, 11.4], ["nuvem", 9.5, 14.0], ["fixa", 6.5, 16.6]],
		"reliquia": [6.5, 17.6]},
}
