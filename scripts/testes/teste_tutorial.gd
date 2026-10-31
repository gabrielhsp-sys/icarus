extends CasoDeTeste
## Tutorial (docs/REWORK.md): cada lição aparece na primeira vez que é necessária e some quando
## Ícaro usa a mecânica; o que já foi ensinado fica guardado entre partidas.

const ARQUIVO := "user://teste_tutorial.cfg"


func teste_a_licao_aparece_ate_ser_usada() -> void:
	var tutorial := Tutorial.new()
	verdadeiro(tutorial.precisa_ensinar("dash"), "nunca ensinado")
	tutorial.aprendeu("dash")
	verdadeiro(not tutorial.precisa_ensinar("dash"), "já usou")
	verdadeiro(tutorial.precisa_ensinar("asas"), "as outras continuam")


func teste_o_que_foi_ensinado_fica_guardado_entre_partidas() -> void:
	var tutorial := Tutorial.new()
	tutorial.aprendeu("sombra")
	igual(tutorial.salvar(ARQUIVO), OK, "salvou")
	var outra_partida := Tutorial.ler(ARQUIVO)
	verdadeiro(not outra_partida.precisa_ensinar("sombra"), "lido do arquivo")
	verdadeiro(outra_partida.precisa_ensinar("fio"), "o resto não")
	DirAccess.remove_absolute(ARQUIVO)


func teste_refazer_o_tutorial_esquece_tudo() -> void:
	var tutorial := Tutorial.new()
	tutorial.aprendeu("altar")
	tutorial.salvar(ARQUIVO)
	verdadeiro(Tutorial.ler(ARQUIVO, true).precisa_ensinar("altar"), "refazendo")
	DirAccess.remove_absolute(ARQUIVO)


func teste_sem_arquivo_ensina_tudo() -> void:
	verdadeiro(Tutorial.ler("user://nao_existe_tutorial.cfg").precisa_ensinar("planar"), "primeira vez")
