extends CasoDeTeste
## A cena do modelo de Ícaro (scenes/icaro/modelo_do_icaro.tscn) troca de clipe sem pulo de pose.

const CENA := preload("res://scenes/icaro/modelo_do_icaro.tscn")
const QUADRO := 1.0 / 60.0
const GIRO_MAXIMO_POR_QUADRO := 20.0  ## graus; a troca seca dava cerca de 89


func teste_troca_de_subindo_para_caindo_nao_pula_a_pose() -> void:
	var modelo: ModeloDoIcaro = CENA.instantiate()
	# O executor roda antes de a árvore começar: o ready dos nós vem à mão.
	(Engine.get_main_loop() as SceneTree).root.add_child(modelo)
	if not modelo.is_node_ready():
		for no in modelo.find_children("*", "", true, false):
			no.notification(Node.NOTIFICATION_READY)
		modelo.notification(Node.NOTIFICATION_READY)
	var animacoes: AnimationPlayer = modelo.get_node("Modelo/AnimationPlayer")
	var braco: Node3D = modelo.find_child("Braço_Dir", true, false)
	modelo.tocar(AnimacaoDoIcaro.SUBINDO)
	animacoes.advance(0.3)
	var antes := braco.quaternion
	modelo.tocar(AnimacaoDoIcaro.CAINDO)
	animacoes.advance(QUADRO)
	var giro := rad_to_deg(antes.angle_to(braco.quaternion))
	verdadeiro(giro < GIRO_MAXIMO_POR_QUADRO, "braço girou %.1f graus num quadro" % giro)
	animacoes.advance(1.0)
	igual(String(animacoes.current_animation), AnimacaoDoIcaro.CAINDO, "depois da transição fica só Caindo")
	modelo.free()
