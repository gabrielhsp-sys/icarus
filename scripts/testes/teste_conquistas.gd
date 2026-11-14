extends CasoDeTeste
## Conquistas (docs/REWORK.md, "Fora da partida"): cada uma dá penas douradas uma vez só e fica
## guardada entre partidas. Feitos conta o que acontece numa partida e diz quais conquistas ela
## cumpriu. Alturas das fases nestes testes: 180 m cada (Creta de 0 a 180, Cidade de 180 a 360…).

const ARQUIVO := "user://conquistas_teste.cfg"


func teste_a_lista_tem_nome_descricao_e_penas() -> void:
	verdadeiro(Conquistas.LISTA.size() >= 10, "pelo menos 10 conquistas")
	var ids := {}
	for conquista: Dictionary in Conquistas.LISTA:
		verdadeiro(conquista["nome"] != "" and conquista["descricao"] != "", "texto de %s" % conquista["id"])
		verdadeiro(conquista["penas"] > 0, "%s dá penas douradas" % conquista["id"])
		verdadeiro(not ids.has(conquista["id"]), "%s não se repete" % conquista["id"])
		ids[conquista["id"]] = true


func teste_ganhar_vale_uma_vez_so() -> void:
	var conquistas := Conquistas.new()
	verdadeiro(not conquistas.tem("primeiro_voo"), "começa sem")
	verdadeiro(conquistas.ganhar("primeiro_voo"), "a primeira vez é nova")
	verdadeiro(conquistas.tem("primeiro_voo"), "agora tem")
	verdadeiro(not conquistas.ganhar("primeiro_voo"), "a segunda vez não é nova")
	igual(conquistas.quantas(), 1, "uma conquista")
	verdadeiro(not conquistas.ganhar("conquista_que_nao_existe"), "id desconhecido não entra")


func teste_as_conquistas_ficam_guardadas_entre_partidas() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
	var conquistas := Conquistas.new()
	conquistas.ganhar("primeiro_voo")
	conquistas.ganhar("fio_da_meada")
	igual(conquistas.salvar(ARQUIVO), OK, "salvou")
	var lidas := Conquistas.ler(ARQUIVO)
	verdadeiro(lidas.tem("primeiro_voo") and lidas.tem("fio_da_meada"), "as duas lidas")
	verdadeiro(not lidas.tem("o_mito"), "a que não ganhou continua sem")
	verdadeiro(not lidas.ganhar("primeiro_voo"), "na outra partida não vale de novo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


func teste_chegar_a_cada_fase_cumpre_a_sua_conquista() -> void:
	# Um golpe em cada fase, para "intocado" (fase inteira sem golpe) não entrar nesta conta.
	var feitos := Feitos.new(180.0)
	feitos.levou_golpe()
	igual(feitos.subiu(179.0), [], "ainda em Creta")
	igual(feitos.subiu(181.0), ["primeiro_voo"], "chegou à Cidade")
	feitos.levou_golpe()
	igual(feitos.subiu(250.0), [], "não repete na mesma partida")
	igual(feitos.subiu(361.0), [], "a Subida não tem conquista própria")
	feitos.levou_golpe()
	igual(feitos.subiu(545.0), ["acima_das_nuvens"], "chegou às Nuvens")
	feitos.levou_golpe()
	igual(feitos.subiu(721.0), ["perto_do_sol"], "chegou ao Céu")


func teste_vinte_e_cinco_inimigos_numa_partida() -> void:
	var feitos := Feitos.new(180.0)
	for i in 24:
		igual(feitos.derrubou_inimigo(), [], "inimigo %d" % (i + 1))
	igual(feitos.derrubou_inimigo(), ["mira_de_artemis"], "o 25º")
	igual(feitos.inimigos_derrubados, 25, "contagem")


func teste_uma_fase_inteira_sem_levar_golpe() -> void:
	var feitos := Feitos.new(180.0)
	feitos.subiu(100.0)
	feitos.levou_golpe()
	igual(feitos.subiu(181.0), ["primeiro_voo"], "levou golpe em Creta: só a da Cidade")
	var limpo: Array = feitos.subiu(361.0)
	verdadeiro("intocado" in limpo, "a Cidade inteira sem golpe")
	feitos.levou_golpe()
	verdadeiro(not "intocado" in feitos.subiu(541.0), "e não vale de novo na mesma partida")


func teste_fio_compra_bencaos_reliquias_e_chefe() -> void:
	var feitos := Feitos.new(180.0)
	igual(feitos.salvo_pelo_fio(), ["fio_da_meada"], "o fio salvou")
	igual(feitos.comprou(), ["bom_fregues"], "comprou na loja")
	igual(feitos.tem_bencaos(3), [], "3 bênçãos")
	igual(feitos.tem_bencaos(4), ["abencoado"], "4 bênçãos")
	igual(feitos.tem_reliquias(2), [], "2 relíquias")
	igual(feitos.tem_reliquias(3), ["herdeiro_de_dedalo"], "as 3 relíquias")
	igual(feitos.chegou_ao_chefe(), ["cara_a_cara"], "chegou ao chefe")
	igual(feitos.terminou(Finais.Final.VERDADEIRO), ["o_mito"], "final verdadeiro")
	igual(Feitos.new(180.0).terminou(Finais.Final.SECRETO), ["asas_de_ouro"], "final secreto")


func teste_todo_feito_e_uma_conquista_da_lista() -> void:
	var ids := Conquistas.LISTA.map(func(c: Dictionary) -> String: return c["id"])
	for id in Feitos.TODAS:
		verdadeiro(id in ids, "%s está na lista" % id)
