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


func teste_os_cinco_clipes_existem_repetem_e_trocam_sem_pulo_de_pose() -> void:
	var modelo: ModeloDoIcaro = CENA.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(modelo)
	if not modelo.is_node_ready():
		for no in modelo.find_children("*", "", true, false):
			no.notification(Node.NOTIFICATION_READY)
		modelo.notification(Node.NOTIFICATION_READY)
	var animacoes: AnimationPlayer = modelo.get_node("Modelo/AnimationPlayer")
	for nome in ["Parado", "Andar", "Subindo", "Caindo", "Planar"]:
		verdadeiro(animacoes.has_animation(nome), "clipe %s no icaro.glb" % nome)
		if animacoes.has_animation(nome):
			igual(animacoes.get_animation(nome).loop_mode, Animation.LOOP_LINEAR, "%s repete" % nome)
	var membros := ["Braço_Dir", "Braço_Esq", "Perna_Dir", "Asa_Dir"]
	for de in AnimacaoDoIcaro.TODOS:
		for para in AnimacaoDoIcaro.TODOS:
			if de == para:
				continue
			modelo.tocar(de)
			for i in 24:   # quadro a quadro, como no jogo: um avanço grande logo depois da troca deixa a pose velha
				animacoes.advance(QUADRO)
			var antes := {}
			for m in membros:
				antes[m] = (modelo.find_child(m, true, false) as Node3D).quaternion
			modelo.tocar(para)
			animacoes.advance(QUADRO)
			for m in membros:
				var giro := _giro(antes[m], (modelo.find_child(m, true, false) as Node3D).quaternion)
				verdadeiro(giro < GIRO_MAXIMO_POR_QUADRO, "%s → %s: %s girou %.1f graus num quadro" % [de, para, m, giro])
	modelo.free()


## Menor ângulo entre duas rotações, em graus: q e -q são a mesma rotação.
func _giro(a: Quaternion, b: Quaternion) -> float:
	return rad_to_deg(2.0 * acos(clampf(absf(a.normalized().dot(b.normalized())), 0.0, 1.0)))
