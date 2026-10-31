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
	bencaos.escolher(Bencaos.Deus.HERMES)
	bencaos.escolher(Bencaos.Deus.ZEUS)
	bencaos.escolher(Bencaos.Deus.ARTEMIS)
	var sorteio := RandomNumberGenerator.new()
	igual(bencaos.sortear_oferta(sorteio, 3).size(), 2, "sobram Atena e Poseidon")


func teste_toda_bencao_tem_raridade() -> void:
	for deus in Bencaos.Deus.values():
		verdadeiro(Bencaos.RARIDADE.has(deus), "deus %d" % deus)
