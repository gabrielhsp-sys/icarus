extends CasoDeTeste
## Montagem das fases de uma partida: cada fase sorteia uma sequência dos seus pedaços.


func _montar(semente: int) -> Dictionary:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = semente
	return Fases.montar(sorteio, 9)


func teste_mesma_semente_monta_as_mesmas_fases_e_outra_muda_a_ordem() -> void:
	igual(_montar(7)["sequencia"], _montar(7)["sequencia"], "semente 7 duas vezes")
	verdadeiro(_montar(7)["sequencia"] != _montar(8)["sequencia"], "sementes 7 e 8")


func teste_cada_fase_usa_so_os_seus_pedacos_sem_repetir_em_seguida() -> void:
	for semente in 20:
		var sequencia: Array = _montar(semente)["sequencia"]
		igual(sequencia.size(), 5, "5 fases")
		for fase in 5:
			var da_fase := []
			for pedaco in Pedacos.FASES[fase]:
				da_fase.append(pedaco["nome"])
			if Pedacos.RELIQUIAS.has(fase):
				da_fase.append(Pedacos.RELIQUIAS[fase]["nome"])   # G-028: o pedaço da relíquia
			igual(sequencia[fase].size(), 9, "9 pedaços na fase %d" % fase)
			for i in sequencia[fase].size():
				verdadeiro(sequencia[fase][i] in da_fase, "fase %d: %s" % [fase, sequencia[fase][i]])
				if i > 0:
					verdadeiro(sequencia[fase][i] != sequencia[fase][i - 1], "semente %d, fase %d: %s repetido" % [semente, fase, sequencia[fase][i]])


func teste_plataformas_de_cada_fase_na_sua_altura_e_a_ultima_no_ceu() -> void:
	# 9 pedaços de 30 m por fase: 270 m por fase, 1350 m até o céu
	var fases := _montar(3)
	var plataformas: Array = fases["plataformas"]
	quase_igual(fases["altura"], 1350.0, "altura do céu")
	for p in plataformas:
		verdadeiro(p["y"] >= p["fase"] * 270.0 and p["y"] <= (p["fase"] + 1) * 270.0, "plataforma %s na altura da fase" % p)
	var ultima: Dictionary = plataformas[-1]
	quase_igual(ultima["y"], 1350.0, "a última plataforma fica no céu")
	quase_igual(ultima["x"], 0.0, "no centro")
	igual(plataformas[0]["y"], 0.0, "a primeira é a entrada do primeiro pedaço")


func teste_pedaco_espelhado_ou_nao_mantem_as_plataformas() -> void:
	# A primeira plataforma depois da entrada, em cada pedaço, aparece com x ou -x do desenho.
	var fases := _montar(5)
	var por_altura := {}
	for p in fases["plataformas"]:
		por_altura[snappedf(p["y"], 0.01)] = p
	var base := 0.0
	for fase in 5:
		for nome in fases["sequencia"][fase]:
			var desenho: Dictionary
			for pedaco in Pedacos.FASES[fase] + ([Pedacos.RELIQUIAS[fase]] if Pedacos.RELIQUIAS.has(fase) else []):
				if pedaco["nome"] == nome:
					desenho = pedaco
			var segunda: Array = desenho["plataformas"][1]
			var achada: Dictionary = por_altura.get(snappedf(base + segunda[2], 0.01), {})
			verdadeiro(not achada.is_empty() and absf(absf(achada["x"]) - absf(segunda[1])) < 0.001,
				"%s: %s em %.2f" % [nome, segunda, base + segunda[2]])
			base += Pedacos.ALTURA


func teste_menos_inimigos_nas_fases_baixas() -> void:
	var por_fase := [0.0, 0.0, 0.0, 0.0, 0.0]
	for semente in 40:
		for inimigo in _montar(semente)["inimigos"]:
			por_fase[inimigo["fase"]] += 1.0 / 40.0
	for fase in range(1, 5):
		verdadeiro(por_fase[fase - 1] < por_fase[fase], "fase %d (%.1f) com menos que a fase %d (%.1f)" % [fase - 1, por_fase[fase - 1], fase, por_fase[fase]])


