extends CasoDeTeste
## Eventos sorteados por partida (G-028): um altar por fase, lojas de Hermes, baús, ventania e
## tempestade de Zeus (só no Céu). Cada evento fica na entrada de um pedaço, um por pedaço.


func _sortear(semente: int) -> Array:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = semente
	return Eventos.sortear(sorteio, 6)


func teste_um_altar_em_cada_fase() -> void:
	for semente in 20:
		var altares := [0, 0, 0, 0, 0]
		for evento in _sortear(semente):
			if evento["tipo"] == "altar":
				altares[evento["fase"]] += 1
		igual(altares, [1, 1, 1, 1, 1], "semente %d" % semente)


func teste_o_altar_de_creta_fica_na_entrada_do_pedaco_do_meio() -> void:
	for evento in _sortear(3):
		if evento["tipo"] == "altar" and evento["fase"] == 0:
			igual(evento["pedaco"], 3, "pedaço do meio de 6")


func teste_tempestade_so_no_ceu_e_um_evento_por_pedaco() -> void:
	var tempestades := 0
	for semente in 30:
		var ocupados := {}
		for evento in _sortear(semente):
			var chave := Vector2i(evento["fase"], evento["pedaco"])
			verdadeiro(not ocupados.has(chave), "semente %d: dois eventos no pedaço %s" % [semente, chave])
			ocupados[chave] = true
			verdadeiro(evento["pedaco"] >= 1 and evento["pedaco"] < 6, "não no primeiro pedaço: %s" % evento)
			if evento["tipo"] == "tempestade":
				igual(evento["fase"], 4, "tempestade no Céu")
				tempestades += 1
	verdadeiro(tempestades > 0, "%d tempestades em 30 partidas" % tempestades)


func teste_lojas_baus_e_ventanias_aparecem_fora_de_creta() -> void:
	var contagem := {}
	for semente in 30:
		for evento in _sortear(semente):
			if evento["tipo"] != "altar":
				verdadeiro(evento["fase"] >= 1, "%s fora de Creta" % evento["tipo"])
			contagem[evento["tipo"]] = contagem.get(evento["tipo"], 0) + 1
	for tipo in ["loja", "bau", "ventania", "tempestade", "altar"]:
		verdadeiro(contagem.get(tipo, 0) > 0, "%s aparece" % tipo)
	verdadeiro(contagem["loja"] >= 30, "pelo menos uma loja por partida (%d em 30)" % contagem["loja"])
