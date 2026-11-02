extends CasoDeTeste
## Os pedaços desenhados à mão (scripts/logica/pedacos.gd), com a física do jogo (Ajustes).

const TIPOS := ["fixa", "movel", "instavel", "pula_pula", "desmoronavel", "nuvem"]  ## as plataformas que existem
const SOMEM := ["instavel", "desmoronavel", "nuvem"]  ## depois destas, nada de móvel (não dá para esperar)
const ENTRADA := {"tipo": "fixa", "x": 0.0, "y": 0.0, "largura": 3.0}

var alcance := Alcance.do_jogo()


## As plataformas do pedaço na fase: a entrada com a largura cheia, as outras com a da fase.
func _plataformas(pedaco: Dictionary, fase := 0) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for p in pedaco["plataformas"]:
		var largura: float = 3.0 if lista.is_empty() else Ajustes.LARGURA_DAS_PLATAFORMAS_POR_FASE[fase]
		lista.append({"tipo": p[0], "x": float(p[1]), "y": float(p[2]), "largura": largura})
	return lista


func _com_a_proxima_entrada(pedaco: Dictionary, fase: int) -> Array[Dictionary]:
	var lista := _plataformas(pedaco, fase)
	lista.append({"tipo": "fixa", "x": 0.0, "y": Pedacos.ALTURA, "largura": 3.0})
	return lista


func teste_toda_plataforma_de_todo_pedaco_e_alcancavel_da_anterior() -> void:
	for par in _cada_pedaco():
		var fase: int = par[0]
		var pedaco: Dictionary = par[1]
		if true:
			var cadeia := _com_a_proxima_entrada(pedaco, fase)
			for i in range(1, cadeia.size()):
				verdadeiro(alcance.alcanca(cadeia[i - 1], cadeia[i]),
					"fase %d, %s: %s → %s" % [fase, pedaco["nome"], cadeia[i - 1], cadeia[i]])


func teste_plataformas_nao_ficam_coladas() -> void:
	# Perto na altura (menos de 2,2 m: Ícaro tem 1,6 m e a plataforma 0,4 m), longe para o lado:
	# pelo menos 1,5 m entre as bordas, contando o vaivém da móvel.
	for par in _cada_pedaco():
		var fase: int = par[0]
		var pedaco: Dictionary = par[1]
		if true:
			var lista := _com_a_proxima_entrada(pedaco, fase)
			for i in lista.size():
				for j in range(i + 1, lista.size()):
					var a := lista[i]
					var b := lista[j]
					if absf(b["y"] - a["y"]) >= 2.2 - 0.001:
						continue
					var folga: float = (a["largura"] + b["largura"]) / 2.0 + 1.5 + _vaivem(a) + _vaivem(b)
					verdadeiro(absf(b["x"] - a["x"]) >= folga, "fase %d, %s: %s e %s coladas" % [fase, pedaco["nome"], a, b])


func teste_plataformas_dentro_das_bordas_e_espaco_para_o_proximo_pedaco() -> void:
	var limite := Ajustes.LIMITE_LATERAL - Ajustes.MARGEM_DAS_PLATAFORMAS_NA_BORDA
	for par in _cada_pedaco():
		var fase: int = par[0]
		var pedaco: Dictionary = par[1]
		if true:
			for p in _plataformas(pedaco):
				verdadeiro(absf(p["x"]) + _vaivem(p) <= limite, "fase %d, %s: %s fora da borda" % [fase, pedaco["nome"], p])
				verdadeiro(p["y"] <= Pedacos.ALTURA - 2.2 + 0.001, "fase %d, %s: %s colada no próximo pedaço" % [fase, pedaco["nome"], p])