func teste_inimigos_e_itens_ficam_na_altura_da_sua_fase() -> void:
	var fases := _montar(11)
	verdadeiro(not fases["itens"].is_empty(), "há itens")
	for lista in ["inimigos", "itens"]:
		for coisa in fases[lista]:
			verdadeiro(coisa["y"] >= coisa["fase"] * 270.0 and coisa["y"] <= (coisa["fase"] + 1) * 270.0, "%s %s" % [lista, coisa])


func teste_cada_lista_sai_de_baixo_para_cima() -> void:
	# O gerador cria na ordem das listas e para no primeiro item acima da tela.
	var fases := _montar(13)
	for lista in ["plataformas", "inimigos", "itens", "penas", "espinhos", "ventos", "rajadas"]:
		for i in range(1, fases[lista].size()):
			verdadeiro(fases[lista][i]["y"] >= fases[lista][i - 1]["y"], "%s em ordem no item %d" % [lista, i])


func teste_creta_tem_penas_soltas_na_altura_da_fase() -> void:
	var em_creta := 0
	for semente in 10:
		for pena in _montar(semente)["penas"]:
			verdadeiro(pena["y"] >= pena["fase"] * 270.0 and pena["y"] <= (pena["fase"] + 1) * 270.0, "pena %s" % pena)
			if pena["fase"] == 0:
				em_creta += 1
	verdadeiro(em_creta > 10, "%d penas soltas em Creta em 10 partidas" % em_creta)


func teste_colunas_ficam_em_cima_de_plataformas_so_em_creta_e_na_cidade() -> void:
	# Colunas gregas só em Creta e na Cidade (até G-029 eram "sombra lá embaixo"; desde G-030, cenário e cobertura).
	var fases := _montar(17)
	var topos := {}
	for p in fases["plataformas"]:
		topos[Vector2(snappedf(p["x"], 0.01), snappedf(p["y"], 0.01))] = p
	verdadeiro(not fases["colunas"].is_empty(), "há colunas")
	for coluna in fases["colunas"]:
		verdadeiro(coluna["fase"] <= 1, "coluna em Creta ou na Cidade: %s" % coluna)
		verdadeiro(topos.has(Vector2(snappedf(coluna["x"], 0.01), snappedf(coluna["y"], 0.01))), "coluna %s em cima de uma plataforma" % coluna)


func teste_creta_tem_dois_baus_em_pedacos_diferentes_em_cima_de_plataformas() -> void:
	for semente in 20:
		var fases := _montar(semente)
		var topos := {}
		for p in fases["plataformas"]:
			topos[Vector2(snappedf(p["x"], 0.01), snappedf(p["y"], 0.01))] = true
		var baus: Array = fases["baus"].filter(func(b: Dictionary) -> bool: return b["fase"] == 0)   # G-028: há baús de evento nas outras
		igual(baus.size(), Ajustes.BAUS_EM_CRETA, "semente %d: baús" % semente)
		var pedacos := {}
		for bau in baus:
			igual(bau["fase"], 0, "baú em Creta")
			verdadeiro(topos.has(Vector2(snappedf(bau["x"], 0.01), snappedf(bau["y"], 0.01))), "baú %s numa plataforma" % bau)
			pedacos[floori(bau["y"] / Pedacos.ALTURA)] = true
		igual(pedacos.size(), baus.size(), "semente %d: um baú por pedaço" % semente)
		for i in range(1, baus.size()):
			verdadeiro(baus[i]["y"] >= baus[i - 1]["y"], "baús de baixo para cima")


func teste_um_altar_no_meio_de_creta_na_entrada_de_um_pedaco() -> void:
	# 9 pedaços: o do meio é o 5º (índice 4), que começa em 4 × 30 = 120 m, na entrada (0; 120).
	var altares: Array = _montar(21)["altares"].filter(func(a: Dictionary) -> bool: return a["fase"] == 0)
	igual(altares.size(), 1, "um altar em Creta")
	igual(altares[0], {"x": 0.0, "y": 120.0, "fase": 0}, "na entrada do 5º pedaço de Creta")


