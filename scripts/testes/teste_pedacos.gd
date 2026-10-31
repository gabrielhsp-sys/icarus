extends CasoDeTeste
## Os pedaços desenhados à mão (scripts/logica/pedacos.gd), com a física do jogo (Ajustes).

const TIPOS := ["fixa", "movel", "instavel", "pula_pula"]  ## as plataformas que existem
const ENTRADA := {"tipo": "fixa", "x": 0.0, "y": 0.0}

var alcance := Alcance.do_jogo()


func _plataformas(pedaco: Dictionary) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for p in pedaco["plataformas"]:
		lista.append({"tipo": p[0], "x": float(p[1]), "y": float(p[2])})
	return lista


func teste_toda_plataforma_de_todo_pedaco_e_alcancavel_da_anterior() -> void:
	for fase in Pedacos.FASES.size():
		for pedaco in Pedacos.FASES[fase]:
			var cadeia := _plataformas(pedaco)
			cadeia.append({"tipo": "fixa", "x": 0.0, "y": Pedacos.ALTURA})  # a entrada do próximo
			for i in range(1, cadeia.size()):
				verdadeiro(alcance.alcanca(cadeia[i - 1], cadeia[i]),
					"fase %d, %s: %s → %s" % [fase, pedaco["nome"], cadeia[i - 1], cadeia[i]])


func teste_plataformas_nao_ficam_coladas() -> void:
	# Perto na altura (menos de 2,2 m: Ícaro tem 1,6 m e a plataforma 0,4 m), longe para o lado:
	# pelo menos 1,5 m entre as bordas, contando o vaivém da móvel.
	for fase in Pedacos.FASES.size():
		for pedaco in Pedacos.FASES[fase]:
			var lista := _plataformas(pedaco)
			lista.append({"tipo": "fixa", "x": 0.0, "y": Pedacos.ALTURA})
			for i in lista.size():
				for j in range(i + 1, lista.size()):
					var a := lista[i]
					var b := lista[j]
					if absf(b["y"] - a["y"]) >= 2.2 - 0.001:
						continue
					var folga := 3.0 + 1.5 + _vaivem(a) + _vaivem(b)
					verdadeiro(absf(b["x"] - a["x"]) >= folga, "fase %d, %s: %s e %s coladas" % [fase, pedaco["nome"], a, b])


func teste_plataformas_dentro_das_bordas_e_espaco_para_o_proximo_pedaco() -> void:
	var limite := Ajustes.LIMITE_LATERAL - Ajustes.MARGEM_DAS_PLATAFORMAS_NA_BORDA
	for fase in Pedacos.FASES.size():
		for pedaco in Pedacos.FASES[fase]:
			for p in _plataformas(pedaco):
				verdadeiro(absf(p["x"]) + _vaivem(p) <= limite, "fase %d, %s: %s fora da borda" % [fase, pedaco["nome"], p])
				verdadeiro(p["y"] <= Pedacos.ALTURA - 2.2 + 0.001, "fase %d, %s: %s colada no próximo pedaço" % [fase, pedaco["nome"], p])


func teste_cada_fase_tem_de_4_a_6_pedacos_que_comecam_na_entrada() -> void:
	igual(Pedacos.FASES.size(), 5, "5 fases")
	for fase in Pedacos.FASES.size():
		var quantos: int = Pedacos.FASES[fase].size()
		verdadeiro(quantos >= 4 and quantos <= 6, "fase %d com %d pedaços" % [fase, quantos])
		for pedaco in Pedacos.FASES[fase]:
			igual(_plataformas(pedaco)[0], ENTRADA, "fase %d, %s: entrada" % [fase, pedaco["nome"]])
			for p in _plataformas(pedaco):
				verdadeiro(p["tipo"] in TIPOS, "fase %d, %s: tipo %s" % [fase, pedaco["nome"], p["tipo"]])


func _vaivem(p: Dictionary) -> float:
	return Ajustes.AMPLITUDE_DA_PLATAFORMA_MOVEL if p["tipo"] == "movel" else 0.0


func teste_depois_de_uma_instavel_a_proxima_nao_e_movel() -> void:
	# A instável quebra logo depois de pisada: dela não dá para esperar a móvel chegar.
	for fase in Pedacos.FASES.size():
		for pedaco in Pedacos.FASES[fase]:
			var lista := _plataformas(pedaco)
			for i in range(1, lista.size()):
				verdadeiro(not (lista[i - 1]["tipo"] == "instavel" and lista[i]["tipo"] == "movel"),
					"fase %d, %s: %s → %s" % [fase, pedaco["nome"], lista[i - 1], lista[i]])


func teste_a_largura_da_regra_e_a_das_plataformas() -> void:
	for cena in ["fixa", "movel", "instavel", "pula_pula"]:
		var plataforma: Node = load("res://scenes/plataformas/plataforma_%s.tscn" % cena).instantiate()
		var forma := (plataforma.get_node("Colisao") as CollisionShape3D).shape as BoxShape3D
		quase_igual(forma.size.x, 2.0 * Alcance.MEIA_LARGURA, "largura da plataforma %s" % cena)
		plataforma.free()