func teste_cada_fase_tem_de_5_a_6_pedacos_que_comecam_na_entrada() -> void:
	igual(Pedacos.FASES.size(), 5, "5 fases")
	for fase in Pedacos.FASES.size():
		var quantos: int = Pedacos.FASES[fase].size()
		verdadeiro(quantos >= 5 and quantos <= 6, "fase %d com %d pedaços (G-028: de 5 a 6)" % [fase, quantos])
		for pedaco in Pedacos.FASES[fase]:
			igual(_plataformas(pedaco)[0], ENTRADA, "fase %d, %s: entrada" % [fase, pedaco["nome"]])
			for p in _plataformas(pedaco):
				verdadeiro(p["tipo"] in TIPOS, "fase %d, %s: tipo %s" % [fase, pedaco["nome"], p["tipo"]])


## Todos os pedaços, [fase, pedaço]: os sorteados e os de relíquia (G-028).
func _cada_pedaco() -> Array:
	var lista := []
	for fase in Pedacos.FASES.size():
		for pedaco in Pedacos.FASES[fase]:
			lista.append([fase, pedaco])
	for fase in Pedacos.RELIQUIAS:
		lista.append([fase, Pedacos.RELIQUIAS[fase]])
	return lista


func _vaivem(p: Dictionary) -> float:
	return Ajustes.AMPLITUDE_DA_PLATAFORMA_MOVEL if p["tipo"] == "movel" else 0.0


func teste_depois_de_uma_que_some_a_proxima_nao_e_movel() -> void:
	# A instável quebra logo depois de pisada (e, desde G-028, a desmoronável e a nuvem também
	# somem): delas não dá para esperar a móvel chegar.
	for par in _cada_pedaco():
		var fase: int = par[0]
		var pedaco: Dictionary = par[1]
		if true:
			var lista := _plataformas(pedaco)
			for i in range(1, lista.size()):
				verdadeiro(not (lista[i - 1]["tipo"] in SOMEM and lista[i]["tipo"] == "movel"),
					"fase %d, %s: %s → %s" % [fase, pedaco["nome"], lista[i - 1], lista[i]])


func teste_os_lugares_de_inimigo_bastam_para_a_tabela_e_os_guardas_ficam_em_fixas() -> void:
	# G-028: o pedaço precisa de lugares para o máximo de inimigos da fase.
	for par in _cada_pedaco():
		var fase: int = par[0]
		var pedaco: Dictionary = par[1]
		if true:
			var lugares: int = pedaco.get("guardas", []).size() + pedaco.get("torres", []).size() + pedaco.get("voos", []).size()
			verdadeiro(lugares >= Ajustes.INIMIGOS_POR_PEDACO[fase][1], "fase %d, %s: %d lugares" % [fase, pedaco["nome"], lugares])
			for indice in pedaco.get("guardas", []):
				igual(pedaco["plataformas"][indice][0], "fixa", "fase %d, %s: guarda na plataforma %d" % [fase, pedaco["nome"], indice])


func teste_espinhos_ficam_longe_do_caminho() -> void:
	# Nenhum espinho colado numa plataforma, logo acima dela (atrapalha o pulo) ou entre duas
	# plataformas seguidas (no arco do salto): o caminho não obriga a encostar.
	for par in _cada_pedaco():
		var fase: int = par[0]
		var pedaco: Dictionary = par[1]
		if true:
			var cadeia := _com_a_proxima_entrada(pedaco, fase)
			for espinho in pedaco.get("espinhos", []):
				var x: float = espinho[0]
				var y: float = espinho[1]
				for p in cadeia:
					var perto_na_altura: bool = y - p["y"] > -2.2 and y - p["y"] < 3.6
					verdadeiro(not perto_na_altura or absf(x - p["x"]) >= (p["largura"] + espinho[2]) / 2.0 + 1.5 + _vaivem(p) - 0.001,
						"fase %d, %s: espinho %s perto de %s" % [fase, pedaco["nome"], espinho, p])
				for i in range(1, cadeia.size()):
					var a := cadeia[i - 1]
					var b := cadeia[i]
					var no_vao: bool = x >= minf(a["x"], b["x"]) and x <= maxf(a["x"], b["x"])
					var na_altura: bool = y >= minf(a["y"], b["y"]) - 1.0 and y <= maxf(a["y"], b["y"]) + 3.6
					verdadeiro(not (no_vao and na_altura), "fase %d, %s: espinho %s no salto %s → %s" % [fase, pedaco["nome"], espinho, a, b])


