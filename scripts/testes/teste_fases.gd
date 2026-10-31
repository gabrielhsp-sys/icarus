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
			for pedaco in Pedacos.FASES[fase]:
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
	for lista in ["plataformas", "inimigos", "itens", "penas"]:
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


func teste_colunas_de_creta_ficam_em_cima_de_plataformas_de_creta() -> void:
	var fases := _montar(17)
	var topos := {}
	for p in fases["plataformas"]:
		topos[Vector2(snappedf(p["x"], 0.01), snappedf(p["y"], 0.01))] = p
	verdadeiro(not fases["colunas"].is_empty(), "há colunas")
	for coluna in fases["colunas"]:
		igual(coluna["fase"], 0, "coluna em Creta")
		verdadeiro(topos.has(Vector2(snappedf(coluna["x"], 0.01), snappedf(coluna["y"], 0.01))), "coluna %s em cima de uma plataforma" % coluna)


func teste_creta_tem_dois_baus_em_pedacos_diferentes_em_cima_de_plataformas() -> void:
	for semente in 20:
		var fases := _montar(semente)
		var topos := {}
		for p in fases["plataformas"]:
			topos[Vector2(snappedf(p["x"], 0.01), snappedf(p["y"], 0.01))] = true
		var baus: Array = fases["baus"]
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
	var altares: Array = _montar(21)["altares"]
	igual(altares.size(), 1, "um altar")
	igual(altares[0], {"x": 0.0, "y": 120.0, "fase": 0}, "na entrada do 5º pedaço de Creta")


func teste_creta_tem_guardas_em_cima_de_plataformas_e_nao_tem_o_inimigo_generico() -> void:
	var guardas := 0
	for semente in 20:
		var fases := _montar(semente)
		var topos := {}
		for p in fases["plataformas"]:
			topos[Vector2(snappedf(p["x"], 0.01), snappedf(p["y"], 0.01))] = true
		for guarda in fases["guardas"]:
			igual(guarda["fase"], 0, "guarda em Creta")
			verdadeiro(topos.has(Vector2(snappedf(guarda["x"], 0.01), snappedf(guarda["y"], 0.01))), "guarda %s numa plataforma" % guarda)
			guardas += 1
		for inimigo in fases["inimigos"]:
			verdadeiro(inimigo["fase"] > 0, "inimigo genérico fora de Creta: %s" % inimigo)
	verdadeiro(guardas >= 20, "%d guardas em 20 partidas" % guardas)


func teste_os_guardas_da_segunda_metade_de_creta_tem_escudo() -> void:
	# 9 pedaços de 30 m: Creta vai de 0 a 270 m; a segunda metade começa em 135 m.
	var com_escudo := 0
	var sem_escudo := 0
	for semente in 20:
		for guarda in _montar(semente)["guardas"]:
			igual(guarda["escudo"], guarda["y"] >= 135.0, "guarda em %.1f m" % guarda["y"])
			if guarda["escudo"]:
				com_escudo += 1
			else:
				sem_escudo += 1
	verdadeiro(com_escudo > 0 and sem_escudo > 0, "%d com escudo e %d sem, em 20 partidas" % [com_escudo, sem_escudo])
