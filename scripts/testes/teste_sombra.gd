extends CasoDeTeste
## Teste de sombra da batalha do chefe (G-030): um raio do ponto (Ícaro) em direção ao Sol; se
## bater numa cobertura, o ponto está protegido. As coberturas são caixas (AABB) no mundo. Contas
## à mão. A linha de visão dos guardas (cobertura no caminho) está em teste_cobertura.gd.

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


## G-029 e G-035: o que está longe (fora da tela, às vezes) não protege. Com as plataformas
## empilhadas e um raio sem limite, quase tudo virava sombra.
func teste_a_sombra_de_algo_perto_protege() -> void:
	verdadeiro(Sombra.na_sombra(Vector3(0.5, 0.0, 0.0), PARA_CIMA, [plataforma], 6.0), "plataforma 2 m acima")


func teste_a_sombra_de_algo_longe_nao_protege() -> void:
	verdadeiro(not Sombra.na_sombra(Vector3(0.5, -12.0, 0.0), PARA_CIMA, [plataforma], 6.0), "plataforma 14 m acima, limite de 6 m")
	verdadeiro(Sombra.na_sombra(Vector3(0.5, -12.0, 0.0), PARA_CIMA, [plataforma]), "sem limite, continuaria na sombra")
