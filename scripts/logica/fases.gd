class_name Fases
extends RefCounted
## Monta as 5 fases de uma partida (docs/REWORK.md): cada fase sorteia uma sequência dos seus
## pedaços (Pedacos.FASES), sem repetir o mesmo pedaço duas vezes seguidas, e cada pedaço pode
## sair espelhado (x → -x). Quem chama passa o gerador de números, para o teste poder fixar a
## semente.


## Devolve:
##   "sequencia": [[nomes dos pedaços da fase 0], ...]
##   "plataformas": [{"tipo", "x", "y", "fase"}, ...], de baixo para cima; a última é a entrada
##                  do pedaço seguinte ao último, no céu
##   "inimigos", "itens": [{"x", "y", "fase"}, ...]; cada lugar de inimigo do pedaço recebe um
##                  inimigo com a chance da fase (Ajustes.CHANCE_DE_INIMIGO_POR_FASE)
##   "penas": [{"x", "y", "fase"}, ...]; cada lugar de pena solta recebe uma pena com
##                  Ajustes.CHANCE_DE_PENA_SOLTA
##   "colunas": [{"x", "y", "fase"}, ...]: x e y do topo da plataforma onde a coluna fica (o
##                  gerador põe a coluna na ponta do lado do Sol)
##   "baus": [{"x", "y", "fase"}, ...]: Ajustes.BAUS_EM_CRETA baús, em pedaços diferentes de
##                  Creta, sorteados entre os lugares de baú dos pedaços
##   "altares": [{"x", "y", "fase"}]: um altar de bênçãos na entrada do pedaço do meio de Creta
##   "guardas": [{"x", "y", "fase", "escudo"}, ...]: guardas de Minos no topo de plataformas; cada
##                  lugar recebe um guarda com Ajustes.CHANCE_DE_GUARDA; na segunda metade da fase,
##                  com escudo (G-027)
##   "altura": altura do céu
static func montar(sorteio: RandomNumberGenerator, pedacos_por_fase: int) -> Dictionary:
	var sequencia := []
	var plataformas: Array[Dictionary] = []
	var inimigos: Array[Dictionary] = []
	var itens: Array[Dictionary] = []
	var penas: Array[Dictionary] = []
	var colunas: Array[Dictionary] = []
	var lugares_de_bau: Array[Dictionary] = []
	var guardas: Array[Dictionary] = []
	var base := 0.0
	for fase in Pedacos.FASES.size():
		var nomes := []
		var anterior := -1
		for i in pedacos_por_fase:
			var escolhido := _sortear_sem_repetir(sorteio, Pedacos.FASES[fase].size(), anterior)
			anterior = escolhido
			var pedaco: Dictionary = Pedacos.FASES[fase][escolhido]
			nomes.append(pedaco["nome"])
			var lado := -1.0 if sorteio.randf() < Ajustes.CHANCE_DE_ESPELHAR_O_PEDACO else 1.0
			for p in pedaco["plataformas"]:
				plataformas.append({"tipo": p[0], "x": p[1] * lado, "y": base + p[2], "fase": fase})
			for lugar in pedaco["inimigos"]:
				if sorteio.randf() < Ajustes.CHANCE_DE_INIMIGO_POR_FASE[fase]:
					inimigos.append({"x": lugar[0] * lado, "y": base + lugar[1], "fase": fase})
			for lugar in pedaco["itens"]:
				itens.append({"x": lugar[0] * lado, "y": base + lugar[1], "fase": fase})
			if fase == 0 and pedaco.has("bau"):
				var do_bau: Array = pedaco["plataformas"][pedaco["bau"]]
				lugares_de_bau.append({"x": do_bau[1] * lado, "y": base + do_bau[2], "fase": fase})
			for indice in pedaco.get("guardas", []):
				if sorteio.randf() < Ajustes.CHANCE_DE_GUARDA:
					var do_guarda: Array = pedaco["plataformas"][indice]
					var y_do_guarda: float = base + do_guarda[2]
					# G-027: na segunda metade de Creta, guardas com escudo.
					var metade := (fase + 0.5) * pedacos_por_fase * Pedacos.ALTURA
					guardas.append({"x": do_guarda[1] * lado, "y": y_do_guarda, "fase": fase, "escudo": y_do_guarda >= metade})
			for indice in pedaco.get("colunas", []):
				var embaixo: Array = pedaco["plataformas"][indice]
				colunas.append({"x": embaixo[1] * lado, "y": base + embaixo[2], "fase": fase})
			for lugar in pedaco.get("penas", []):
				if sorteio.randf() < Ajustes.CHANCE_DE_PENA_SOLTA:
					penas.append({"x": lugar[0] * lado, "y": base + lugar[1], "fase": fase})
			base += Pedacos.ALTURA
		sequencia.append(nomes)
	plataformas.append({"tipo": "fixa", "x": 0.0, "y": base, "fase": Pedacos.FASES.size() - 1})
	var baus: Array[Dictionary] = []
	while baus.size() < Ajustes.BAUS_EM_CRETA and not lugares_de_bau.is_empty():
		baus.append(lugares_de_bau.pop_at(sorteio.randi_range(0, lugares_de_bau.size() - 1)))
	baus.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["y"] < b["y"])
	return {"sequencia": sequencia, "plataformas": plataformas, "inimigos": inimigos, "itens": itens,
		"penas": penas, "colunas": colunas, "baus": baus, "guardas": guardas,
		"altares": [{"x": 0.0, "y": floorf(pedacos_por_fase / 2.0) * Pedacos.ALTURA, "fase": 0}], "altura": base}


## Um índice de 0 a quantos - 1, diferente de `anterior`.
static func _sortear_sem_repetir(sorteio: RandomNumberGenerator, quantos: int, anterior: int) -> int:
	if anterior < 0:
		return sorteio.randi_range(0, quantos - 1)
	var indice := sorteio.randi_range(0, quantos - 2)
	return indice + 1 if indice >= anterior else indice
