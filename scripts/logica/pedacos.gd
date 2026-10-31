class_name Pedacos
extends RefCounted
## Pedaços desenhados à mão, por fase (docs/REWORK.md, glossário). A cada partida, cada fase
## sorteia uma sequência destes pedaços (Fases.montar). Coordenadas em metros, relativas à
## base do pedaço: x de lado (0 = centro da tela), y = topo da plataforma. Toda plataforma é
## alcançável a partir da anterior (teste_pedacos.gd). A entrada de todo pedaço é uma fixa em
## (0, 0); a última plataforma alcança a entrada do próximo, em (0, ALTURA).
## Listas opcionais: "penas" (lugares de pena solta, [x, y]) e "colunas" (índices das plataformas
## com uma coluna grega, que faz sombra); "bau" é o índice da plataforma onde pode ficar um baú;
## "guardas", os índices das plataformas onde pode ficar um guarda de Minos (Creta).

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
			"guardas": [9],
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
			"guardas": [3],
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
			"guardas": [8],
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
			"guardas": [7],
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
			"guardas": [4],
			"bau": 8,
			"colunas": [2, 6, 11],
			"penas": [[-8.0, 9.1], [9.0, 17.0]]},
	],
	# cidade
	[
		{"nome": "telhados",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 4.0, 2.5], ["movel", 0.0, 5.1], ["fixa", -3.0, 7.6],
				["fixa", 1.0, 10.1], ["instavel", 4.0, 12.6], ["fixa", 0.0, 15.1], ["fixa", -4.0, 17.6],
				["movel", 0.0, 20.2], ["fixa", 3.0, 22.7], ["instavel", -1.0, 25.1], ["fixa", 2.0, 27.6]
			],
			"inimigos": [[0.0, 10.0]],
			"itens": [[-4.0, 18.5]]},
		{"nome": "varais",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -4.0, 2.5], ["fixa", 1.0, 5.0], ["fixa", 7.0, 5.3],
				["movel", 2.0, 7.9], ["fixa", -2.0, 10.4], ["fixa", -7.0, 10.8], ["fixa", -2.0, 13.3],
				["instavel", 2.0, 15.8], ["fixa", -1.0, 18.3], ["movel", 3.0, 20.8], ["fixa", -1.0, 23.2],
				["fixa", 2.0, 25.6], ["fixa", -1.0, 27.8]
			],
			"inimigos": [[0.0, 15.0]],
			"itens": []},
		{"nome": "torre_do_relogio",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 3.0, 2.5], ["instavel", -1.0, 5.0], ["fixa", 3.0, 7.5],
				["pula_pula", -1.0, 10.0], ["fixa", 3.0, 17.5], ["fixa", -1.0, 20.0], ["instavel", 3.0, 22.5],
				["fixa", -1.0, 24.9], ["fixa", 2.0, 27.4]
			],
			"inimigos": [[0.0, 7.0]],
			"itens": [[3.0, 26.0]]},
		{"nome": "mercado",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", 0.0, 2.5], ["fixa", 4.0, 5.0], ["fixa", -1.0, 7.5],
				["fixa", -6.0, 7.8], ["movel", -3.0, 10.4], ["fixa", 1.0, 12.9], ["instavel", 5.0, 15.3],
				["fixa", 1.0, 17.8], ["fixa", -3.0, 20.3], ["fixa", 1.0, 22.8], ["fixa", -2.0, 25.2],
				["fixa", 1.0, 27.6]
			],
			"inimigos": [[2.0, 20.0]],
			"itens": []},
		{"nome": "aquedutos",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -5.0, 2.4], ["fixa", 1.5, 2.7], ["instavel", 6.5, 3.1],
				["fixa", 2.0, 5.7], ["movel", -2.0, 8.2], ["fixa", 2.0, 10.8], ["fixa", -2.0, 13.3],
				["instavel", 2.0, 15.8], ["fixa", -3.0, 18.3], ["fixa", 2.0, 20.8], ["fixa", -1.0, 23.3],
				["fixa", 2.0, 25.6], ["fixa", -1.0, 27.8]
			],
			"inimigos": [[0.0, 13.0]],
			"itens": [[1.5, 3.7]]},
	],
	# subida
	[
		{"nome": "rochedo",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", 3.0, 2.5], ["fixa", -1.0, 5.1], ["movel", 2.0, 7.6],
				["fixa", -2.0, 10.2], ["pula_pula", 2.0, 12.7], ["fixa", -1.0, 20.2], ["instavel", 3.0, 22.7],
				["fixa", -1.0, 25.2], ["fixa", 2.0, 27.6]
			],
			"inimigos": [[0.0, 9.0], [0.0, 22.0]],
			"itens": []},
		{"nome": "ninhos",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -4.0, 2.5], ["instavel", 1.0, 5.0], ["fixa", 6.0, 5.3],
				["movel", 1.0, 7.9], ["instavel", -3.0, 10.4], ["fixa", 1.0, 12.9], ["movel", -2.0, 15.5],
				["fixa", 2.0, 18.0], ["instavel", -2.0, 20.5], ["fixa", 2.0, 23.0], ["fixa", -1.0, 25.4],
				["fixa", 1.0, 27.6]
			],
			"inimigos": [[0.0, 12.0]],
			"itens": [[1.0, 6.5]]},
		{"nome": "trampolins",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 2.0, 2.5], ["pula_pula", -1.0, 5.0], ["fixa", 3.0, 12.0],
				["pula_pula", -1.0, 14.5], ["fixa", 2.0, 22.5], ["instavel", -2.0, 25.0], ["fixa", 1.0, 27.4]
			],
			"inimigos": [[0.0, 15.0]],
			"itens": []},
		{"nome": "penhasco",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -1.0, 2.5], ["fixa", 3.0, 5.1], ["instavel", -1.0, 7.6],
				["fixa", -6.0, 7.9], ["fixa", -2.0, 10.5], ["movel", 2.0, 13.0], ["instavel", -1.0, 15.6],
				["fixa", 3.0, 18.1], ["fixa", -1.0, 20.6], ["movel", 1.0, 23.1], ["fixa", -1.0, 25.5],
				["fixa", 1.0, 27.7]
			],
			"inimigos": [[0.0, 8.0], [0.0, 20.0]],
			"itens": []},
		{"nome": "ventos_altos",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", -3.0, 2.5], ["fixa", 1.0, 5.1], ["instavel", 5.0, 7.5],
				["fixa", 1.0, 10.1], ["movel", -2.0, 12.6], ["fixa", 2.0, 15.2], ["instavel", -2.0, 17.7],
				["fixa", 3.0, 20.2], ["fixa", -1.0, 22.7], ["instavel", 2.0, 25.2], ["fixa", 0.0, 27.6]
			],
			"inimigos": [[0.0, 17.0]],
			"itens": [[5.0, 8.6]]},
	],
	# nuvens
	[
		{"nome": "nuvens_em_fila",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", -4.0, 2.5], ["instavel", 2.0, 2.9], ["instavel", 6.5, 3.2],
				["fixa", 2.0, 5.8], ["movel", -2.0, 8.3], ["instavel", 2.0, 10.9], ["fixa", -2.0, 13.4],
				["fixa", 2.0, 15.9], ["movel", -1.0, 18.4], ["fixa", 2.0, 20.9], ["instavel", -1.0, 23.3],
				["fixa", 1.0, 25.5], ["fixa", -1.0, 27.7]
			],
			"inimigos": [[0.0, 10.0], [0.0, 21.0]],
			"itens": []},
		{"nome": "torres_de_nuvem",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 3.0, 2.5], ["movel", -1.0, 5.1], ["instavel", 3.0, 7.6],
				["pula_pula", -1.0, 10.1], ["fixa", 3.0, 17.6], ["fixa", -1.0, 20.1], ["movel", 2.0, 22.6],
				["fixa", 0.0, 25.0], ["fixa", 2.0, 27.4]
			],
			"inimigos": [[0.0, 13.0]],
			"itens": [[3.0, 20.5]]},
		{"nome": "ceu_aberto",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", 0.0, 2.5], ["instavel", -4.0, 5.1], ["fixa", 1.0, 7.6],
				["instavel", 7.0, 7.9], ["fixa", 3.0, 10.5], ["movel", -1.0, 13.0], ["instavel", 3.0, 15.6],
				["fixa", -1.0, 18.1], ["instavel", 2.0, 20.6], ["fixa", -2.0, 23.1], ["fixa", 0.0, 25.5],
				["fixa", 2.0, 27.7]
			],
			"inimigos": [[0.0, 7.0], [0.0, 19.0]],
			"itens": []},
		{"nome": "granizo",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 3.0, 2.5], ["movel", -1.0, 5.1], ["fixa", 3.0, 7.6],
				["fixa", -2.0, 10.1], ["movel", 2.0, 12.7], ["instavel", -2.0, 15.2], ["fixa", 2.0, 17.7],
				["instavel", -3.0, 18.0], ["fixa", -2.0, 20.6], ["instavel", 1.0, 23.1], ["fixa", 0.0, 25.5],
				["fixa", 2.0, 27.7]
			],
			"inimigos": [[0.0, 11.0], [0.0, 23.0]],
			"itens": [[-3.0, 19.4]]},
		{"nome": "arco_iris",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", -3.0, 2.5], ["pula_pula", 1.0, 5.0], ["instavel", -2.0, 12.0],
				["fixa", 2.0, 14.5], ["movel", -1.0, 17.1], ["instavel", 3.0, 19.6], ["fixa", -1.0, 22.1],
				["instavel", 2.0, 24.6], ["fixa", 0.0, 27.4]
			],
			"inimigos": [[0.0, 16.0]],
			"itens": []},
	],
	# ceu
	[
		{"nome": "raios_de_sol",
			"plataformas": [
				["fixa", 0.0, 0.0], ["fixa", 3.0, 2.5], ["movel", -1.0, 5.1], ["fixa", 3.0, 7.6],
				["movel", -1.0, 10.2], ["instavel", 3.0, 12.7], ["fixa", -2.0, 15.2], ["movel", 2.0, 17.7],
				["instavel", -2.0, 20.2], ["instavel", 4.5, 20.5], ["fixa", 1.0, 23.1], ["instavel", -1.0, 25.5],
				["fixa", 1.0, 27.7]
			],
			"inimigos": [[0.0, 8.0], [0.0, 16.0], [0.0, 24.0]],
			"itens": []},
		{"nome": "plumas",
			"plataformas": [
				["fixa", 0.0, 0.0], ["pula_pula", 0.0, 2.5], ["fixa", 3.0, 9.5], ["movel", -1.0, 12.1],
				["pula_pula", 2.0, 14.6], ["instavel", -1.0, 22.1], ["instavel", 2.0, 24.7], ["fixa", -1.0, 27.3]
			],
			"inimigos": [[0.0, 12.0], [0.0, 22.0]],
			"itens": [[-1.0, 20.0]]},
		{"nome": "coroa",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", -1.0, 2.5], ["instavel", 3.0, 5.1], ["fixa", -3.5, 5.4],
				["movel", -1.0, 8.0], ["instavel", 3.0, 10.5], ["fixa", -2.0, 13.0], ["fixa", 3.0, 15.5],
				["movel", -1.0, 18.1], ["instavel", 2.0, 20.6], ["fixa", -1.0, 23.0], ["fixa", 1.0, 25.4],
				["fixa", -1.0, 27.7]
			],
			"inimigos": [[0.0, 9.0], [0.0, 20.0]],
			"itens": []},
		{"nome": "chamas",
			"plataformas": [
				["fixa", 0.0, 0.0], ["instavel", -3.0, 2.5], ["fixa", 3.0, 2.8], ["movel", 0.0, 5.4],
				["instavel", -3.0, 7.9], ["instavel", 4.0, 8.2], ["fixa", 1.0, 10.8], ["movel", -2.0, 13.3],
				["instavel", 2.0, 15.8], ["fixa", -2.0, 18.3], ["instavel", 1.0, 20.9], ["fixa", -1.0, 23.3],
				["instavel", 1.0, 25.5], ["fixa", -1.0, 27.7]
			],
			"inimigos": [[0.0, 7.0], [0.0, 15.0], [0.0, 23.0]],
			"itens": []},
		{"nome": "perto_do_sol",
			"plataformas": [
				["fixa", 0.0, 0.0], ["movel", 0.0, 2.5], ["instavel", 3.0, 5.1], ["fixa", -1.0, 7.6],
				["instavel", 3.0, 10.1], ["pula_pula", -1.0, 12.6], ["fixa", 2.0, 19.6], ["movel", 0.0, 22.1],
				["instavel", -1.0, 24.7], ["fixa", 1.0, 27.5]
			],
			"inimigos": [[0.0, 10.0], [0.0, 21.0]],
			"itens": [[3.0, 13.5]]},
	],
]