func _guardas(fases: Dictionary) -> Array:
	return fases["inimigos"].filter(func(i: Dictionary) -> bool: return i["tipo"] in ["guarda", "guarda_com_escudo"])


func teste_guardas_ficam_em_cima_de_plataformas_e_o_inimigo_generico_saiu() -> void:
	var guardas := 0
	for semente in 20:
		var fases := _montar(semente)
		var topos := {}
		for p in fases["plataformas"]:
			topos[Vector2(snappedf(p["x"], 0.01), snappedf(p["y"], 0.01))] = true
		for guarda in _guardas(fases):
			verdadeiro(guarda["fase"] <= 1, "guarda em Creta ou na Cidade: %s" % guarda)
			verdadeiro(topos.has(Vector2(snappedf(guarda["x"], 0.01), snappedf(guarda["y"], 0.01))), "guarda %s numa plataforma" % guarda)
			guardas += 1
		for inimigo in fases["inimigos"]:
			verdadeiro(inimigo["tipo"] != "", "todo inimigo tem tipo: %s" % inimigo)
	verdadeiro(guardas >= 20 * 9, "%d guardas em 20 partidas" % guardas)


func teste_os_guardas_da_segunda_metade_de_creta_tem_escudo() -> void:
	# 9 pedaços de 30 m: Creta vai de 0 a 270 m; a segunda metade começa em 135 m.
	var com_escudo := 0
	var sem_escudo := 0
	for semente in 20:
		for guarda in _guardas(_montar(semente)):
			if guarda["fase"] != 0:
				continue
			igual(guarda["tipo"] == "guarda_com_escudo", guarda["y"] >= 135.0, "guarda em %.1f m" % guarda["y"])
			if guarda["tipo"] == "guarda_com_escudo":
				com_escudo += 1
			else:
				sem_escudo += 1
	verdadeiro(com_escudo > 0 and sem_escudo > 0, "%d com escudo e %d sem, em 20 partidas" % [com_escudo, sem_escudo])


## G-028, a tabela de REWORK.md: inimigos por pedaço e quais em cada fase.
const POR_PEDACO := [[1, 2], [2, 2], [2, 3], [3, 3], [3, 4]]
const DA_FASE := [
	["guarda", "guarda_com_escudo"],
	["guarda", "guarda_com_escudo", "guarda_em_torre"],
	["harpia"],
	["grifo"],
	["espirito_de_fogo", "fenix"],
]


func teste_cada_pedaco_tem_os_inimigos_da_tabela() -> void:
	for semente in 20:
		var fases := _montar(semente)
		var por_pedaco := {}
		for inimigo in fases["inimigos"]:
			var pedaco := floori(inimigo["y"] / Pedacos.ALTURA)
			por_pedaco[pedaco] = por_pedaco.get(pedaco, 0) + 1
		for pedaco in 5 * 9:
			var fase := pedaco / 9
			var quantos: int = por_pedaco.get(pedaco, 0)
			verdadeiro(quantos >= POR_PEDACO[fase][0] and quantos <= POR_PEDACO[fase][1],
				"semente %d, pedaço %d (fase %d): %d inimigos" % [semente, pedaco, fase, quantos])


func teste_cada_fase_so_tem_os_seus_inimigos_e_todos_aparecem() -> void:
	var vistos := {}
	for semente in 30:
		for inimigo in _montar(semente)["inimigos"]:
			verdadeiro(inimigo["tipo"] in DA_FASE[inimigo["fase"]], "fase %d: %s" % [inimigo["fase"], inimigo["tipo"]])
			vistos[inimigo["tipo"]] = true
	for fase in DA_FASE:
		for tipo in fase:
			verdadeiro(vistos.has(tipo), "%s aparece" % tipo)


func teste_a_elite_so_aparece_a_partir_da_cidade() -> void:
	var elites := 0
	for semente in 30:
		for inimigo in _montar(semente)["inimigos"]:
			if inimigo["elite"]:
				elites += 1
				verdadeiro(inimigo["fase"] >= 1, "elite na fase %d" % inimigo["fase"])
	verdadeiro(elites > 0, "%d elites em 30 partidas" % elites)


