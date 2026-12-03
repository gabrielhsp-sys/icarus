class_name Fases
extends RefCounted
## Monta as 5 fases de uma partida (docs/REWORK.md): cada fase sorteia uma sequência dos seus
## pedaços (Pedacos.FASES), sem repetir o mesmo pedaço duas vezes seguidas, e cada pedaço pode
## sair espelhado (x → -x). Quem chama passa o gerador de números, para o teste poder fixar a
## semente.


## Devolve:
##   "sequencia": [[nomes dos pedaços da fase 0], ...]
##   "plataformas": [{"tipo", "x", "y", "fase", "largura"}, ...], de baixo para cima; a última é a
##                  entrada do pedaço seguinte ao último, no céu. A entrada de cada pedaço tem
##                  3 m; as outras, Ajustes.LARGURA_DAS_PLATAFORMAS_POR_FASE (G-028)
##   "inimigos": [{"tipo", "x", "y", "fase", "elite"}, ...] (G-028): cada pedaço recebe de
##                  Ajustes.INIMIGOS_POR_PEDACO[fase] inimigos, em lugares sorteados entre os dele
##                  ("guardas", "torres", "voos"); o tipo vem do lugar e da fase (_tipo_do_lugar).
##                  Guardas ficam no topo da plataforma; em Creta, os da segunda metade da fase
##                  têm escudo (G-027). A partir da Cidade, cada um pode sair de elite
##   "itens": [{"x", "y", "fase"}, ...]: no máximo um poder por pedaço, sorteado entre os 2 ou 3
##                  lugares dele, com Ajustes.CHANCE_DE_PODER_NO_PEDACO (G-026)
##   "penas": [{"x", "y", "fase"}, ...]; cada lugar de pena solta recebe uma pena com
##                  Ajustes.CHANCE_DE_PENA_SOLTA
##   "dracmas": [{"x", "y", "fase"}, ...] (G-029): até Ajustes.DRACMAS_SOLTAS_POR_PEDACO por pedaço,
##                  em lugares arriscados sorteados (_lugares_arriscados)
##   "colunas": [{"x", "y", "fase"}, ...]: x e y do topo da plataforma onde a coluna fica (o
##                  gerador põe a coluna na ponta do lado do Sol)
##   "espinhos", "ventos": [{"x", "y", "largura" ou "altura", "fase"}, ...]; "rajadas":
##                  [{"y", "altura", "lado", "fase"}, ...] (G-028), o lado sorteado
##   "baus": [{"x", "y", "fase"}, ...]: Ajustes.BAUS_EM_CRETA baús, em pedaços diferentes de
##                  Creta, sorteados entre os lugares de baú dos pedaços
##   "reliquias": [{"id", "x", "y", "fase", "desafio"}]: na Cidade, Subida e Nuvens, cada relíquia
##                  que não está em `guardadas` vem num pedaço especial (Pedacos.RELIQUIAS), no
##                  lugar de um pedaço sorteado (nunca o primeiro); "desafio" = [y do começo, y do
##                  fim] para subir sem levar golpe, ou [] (G-028)
##   eventos (Eventos.sortear, G-028), na entrada do pedaço sorteado: "altares" e "lojas" ({"x",
##                  "y", "fase"}), baús somados a "baus", "ventanias" ({"y", "lado", "fase"}) e
##                  "tempestades" ({"y", "altura", "fase"})
##   "altura": altura do céu
static func montar(sorteio: RandomNumberGenerator, pedacos_por_fase: int, guardadas := []) -> Dictionary:
	var sequencia := []
	var listas := {}
	for nome in ["plataformas", "inimigos", "itens", "penas", "dracmas", "colunas", "espinhos", "ventos", "rajadas"]:
		listas[nome] = [] as Array[Dictionary]
	listas["reliquias"] = [] as Array[Dictionary]
	var lugares_de_bau: Array[Dictionary] = []
	var base := 0.0
	for fase in Pedacos.FASES.size():
		var nomes := []
		var anterior := -1
		var lugar_da_reliquia := -1
		if Pedacos.RELIQUIAS.has(fase) and not Reliquias.TODAS[fase - 1] in guardadas:
			lugar_da_reliquia = sorteio.randi_range(1, pedacos_por_fase - 1)
		for i in pedacos_por_fase:
			var escolhido := _sortear_sem_repetir(sorteio, Pedacos.FASES[fase].size(), anterior)
			anterior = escolhido
			var pedaco: Dictionary = Pedacos.FASES[fase][escolhido]
			if i == lugar_da_reliquia:
				pedaco = Pedacos.RELIQUIAS[fase]
			nomes.append(pedaco["nome"])
			var lado := -1.0 if sorteio.randf() < Ajustes.CHANCE_DE_ESPELHAR_O_PEDACO else 1.0
			var metade := (fase + 0.5) * pedacos_por_fase * Pedacos.ALTURA
			_por_pedaco(sorteio, pedaco, fase, base, lado, metade, listas)
			if fase == 0 and pedaco.has("bau"):
				var do_bau: Array = pedaco["plataformas"][pedaco["bau"]]
				lugares_de_bau.append({"x": do_bau[1] * lado, "y": base + do_bau[2], "fase": fase})
			base += Pedacos.ALTURA
		sequencia.append(nomes)
	listas["plataformas"].append({"tipo": "fixa", "x": 0.0, "y": base, "fase": Pedacos.FASES.size() - 1, "largura": 3.0})
	var eventos := _eventos(sorteio, pedacos_por_fase)
	for nome in eventos:
		listas[nome] = eventos[nome]
	for nome in ["plataformas", "inimigos", "itens", "penas", "dracmas", "espinhos", "ventos", "rajadas"]:
		listas[nome].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["y"] < b["y"])
	var baus: Array[Dictionary] = []
	while baus.size() < Ajustes.BAUS_EM_CRETA and not lugares_de_bau.is_empty():
		baus.append(lugares_de_bau.pop_at(sorteio.randi_range(0, lugares_de_bau.size() - 1)))
	baus.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["y"] < b["y"])
	baus.append_array(listas["baus_de_evento"])
	listas.erase("baus_de_evento")
	var resultado := listas.duplicate()
	resultado.merge({"sequencia": sequencia, "baus": baus, "altura": base})
	return resultado


