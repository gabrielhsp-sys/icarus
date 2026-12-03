extends CasoDeTeste
## Opções de quem joga (G-027, menu de pausa): volume da música e dos efeitos, de 0 a 1,
## guardados entre partidas num arquivo próprio (os testes usam um arquivo só deles).

const ARQUIVO := "user://opcoes_teste.cfg"


func teste_sem_arquivo_os_volumes_ficam_no_maximo() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
	var opcoes := Opcoes.ler(ARQUIVO)
	quase_igual(opcoes.musica, 1.0, "música")
	quase_igual(opcoes.efeitos, 1.0, "efeitos")


func teste_os_volumes_ficam_guardados_entre_partidas() -> void:
	var opcoes := Opcoes.new()
	opcoes.musica = 0.3
	opcoes.efeitos = 0.7
	igual(opcoes.salvar(ARQUIVO), OK, "salvou")
	var lidas := Opcoes.ler(ARQUIVO)
	quase_igual(lidas.musica, 0.3, "música lida")
	quase_igual(lidas.efeitos, 0.7, "efeitos lidos")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


func teste_volume_em_decibeis_e_mudo_no_zero() -> void:
	quase_igual(Opcoes.em_decibeis(1.0), 0.0, "1 = volume do arquivo")
	quase_igual(Opcoes.em_decibeis(0.5), -6.0206, "metade da amplitude", 0.001)
	verdadeiro(Opcoes.em_decibeis(0.0) <= -80.0, "0 = mudo")


func teste_volume_lido_fora_de_0_a_1_fica_no_limite() -> void:
	var arquivo := ConfigFile.new()
	arquivo.set_value("volume", "musica", 3.0)
	arquivo.set_value("volume", "efeitos", -1.0)
	arquivo.save(ARQUIVO)
	var lidas := Opcoes.ler(ARQUIVO)
	quase_igual(lidas.musica, 1.0, "música acima de 1")
	quase_igual(lidas.efeitos, 0.0, "efeitos abaixo de 0")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


func teste_sem_arquivo_clarao_e_tremor_ficam_inteiros() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
	var opcoes := Opcoes.ler(ARQUIVO)
	verdadeiro(not opcoes.menos_claroes and not opcoes.menos_tremor, "nada reduzido")


func teste_menos_claroes_e_menos_tremor_ficam_guardados() -> void:
	# Acessibilidade (G-031): quem liga no menu de pausa não precisa ligar de novo na próxima partida.
	var opcoes := Opcoes.new()
	opcoes.menos_claroes = true
	igual(opcoes.salvar(ARQUIVO), OK, "salvou")
	var lidas := Opcoes.ler(ARQUIVO)
	verdadeiro(lidas.menos_claroes, "menos clarões lido")
	verdadeiro(not lidas.menos_tremor, "menos tremor continua desligado")
	quase_igual(lidas.musica, 1.0, "os volumes não mudam")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


# --- dificuldade e pulo automático (decisões I, J e K de 2026-11-16) -----------------------

func teste_sem_arquivo_normal_e_sem_pulo_automatico() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
	var opcoes := Opcoes.ler(ARQUIVO)
	igual(opcoes.dificuldade, "normal", "dificuldade padrão")
	verdadeiro(not opcoes.pulo_automatico, "pulo automático desligado")


func teste_dificuldade_e_pulo_automatico_ficam_guardados() -> void:
	var opcoes := Opcoes.new()
	opcoes.dificuldade = "dificil"
	opcoes.pulo_automatico = true
	igual(opcoes.salvar(ARQUIVO), OK, "salvou")
	var lidas := Opcoes.ler(ARQUIVO)
	igual(lidas.dificuldade, "dificil", "dificuldade lida")
	verdadeiro(lidas.pulo_automatico, "pulo automático lido")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


func teste_dificuldade_desconhecida_no_arquivo_vira_normal() -> void:
	var arquivo := ConfigFile.new()
	arquivo.set_value("jogo", "dificuldade", "impossivel")
	arquivo.save(ARQUIVO)
	igual(Opcoes.ler(ARQUIVO).dificuldade, "normal", "valor estranho volta ao normal")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
