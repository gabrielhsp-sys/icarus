extends CasoDeTeste
## Relíquias de Dédalo (G-028): uma na Cidade, uma na Subida, uma nas Nuvens; a achada fica
## guardada entre partidas e não volta ao caminho.

const ARQUIVO := "user://teste_reliquias.cfg"


func teste_comeca_sem_nenhuma_e_acha_cada_uma_uma_vez() -> void:
	var reliquias := Reliquias.new()
	igual(reliquias.quantas(), 0, "nenhuma")
	verdadeiro(reliquias.achar("cidade"), "achou a da Cidade")
	verdadeiro(not reliquias.achar("cidade"), "a mesma não conta duas vezes")
	verdadeiro(reliquias.tem("cidade") and not reliquias.tem("subida"), "só a da Cidade")
	igual(reliquias.quantas(), 1, "uma")


func teste_ficam_guardadas_entre_partidas() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
	var antes := Reliquias.ler(ARQUIVO)
	antes.achar("subida")
	antes.achar("nuvens")
	antes.salvar(ARQUIVO)
	var depois := Reliquias.ler(ARQUIVO)
	verdadeiro(depois.tem("subida") and depois.tem("nuvens") and not depois.tem("cidade"), "lidas do arquivo")
	igual(depois.quantas(), 2, "duas")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


func teste_sem_arquivo_nenhuma_e_reliquia_desconhecida_nao_entra() -> void:
	var lidas := Reliquias.ler("user://nao_existe_reliquias.cfg")
	igual(lidas.quantas(), 0, "sem arquivo")
	verdadeiro(not lidas.achar("olimpo"), "só as três de Dédalo")
	igual(Reliquias.TODAS, ["cidade", "subida", "nuvens"], "as três, por fase")


func _montar(semente: int, guardadas: Array) -> Dictionary:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = semente
	return Fases.montar(sorteio, 6, guardadas)


func teste_cada_reliquia_que_falta_aparece_uma_vez_na_sua_fase() -> void:
	for semente in 15:
		var fases := _montar(semente, [])
		var por_id := {}
		for reliquia in fases["reliquias"]:
			por_id[reliquia["id"]] = por_id.get(reliquia["id"], 0) + 1
			igual(reliquia["fase"], Reliquias.TODAS.find(reliquia["id"]) + 1, "%s na sua fase" % reliquia["id"])
		igual(por_id, {"cidade": 1, "subida": 1, "nuvens": 1}, "semente %d" % semente)


func teste_a_reliquia_guardada_nao_reaparece() -> void:
	for semente in 10:
		var ids := []
		for reliquia in _montar(semente, ["subida"])["reliquias"]:
			ids.append(reliquia["id"])
		ids.sort()
		igual(ids, ["cidade", "nuvens"], "semente %d" % semente)


func teste_o_desafio_comeca_ao_passar_da_altura_e_vence_no_alto() -> void:
	var desafio := DesafioSemGolpe.new(10.0, 30.0)
	igual(desafio.estado, DesafioSemGolpe.Estado.ESPERANDO, "antes")
	desafio.subiu(9.0)
	igual(desafio.estado, DesafioSemGolpe.Estado.ESPERANDO, "abaixo do começo")
	desafio.subiu(10.5)
	igual(desafio.estado, DesafioSemGolpe.Estado.EM_CURSO, "passou do começo")
	desafio.subiu(29.6)
	igual(desafio.estado, DesafioSemGolpe.Estado.VENCIDO, "chegou ao alto (meio metro de folga)")


func teste_um_golpe_no_desafio_perde_a_reliquia_e_fora_dele_nao_conta() -> void:
	var desafio := DesafioSemGolpe.new(10.0, 30.0)
	verdadeiro(not desafio.golpe(), "golpe antes de começar não conta")
	desafio.subiu(12.0)
	verdadeiro(desafio.golpe(), "golpe no meio do desafio")
	igual(desafio.estado, DesafioSemGolpe.Estado.PERDIDO, "perdeu")
	desafio.subiu(30.0)
	igual(desafio.estado, DesafioSemGolpe.Estado.PERDIDO, "perdido não volta")
