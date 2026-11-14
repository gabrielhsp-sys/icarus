extends CasoDeTeste
## Cobertura (G-030): o que fica no caminho reto entre dois pontos. Vale para a visão dos
## guardas e para o raio de Zeus; não depende de luz. As coberturas são caixas (AABB). Contas à mão.

## Plataforma de 3 m × 0,5 m, topo em y = 2,5, centrada em x = 0.
var plataforma := AABB(Vector3(-1.5, 2.0, -1.0), Vector3(3.0, 0.5, 2.0))


func teste_so_tapa_o_que_esta_entre_os_dois() -> void:
	# Guarda em (0; 5), Ícaro em (0; 0): a plataforma (y de 2,0 a 2,5) está no meio.
	verdadeiro(Cobertura.no_caminho(Vector3(0.0, 5.0, 0.0), Vector3(0.0, 0.0, 0.0), [plataforma]), "plataforma no meio")
	# Guarda em (0; 1,5), Ícaro em (0; 0): a plataforma está acima dos dois.
	verdadeiro(not Cobertura.no_caminho(Vector3(0.0, 1.5, 0.0), Vector3(0.0, 0.0, 0.0), [plataforma]), "plataforma além do guarda")
	verdadeiro(not Cobertura.no_caminho(Vector3(0.0, 5.0, 0.0), Vector3(0.0, 0.0, 0.0), []), "sem nada no mundo")


func teste_a_visao_do_guarda_conta_a_espessura_da_flecha() -> void:
	# O caso medido na sonda (pedaço "oliveiras"): a linha do olho do guarda até Ícaro passa 0,03 m
	# acima da quina da plataforma onde Ícaro está, e a flecha, que tem espessura, parava ali.
	var quina := AABB(Vector3(-5.5, 20.1, -3.0), Vector3(3.0, 0.4, 4.0))
	var olho := Vector3(-8.0, 19.25, 0.0)
	var icaro := Vector3(-4.0, 21.3, 0.0)
	verdadeiro(not Cobertura.no_caminho(olho, icaro, [quina]), "raio fino passa")
	verdadeiro(Cobertura.no_caminho(olho, icaro, [quina], 0.12), "com a espessura da flecha, não passa")


func teste_o_raio_de_zeus_nao_acerta_quem_esta_debaixo_de_uma_plataforma() -> void:
	# O raio cai reto de (0,5; 14) até Ícaro em (0,5; 0,8): a plataforma está no meio.
	verdadeiro(Cobertura.no_caminho(Vector3(0.5, 14.0, 0.0), Vector3(0.5, 0.8, 0.0), [plataforma]), "abrigado")
	verdadeiro(not Cobertura.no_caminho(Vector3(4.0, 14.0, 0.0), Vector3(4.0, 0.8, 0.0), [plataforma]), "a céu aberto")
