extends CasoDeTeste
## Galeria de sons (G-027): cada ação tem 2 ou 3 candidatos; o jogo toca o escolhido por Gabriel
## e, até haver escolha, o primeiro.

const ARQUIVO := "user://escolhas_teste.cfg"


func _catalogo() -> CatalogoDeSons:
	return CatalogoDeSons.new({"pulo": ["2_tecido.ogg", "1_passo.ogg", "3_pano.ogg"], "dash": []})


func teste_sem_escolha_toca_o_primeiro_candidato() -> void:
	igual(_catalogo().arquivo_de("pulo"), "1_passo.ogg", "o primeiro em ordem de nome")


func teste_a_escolha_de_gabriel_e_a_que_toca_e_fica_guardada() -> void:
	var catalogo := _catalogo()
	catalogo.escolher("pulo", "3_pano.ogg")
	igual(catalogo.arquivo_de("pulo"), "3_pano.ogg", "escolhido")
	igual(catalogo.salvar_escolhas(ARQUIVO), OK, "salvou")
	var outro := _catalogo()
	outro.ler_escolhas(ARQUIVO)
	igual(outro.arquivo_de("pulo"), "3_pano.ogg", "escolha lida do arquivo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


func teste_escolha_de_um_arquivo_que_sumiu_volta_ao_primeiro() -> void:
	var catalogo := _catalogo()
	catalogo.escolher("pulo", "9_apagado.ogg")
	igual(catalogo.arquivo_de("pulo"), "1_passo.ogg", "candidato que não existe mais")
	igual(catalogo.arquivo_de("dash"), "", "ação sem candidatos")
