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
		verdadeiro(animacoes.has_animation(nome), "clipe %s no modelo" % nome)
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


## 2026-12-02 (bloco 2 do fechamento): ao trocar de direção (A para D), o braço e a perna esquerdos
## levantavam. A velocidade passa por zero e o clipe vai de Andar a Parado e volta a Andar, com a
## mistura de TRANSICAO_ENTRE_CLIPES. As peças espelhadas do modelo novo (G-083) giram perto de 180°,
## e a mistura do Godot soma os giros a partir do RESET (sem ele, da identidade): no meio da mistura o
## braço dava a volta pelo outro lado, até 177° fora do caminho. Em toda troca, a cada quadro da
## mistura, cada peça fica perto da pose entre a de onde sai e a para onde vai.
const FORA_DO_CAMINHO_MAXIMO := 10.0   ## graus


func teste_na_mistura_entre_clipes_nenhuma_peca_sai_do_caminho_entre_as_poses() -> void:
	var modelo: ModeloDoIcaro = CENA.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(modelo)
	if not modelo.is_node_ready():
		for no in modelo.find_children("*", "", true, false):
			no.notification(Node.NOTIFICATION_READY)
		modelo.notification(Node.NOTIFICATION_READY)
	var animacoes: AnimationPlayer = modelo.get_node("Modelo/AnimationPlayer")
	var pecas := ["Corpo", "Cabeça", "Asa_Dir", "Asa_Esq", "Braço_Dir", "Braço_Esq", "Perna_Dir", "Perna_Esq"]
	for de in AnimacaoDoIcaro.TODOS:
		for para in AnimacaoDoIcaro.TODOS:
			if de == para:
				continue
			modelo.tocar(de)
			for i in 24:
				animacoes.advance(QUADRO)
			var tempo_de := animacoes.current_animation_position
			modelo.tocar(para)
			var tempo_para := 0.0
			var pior := 0.0
			var onde := ""
			for i in int(ceil(Ajustes.TRANSICAO_ENTRE_CLIPES / QUADRO)):
				animacoes.advance(QUADRO)
				tempo_de += QUADRO
				tempo_para += QUADRO
				var peso := clampf(tempo_para / Ajustes.TRANSICAO_ENTRE_CLIPES, 0.0, 1.0)
				for nome: String in pecas:
					var esperado := _pose(animacoes.get_animation(de), nome, tempo_de).slerp(
						_pose(animacoes.get_animation(para), nome, tempo_para), peso)
					var fora := _giro(esperado, (modelo.find_child(nome, true, false) as Node3D).quaternion)
					if fora > pior:
						pior = fora
						onde = "%s com peso %.2f" % [nome, peso]
			verdadeiro(pior < FORA_DO_CAMINHO_MAXIMO, "%s → %s: %.1f graus fora do caminho (%s)" % [de, para, pior, onde])
	modelo.free()


## O RESET salvo (assets/models/icaro_novo_reset.tres) é o primeiro quadro do Parado do .glb: se o
## .glb mudar, rode de novo scripts/testes/gerar_reset_do_icaro.gd.
func teste_o_reset_da_mistura_e_o_primeiro_quadro_do_parado() -> void:
	var reset: Animation = load("res://assets/models/icaro_novo_reset.tres")
	var modelo := (load("res://assets/models/icaro_novo.glb") as PackedScene).instantiate()
	var parado := (modelo.get_node("AnimationPlayer") as AnimationPlayer).get_animation("Parado")
	igual(reset.get_track_count(), parado.get_track_count(), "uma trilha do RESET por trilha do Parado")
	for t in parado.get_track_count():
		var u := reset.find_track(parado.track_get_path(t), parado.track_get_type(t))
		verdadeiro(u >= 0 and reset.track_get_key_value(u, 0) == parado.track_get_key_value(t, 0),
			"%s: a chave do RESET é o primeiro quadro do Parado" % parado.track_get_path(t))
	modelo.free()


## A rotação da peça no clipe, no instante (os clipes repetem).
func _pose(clipe: Animation, peca: String, tempo: float) -> Quaternion:
	var caminho := NodePath("Corpo" if peca == "Corpo" else "Corpo/" + peca)
	var trilha := clipe.find_track(caminho, Animation.TYPE_ROTATION_3D)
	return clipe.rotation_track_interpolate(trilha, fmod(tempo, clipe.length))

## Menor ângulo entre duas rotações, em graus: q e -q são a mesma rotação.
func _giro(a: Quaternion, b: Quaternion) -> float:
	return rad_to_deg(2.0 * acos(clampf(absf(a.normalized().dot(b.normalized())), 0.0, 1.0)))
