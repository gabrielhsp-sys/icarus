extends CasoDeTeste
## A cena do modelo de Ícaro (scenes/icaro/modelo_do_icaro.tscn) com o Ícaro animado
## (assets/models/icaro_animado.glb, 2026-11-26): só a parte com esqueleto e os três clipes. A pose
## (1,6 m, pés no chão, pulo e arco sem tirar o corpo do lugar) precisa da árvore de cenas rodando
## e fica na fumaça (_icaro_animado).

const CENA := preload("res://scenes/icaro/modelo_do_icaro.tscn")


func _novo() -> ModeloDoIcaro:
	var modelo: ModeloDoIcaro = CENA.instantiate()
	# O executor roda antes de a árvore começar: o ready dos nós vem à mão.
	(Engine.get_main_loop() as SceneTree).root.add_child(modelo)
	if not modelo.is_node_ready():
		for no in modelo.find_children("*", "", true, false):
			no.notification(Node.NOTIFICATION_READY)
		modelo.notification(Node.NOTIFICATION_READY)
	return modelo


func teste_so_a_parte_com_esqueleto_entra() -> void:
	var modelo := _novo()
	var nomes := []
	for filho in modelo.get_node("Modelo").get_children():
		nomes.append(String(filho.name))
	nomes.sort()
	igual(nomes, ["AnimationPlayer", "Armature"], "a cópia parada e o Text ficam fora da importação")
	verdadeiro(modelo.find_children("*", "Skeleton3D", true, false).size() == 1, "um esqueleto")
	modelo.free()


func teste_os_tres_clipes_existem_e_o_idle_repete() -> void:
	var modelo := _novo()
	var animacoes: AnimationPlayer = modelo.get_node("Modelo/AnimationPlayer")
	for nome in [AnimacaoDoIcaro.IDLE, AnimacaoDoIcaro.PULO, AnimacaoDoIcaro.ARCO]:
		verdadeiro(animacoes.has_animation(nome), "clipe %s" % nome)
	igual(animacoes.get_animation(AnimacaoDoIcaro.IDLE).loop_mode, Animation.LOOP_LINEAR, "o Idle repete")
	igual(animacoes.get_animation(AnimacaoDoIcaro.ARCO).loop_mode, Animation.LOOP_NONE, "o arco não repete")
	modelo.free()
