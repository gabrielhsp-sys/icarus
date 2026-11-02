extends CasoDeTeste
## Bênçãos (docs/REWORK.md): o altar oferece 3 das 5 bênçãos, sem repetir, e o jogador escolhe
## 1, que dura até o fim da partida.


func teste_o_altar_oferece_tres_diferentes() -> void:
	for semente in 50:
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = semente
		var oferta := Bencaos.new().sortear_oferta(sorteio, 3)
		igual(oferta.size(), 3, "semente %d: quantas" % semente)
		var sem_repetir := {}
		for deus in oferta:
			sem_repetir[deus] = true
		igual(sem_repetir.size(), 3, "semente %d: sem repetir" % semente)


func teste_a_escolhida_fica_e_nao_volta_na_oferta() -> void:
	var bencaos := Bencaos.new()
	bencaos.escolher(Bencaos.Deus.ATENA)
	verdadeiro(bencaos.tem(Bencaos.Deus.ATENA), "tem Atena")
	verdadeiro(not bencaos.tem(Bencaos.Deus.ZEUS), "não tem Zeus")
	for semente in 50:
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = semente
		verdadeiro(not Bencaos.Deus.ATENA in bencaos.sortear_oferta(sorteio, 3), "semente %d" % semente)


func teste_com_poucas_livres_a_oferta_encolhe() -> void:
	var bencaos := Bencaos.new()
	for deus in Bencaos.Deus.values():
		if not deus in [Bencaos.Deus.ATENA, Bencaos.Deus.POSEIDON]:
			bencaos.escolher(deus)
	var sorteio := RandomNumberGenerator.new()
	igual(bencaos.sortear_oferta(sorteio, 3).size(), 2, "sobram Atena e Poseidon")


func teste_toda_bencao_tem_raridade() -> void:
	for deus in Bencaos.Deus.values():
		verdadeiro(Bencaos.RARIDADE.has(deus), "deus %d" % deus)


func teste_sao_umas_10_bencoes_cada_uma_com_raridade() -> void:
	# G-028: as 5 da etapa 1, Éolo e variações, umas 10 no total.
	var quantas := Bencaos.Deus.size()
	verdadeiro(quantas >= 9 and quantas <= 11, "%d bênçãos" % quantas)
	verdadeiro(Bencaos.Deus.has("EOLO"), "Éolo")
	for deus in Bencaos.Deus.values():
		verdadeiro(Bencaos.RARIDADE.has(deus), "raridade de %d" % deus)


func teste_a_raridade_pesa_no_sorteio_do_altar() -> void:
	# Comum sai mais que rara, que sai mais que épica (sorteio com semente, 3000 ofertas de 1).
	var por_raridade := {Bencaos.Raridade.COMUM: 0, Bencaos.Raridade.RARA: 0, Bencaos.Raridade.EPICA: 0}
	var contagem := {Bencaos.Raridade.COMUM: 0, Bencaos.Raridade.RARA: 0, Bencaos.Raridade.EPICA: 0}
	for deus in Bencaos.Deus.values():
		contagem[Bencaos.RARIDADE[deus]] += 1
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 7
	for i in 3000:
		por_raridade[Bencaos.RARIDADE[Bencaos.new().sortear_oferta(sorteio, 1)[0]]] += 1
	var comum: float = por_raridade[Bencaos.Raridade.COMUM] / float(contagem[Bencaos.Raridade.COMUM])
	var rara: float = por_raridade[Bencaos.Raridade.RARA] / float(contagem[Bencaos.Raridade.RARA])
	var epica: float = por_raridade[Bencaos.Raridade.EPICA] / float(contagem[Bencaos.Raridade.EPICA])
	verdadeiro(comum > rara * 1.4 and rara > epica * 1.4, "por bênção: comum %.0f, rara %.0f, épica %.0f" % [comum, rara, epica])
