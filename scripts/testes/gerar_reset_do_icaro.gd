extends SceneTree
## Gera assets/models/icaro_novo_reset.tres (2026-12-02, bug do A/D, G-096): o RESET da biblioteca
## de animações do Ícaro, uma chave por trilha com o primeiro quadro do clipe Parado do
## icaro_novo.glb. É só a pose de referência da mistura entre clipes (ModeloDoIcaro), salva como
## dado, como os clipes; nunca toca. Rode de novo se o .glb mudar (teste_modelo_do_icaro confere):
##   godot --headless --path . --script res://scripts/testes/gerar_reset_do_icaro.gd

const MODELO := "res://assets/models/icaro_novo.glb"
const SAIDA := "res://assets/models/icaro_novo_reset.tres"


func _initialize() -> void:
	var modelo := (load(MODELO) as PackedScene).instantiate()
	var parado := (modelo.get_node("AnimationPlayer") as AnimationPlayer).get_animation("Parado")
	var reset := Animation.new()
	reset.resource_name = "RESET"
	for t in parado.get_track_count():
		var trilha := reset.add_track(parado.track_get_type(t))
		reset.track_set_path(trilha, parado.track_get_path(t))
		reset.track_insert_key(trilha, 0.0, parado.track_get_key_value(t, 0))
	var erro := ResourceSaver.save(reset, SAIDA)
	print("RESET: %d trilhas em %s (erro %d)" % [reset.get_track_count(), SAIDA, erro])
	modelo.free()
	quit(erro)