## Os eventos da partida (Eventos.sortear) na entrada dos pedaços sorteados, por lista.
static func _eventos(sorteio: RandomNumberGenerator, pedacos_por_fase: int) -> Dictionary:
	var listas := {"altares": [] as Array[Dictionary], "lojas": [] as Array[Dictionary], "baus_de_evento": [] as Array[Dictionary],
		"ventanias": [] as Array[Dictionary], "tempestades": [] as Array[Dictionary]}
	for evento in Eventos.sortear(sorteio, pedacos_por_fase):
		var y: float = (evento["fase"] * pedacos_por_fase + evento["pedaco"]) * Pedacos.ALTURA
		var fase: int = evento["fase"]
		match evento["tipo"]:
			"altar":
				listas["altares"].append({"x": 0.0, "y": y, "fase": fase})
			"loja":
				listas["lojas"].append({"x": 0.0, "y": y, "fase": fase})
			"bau":
				listas["baus_de_evento"].append({"x": 0.0, "y": y, "fase": fase})
			"ventania":
				listas["ventanias"].append({"y": y, "lado": -1.0 if sorteio.randf() < 0.5 else 1.0, "fase": fase})
			"tempestade":
				listas["tempestades"].append({"y": y, "altura": Pedacos.ALTURA, "fase": fase})
	for nome in listas:
		listas[nome].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["y"] < b["y"])
	return listas


