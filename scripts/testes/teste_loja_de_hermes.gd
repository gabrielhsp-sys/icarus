extends CasoDeTeste
## Loja de Hermes (G-028): vende uma bênção, uma engenhoca e penas, por dracmas.


func _loja(semente := 1) -> LojaDeHermes:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = semente
	return LojaDeHermes.new(sorteio, Bencaos.new(), Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS))


func teste_oferece_bencao_engenhoca_e_penas_com_preco() -> void:
	var tipos := []
	for item in _loja().oferta:
		tipos.append(item["tipo"])
		verdadeiro(item["preco"] > 0, "%s tem preço" % item["tipo"])
	igual(tipos, ["bencao", "engenhoca", "penas"], "os três")


func teste_comprar_gasta_e_nao_vende_duas_vezes() -> void:
	var loja := _loja()
	var preco: int = loja.oferta[2]["preco"]
	igual(loja.comprar(2, preco - 1), LojaDeHermes.Resultado.SEM_DRACMAS, "faltou uma dracma")
	igual(loja.comprar(2, preco), LojaDeHermes.Resultado.COMPRADO, "com o preço exato")
	igual(loja.comprar(2, 999), LojaDeHermes.Resultado.VENDIDO, "esse já foi vendido")


func teste_a_bencao_rara_custa_mais_que_a_comum() -> void:
	verdadeiro(LojaDeHermes.preco_da_bencao(Bencaos.Raridade.RARA) > LojaDeHermes.preco_da_bencao(Bencaos.Raridade.COMUM), "rara > comum")
	verdadeiro(LojaDeHermes.preco_da_bencao(Bencaos.Raridade.EPICA) > LojaDeHermes.preco_da_bencao(Bencaos.Raridade.RARA), "épica > rara")


func teste_nao_oferece_o_que_icaro_ja_tem() -> void:
	var bencaos := Bencaos.new()
	for deus in Bencaos.Deus.values():
		bencaos.escolher(deus)
	var engenhocas := Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
	engenhocas.receber(Engenhocas.Tipo.GANCHO)
	engenhocas.receber(Engenhocas.Tipo.ESCUDO_DE_BRONZE)
	var sorteio := RandomNumberGenerator.new()
	var loja := LojaDeHermes.new(sorteio, bencaos, engenhocas)
	var tipos := []
	for item in loja.oferta:
		tipos.append(item["tipo"])
	igual(tipos, ["penas"], "com tudo, só penas")