func teste_as_plataformas_ficam_menores_subindo_e_a_entrada_tem_a_largura_cheia() -> void:
	var fases := _montar(4)
	var menor_por_fase := [INF, INF, INF, INF, INF]
	for p in fases["plataformas"]:
		menor_por_fase[p["fase"]] = minf(menor_por_fase[p["fase"]], p["largura"])
		if is_zero_approx(fmod(p["y"], Pedacos.ALTURA)):
			quase_igual(p["largura"], 3.0, "entrada em %.1f m com a largura cheia" % p["y"])
	for fase in range(1, 5):
		verdadeiro(menor_por_fase[fase] < menor_por_fase[fase - 1], "fase %d (%.1f m) menor que a %d (%.1f m)" % [fase, menor_por_fase[fase], fase - 1, menor_por_fase[fase - 1]])


func teste_no_maximo_um_poder_temporario_por_pedaco() -> void:
	# G-026: cada pedaço tem 2 ou 3 lugares de poder; a partida sorteia um (às vezes nenhum).
	var total := 0
	for semente in 20:
		var por_pedaco := {}
		for item in _montar(semente)["itens"]:
			var pedaco := floori(item["y"] / Pedacos.ALTURA)
			por_pedaco[pedaco] = por_pedaco.get(pedaco, 0) + 1
			total += 1
		for pedaco in por_pedaco:
			verdadeiro(por_pedaco[pedaco] <= 1, "semente %d, pedaço %d: %d poderes" % [semente, pedaco, por_pedaco[pedaco]])
	verdadeiro(total > 20 * 9, "%d poderes em 20 partidas" % total)


func teste_obstaculos_das_fases_altas_ficam_na_sua_fase() -> void:
	var fases := _montar(9)
	for lista_e_fase in [["espinhos", 1], ["ventos", 2], ["rajadas", 3]]:
		var lista: Array = fases[lista_e_fase[0]]
		verdadeiro(not lista.is_empty(), "há %s" % lista_e_fase[0])
		for coisa in lista:
			igual(coisa["fase"], lista_e_fase[1], "%s %s" % [lista_e_fase[0], coisa])


## G-029: dracmas também em lugares arriscados dos pedaços: perto de um guarda, sobre espinhos ou em
## cima de plataforma que some.
func teste_ha_dracmas_em_lugares_arriscados_em_toda_fase() -> void:
	for semente in 5:
		var fases := _montar(semente)
		var por_fase := {}
		for dracma: Dictionary in fases["dracmas"]:
			por_fase[dracma["fase"]] = por_fase.get(dracma["fase"], 0) + 1
			verdadeiro(_perto_de_um_risco(dracma, fases), "dracma %s" % dracma)
		for fase in Pedacos.FASES.size():
			verdadeiro(por_fase.get(fase, 0) > 0, "semente %d: dracmas na fase %d" % [semente, fase])


func _perto_de_um_risco(dracma: Dictionary, fases: Dictionary) -> bool:
	var perto := func(coisa: Dictionary, metros: float) -> bool:
		return Vector2(coisa["x"] - dracma["x"], coisa["y"] - dracma["y"]).length() <= metros
	for inimigo: Dictionary in fases["inimigos"]:
		if String(inimigo["tipo"]).begins_with("guarda") and perto.call(inimigo, 2.0):
			return true
	for espinho: Dictionary in fases["espinhos"]:
		if perto.call(espinho, 2.0):
			return true
	for plataforma: Dictionary in fases["plataformas"]:
		if plataforma["tipo"] in ["instavel", "desmoronavel", "nuvem"] and perto.call(plataforma, 2.0):
			return true
	return false


func teste_dracmas_saem_de_baixo_para_cima_e_na_quantidade_certa() -> void:
	var fases := _montar(3)
	var anterior := -1.0
	for dracma: Dictionary in fases["dracmas"]:
		verdadeiro(dracma["y"] >= anterior, "ordem")
		anterior = dracma["y"]
	verdadeiro(fases["dracmas"].size() <= 9 * Pedacos.FASES.size() * Ajustes.DRACMAS_SOLTAS_POR_PEDACO, "no máximo por pedaço")