## Põe nas listas o que um pedaço sorteado traz, já espelhado (`lado`) e na altura (`base`).
static func _por_pedaco(sorteio: RandomNumberGenerator, pedaco: Dictionary, fase: int, base: float,
		lado: float, metade: float, listas: Dictionary) -> void:
	var desenho: Array = pedaco["plataformas"]
	for k in desenho.size():
		var p: Array = desenho[k]
		var largura: float = 3.0 if k == 0 else Ajustes.LARGURA_DAS_PLATAFORMAS_POR_FASE[fase]
		listas["plataformas"].append({"tipo": p[0], "x": p[1] * lado, "y": base + p[2], "fase": fase, "largura": largura})
	# Inimigos: lugares do pedaço, sorteados sem repetir, na quantidade da fase.
	var lugares := []
	for indice in pedaco.get("guardas", []):
		lugares.append(["chao", desenho[indice][1], desenho[indice][2]])
	for lugar in pedaco.get("torres", []):
		lugares.append(["torre", lugar[0], lugar[1]])
	for lugar in pedaco.get("voos", []):
		lugares.append(["voo", lugar[0], lugar[1]])
	var faixa: Array = Ajustes.INIMIGOS_POR_PEDACO[fase]
	var quantos := mini(sorteio.randi_range(faixa[0], faixa[1]), lugares.size())
	var guardas_no_chao := []
	for n in quantos:
		var lugar: Array = lugares.pop_at(sorteio.randi_range(0, lugares.size() - 1))
		var y: float = base + lugar[2]
		if lugar[0] == "chao":
			guardas_no_chao.append(lugar)
		listas["inimigos"].append({"tipo": _tipo_do_lugar(sorteio, lugar[0], fase, y >= metade),
			"x": lugar[1] * lado, "y": y, "fase": fase,
			"elite": sorteio.randf() < TiposDeInimigo.chance_de_elite(fase)})
	if pedaco.has("reliquia"):
		var id: String = Reliquias.TODAS[fase - 1]
		listas["reliquias"].append({"id": id, "x": pedaco["reliquia"][0] * lado, "y": base + pedaco["reliquia"][1], "fase": fase,
			"desafio": [base + pedaco["desafio"][0], base + pedaco["desafio"][1]] if pedaco.has("desafio") else []})
		for p in pedaco.get("lateral", []):
			listas["plataformas"].append({"tipo": p[0], "x": p[1] * lado, "y": base + p[2], "fase": fase,
				"largura": Ajustes.LARGURA_DAS_PLATAFORMAS_POR_FASE[fase], "lateral": true})
	var lugares_de_poder: Array = pedaco["itens"]
	# G-026: com 2 ou 3 lugares, a partida sorteia um (às vezes nenhum); com um só (Creta), ele fica.
	if lugares_de_poder.size() == 1 or (not lugares_de_poder.is_empty() and sorteio.randf() < Ajustes.CHANCE_DE_PODER_NO_PEDACO):
		var item: Array = lugares_de_poder[sorteio.randi_range(0, lugares_de_poder.size() - 1)]
		listas["itens"].append({"x": item[0] * lado, "y": base + item[1], "fase": fase})
	for indice in pedaco.get("colunas", []):
		listas["colunas"].append({"x": desenho[indice][1] * lado, "y": base + desenho[indice][2], "fase": fase})
	for lugar in pedaco.get("penas", []):
		if sorteio.randf() < Ajustes.CHANCE_DE_PENA_SOLTA:
			listas["penas"].append({"x": lugar[0] * lado, "y": base + lugar[1], "fase": fase})
	for espinho in pedaco.get("espinhos", []):
		listas["espinhos"].append({"x": espinho[0] * lado, "y": base + espinho[1], "largura": espinho[2], "fase": fase})
	var arriscados := _lugares_arriscados(sorteio, pedaco, guardas_no_chao)
	for n in mini(Ajustes.DRACMAS_SOLTAS_POR_PEDACO, arriscados.size()):
		var lugar: Array = arriscados.pop_at(sorteio.randi_range(0, arriscados.size() - 1))
		listas["dracmas"].append({"x": lugar[0] * lado, "y": base + lugar[1] + Ajustes.ALTURA_DA_DRACMA_SOLTA, "fase": fase})
	for vento in pedaco.get("ventos", []):
		listas["ventos"].append({"x": vento[0] * lado, "y": base + vento[1], "altura": vento[2], "fase": fase})
	for rajada in pedaco.get("rajadas", []):
		listas["rajadas"].append({"y": base + rajada[0], "altura": rajada[1], "lado": -1.0 if sorteio.randf() < 0.5 else 1.0, "fase": fase})


## Onde a dracma tem risco (G-029), [x, y] no pedaço: ao lado de um guarda que ficou no pedaço, sobre
## os espinhos e em cima das plataformas que somem. O caminho nunca depende delas.
static func _lugares_arriscados(sorteio: RandomNumberGenerator, pedaco: Dictionary, guardas_no_chao: Array) -> Array:
	var lista := []
	for guarda in guardas_no_chao:
		lista.append([guarda[1] + Ajustes.LADO_DA_DRACMA_SOLTA * (1.0 if sorteio.randf() < 0.5 else -1.0), guarda[2]])
	for espinho in pedaco.get("espinhos", []):
		lista.append([espinho[0], espinho[1]])
	for p in pedaco["plataformas"]:
		if p[0] in ["instavel", "desmoronavel", "nuvem"]:
			lista.append([p[1], p[2]])
	return lista


## O inimigo de um lugar (G-028, tabela de REWORK.md): no chão, guarda (em Creta, com escudo na
## segunda metade; na Cidade, com escudo por sorteio); na torre, guarda em torre; no ar, harpia na
## Subida, grifo nas Nuvens, espírito de fogo ou fênix no Céu.
static func _tipo_do_lugar(sorteio: RandomNumberGenerator, lugar: String, fase: int, segunda_metade: bool) -> String:
	match lugar:
		"chao":
			if fase == 0:
				return "guarda_com_escudo" if segunda_metade else "guarda"
			return "guarda_com_escudo" if sorteio.randf() < Ajustes.CHANCE_DE_ESCUDO_NA_CIDADE else "guarda"
		"torre":
			return "guarda_em_torre"
	match fase:
		2:
			return "harpia"
		3:
			return "grifo"
	return "fenix" if sorteio.randf() < Ajustes.CHANCE_DE_FENIX else "espirito_de_fogo"


## Um índice de 0 a quantos - 1, diferente de `anterior`.
static func _sortear_sem_repetir(sorteio: RandomNumberGenerator, quantos: int, anterior: int) -> int:
	if anterior < 0:
		return sorteio.randi_range(0, quantos - 1)
	var indice := sorteio.randi_range(0, quantos - 2)
	return indice + 1 if indice >= anterior else indice