func teste_a_largura_da_regra_e_a_das_plataformas() -> void:
	for cena in ["fixa", "movel", "instavel", "pula_pula"]:
		var plataforma: Node = load("res://scenes/plataformas/plataforma_%s.tscn" % cena).instantiate()
		var forma := (plataforma.get_node("Colisao") as CollisionShape3D).shape as BoxShape3D
		quase_igual(forma.size.x, 2.0 * Alcance.MEIA_LARGURA, "largura da plataforma %s" % cena)
		plataforma.free()


func teste_o_caminho_lateral_da_reliquia_e_alcancavel_e_nao_cola_no_principal() -> void:
	for fase in Pedacos.RELIQUIAS:
		var pedaco: Dictionary = Pedacos.RELIQUIAS[fase]
		var largura: float = Ajustes.LARGURA_DAS_PLATAFORMAS_POR_FASE[fase]
		verdadeiro(pedaco.has("reliquia"), "fase %d: tem relíquia" % fase)
		if not pedaco.has("lateral"):
			verdadeiro(pedaco.has("desafio"), "fase %d: lateral ou desafio" % fase)
			continue
		var principal := _com_a_proxima_entrada(pedaco, fase)
		var cadeia: Array[Dictionary] = [principal[pedaco["lateral_de"]]]
		for p in pedaco["lateral"]:
			cadeia.append({"tipo": p[0], "x": float(p[1]), "y": float(p[2]), "largura": largura})
		for i in range(1, cadeia.size()):
			verdadeiro(alcance.alcanca(cadeia[i - 1], cadeia[i]), "fase %d, lateral: %s → %s" % [fase, cadeia[i - 1], cadeia[i]])
			for p in principal:
				var perto: bool = absf(cadeia[i]["y"] - p["y"]) < 2.2 - 0.001
				verdadeiro(not perto or absf(cadeia[i]["x"] - p["x"]) >= (p["largura"] + largura) / 2.0 + 1.5 + _vaivem(p) + _vaivem(cadeia[i]),
					"fase %d: lateral %s colada em %s" % [fase, cadeia[i], p])
		var ultima: Dictionary = cadeia[-1]
		verdadeiro(absf(pedaco["reliquia"][0] - ultima["x"]) < 0.01 and pedaco["reliquia"][1] > ultima["y"], "fase %d: relíquia em cima da última lateral" % fase)


## Fração de plataformas que não são fixas (móvel, instável, desmoronável, nuvem) e o vão vertical
## médio entre plataformas seguidas (sem contar o lançamento do pula-pula), por fase.
func _perfil(fase: int) -> Vector2:
	var outras := 0
	var total := 0
	var vao := 0.0
	var pulos := 0
	for pedaco in Pedacos.FASES[fase]:
		var lista: Array = pedaco["plataformas"]
		for i in range(1, lista.size()):
			total += 1
			if lista[i][0] in ["movel", "instavel", "desmoronavel", "nuvem"]:
				outras += 1
			if lista[i - 1][0] != "pula_pula":
				vao += lista[i][2] - lista[i - 1][2]
				pulos += 1
	return Vector2(float(outras) / total, vao / pulos)


func teste_subindo_as_plataformas_ficam_mais_instaveis_moveis_e_espacadas() -> void:
	# G-028: "subindo, as plataformas ficam menores, mais espaçadas e com mais instáveis e móveis".
	for fase in range(2, Pedacos.FASES.size()):
		var antes := _perfil(fase - 1)
		var agora := _perfil(fase)
		verdadeiro(agora.x > antes.x, "fase %d: %.0f%% não fixas, fase %d: %.0f%%" % [fase - 1, antes.x * 100.0, fase, agora.x * 100.0])
		verdadeiro(agora.y > antes.y, "fase %d: vão %.2f m, fase %d: %.2f m" % [fase - 1, antes.y, fase, agora.y])
