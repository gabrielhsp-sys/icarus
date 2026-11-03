extends CasoDeTeste
## Teste de sombra: um raio do ponto (Ícaro) em direção ao Sol; se bater em alguma coisa que faz
## sombra, o ponto está protegido. As coisas são caixas (AABB) no mundo. Contas à mão.

const PARA_CIMA := Vector3.UP
## Plataforma de 3 m × 0,5 m, topo em y = 2,5, centrada em x = 0 (fundo de -1 a 1 em z).
var plataforma := AABB(Vector3(-1.5, 2.0, -1.0), Vector3(3.0, 0.5, 2.0))


func teste_debaixo_de_uma_plataforma_esta_na_sombra() -> void:
	verdadeiro(Sombra.na_sombra(Vector3(0.5, 0.0, 0.0), PARA_CIMA, [plataforma]), "x = 0,5, 2 m abaixo")


func teste_ao_lado_da_plataforma_esta_na_luz() -> void:
	verdadeiro(not Sombra.na_sombra(Vector3(1.6, 0.0, 0.0), PARA_CIMA, [plataforma]), "x = 1,6, fora da borda")
	verdadeiro(not Sombra.na_sombra(Vector3(0.0, 0.0, 0.0), PARA_CIMA, []), "sem nada no mundo")


func teste_o_que_esta_abaixo_nao_protege() -> void:
	verdadeiro(not Sombra.na_sombra(Vector3(0.0, 4.0, 0.0), PARA_CIMA, [plataforma]), "acima da plataforma")


func teste_sol_inclinado_desloca_a_sombra_para_o_lado() -> void:
	# Sol 45° à esquerda: rumo ao Sol (-1, 1). Do ponto (2,5; 0), o raio passa em y = 2,0 com
	# x = 0,5 e em y = 2,5 com x = 0,0: dentro da plataforma. Do ponto (-1,0; 0), passa em
	# y = 2,0 com x = -3,0: fora.
	var rumo := Vector3(-1.0, 1.0, 0.0).normalized()
	verdadeiro(Sombra.na_sombra(Vector3(2.5, 0.0, 0.0), rumo, [plataforma]), "à direita, na sombra inclinada")
	verdadeiro(not Sombra.na_sombra(Vector3(-1.0, 0.0, 0.0), rumo, [plataforma]), "embaixo, mas fora da sombra inclinada")


func teste_linha_de_visao_so_corta_o_que_esta_entre_os_dois() -> void:
	# Guarda em (0; 5), Ícaro em (0; 0): a plataforma (y de 2,0 a 2,5) está no meio.
	verdadeiro(Sombra.visao_bloqueada(Vector3(0.0, 5.0, 0.0), Vector3(0.0, 0.0, 0.0), [plataforma]), "plataforma no meio")
	# Guarda em (0; 1,5), Ícaro em (0; 0): a plataforma está acima dos dois.
	verdadeiro(not Sombra.visao_bloqueada(Vector3(0.0, 1.5, 0.0), Vector3(0.0, 0.0, 0.0), [plataforma]), "plataforma além do guarda")


func teste_a_visao_do_guarda_conta_a_espessura_da_flecha() -> void:
	# O caso medido na sonda (pedaço "oliveiras"): a linha do olho do guarda até Ícaro passa 0,03 m
	# acima da quina da plataforma onde Ícaro está, e a flecha, que tem espessura, parava ali.
	var plataforma := AABB(Vector3(-5.5, 20.1, -3.0), Vector3(3.0, 0.4, 4.0))
	var olho := Vector3(-8.0, 19.25, 0.0)
	var icaro := Vector3(-4.0, 21.3, 0.0)
	verdadeiro(not Sombra.visao_bloqueada(olho, icaro, [plataforma]), "raio fino passa")
	verdadeiro(Sombra.visao_bloqueada(olho, icaro, [plataforma], 0.12), "com a espessura da flecha, não passa")


## G-029: o que está longe (fora da tela, às vezes) não esconde Ícaro dos inimigos. O raio até o
## Sol é sem limite e, com as plataformas empilhadas, quase tudo virava sombra perto dos guardas.
func teste_o_que_esta_perto_esconde_dos_inimigos() -> void:
	verdadeiro(Sombra.escondido(Vector3(0.5, 0.0, 0.0), PARA_CIMA, [plataforma], 6.0), "plataforma 2 m acima")


func teste_o_que_esta_longe_nao_esconde_dos_inimigos() -> void:
	verdadeiro(not Sombra.escondido(Vector3(0.5, -12.0, 0.0), PARA_CIMA, [plataforma], 6.0), "plataforma 14 m acima")
	verdadeiro(Sombra.na_sombra(Vector3(0.5, -12.0, 0.0), PARA_CIMA, [plataforma]), "para o olhar do Sol, continua na sombra")
