class_name Ventania
extends Node3D
## Ventania (evento, G-028): quando Ícaro passa da altura do nó, o vento avisa (som, riscos e o
## aviso na tela) e depois sopra para um lado por DURACAO_DA_VENTANIA, arrastando Ícaro. Éolo
## (bênção): empurra menos (o desconto fica em Icaro.soprar, para a rajada e a ventania).

var lado := 1.0
var estado := "esperando"   ## "esperando", "aviso", "soprando", "acabou"
var _tempo := 0.0
var _icaro: Icaro

@onready var _riscos: CPUParticles3D = $Riscos


func _ready() -> void:
	add_to_group(GeradorDePlataformas.GRUPO_QUE_SE_APAGA_SOZINHO)


func _physics_process(delta: float) -> void:
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
		if _icaro == null:
			return
	_riscos.global_position = Vector3(-lado * 12.0, _icaro.global_position.y + 1.0, 0.6)
	match estado:
		"esperando":
			# Só ao passar por ela: começando a fase pelo menu de teste, as ventanias de baixo
			# ficaram para trás e somem sem soprar.
			var acima := _icaro.global_position.y - global_position.y
			if acima > Ajustes.ALTURA_PARA_A_VENTANIA:
				queue_free()
			elif acima >= 0.0:
				comecar()
		"aviso":
			_tempo -= delta
			if _tempo <= 0.0:
				estado = "soprando"
				_tempo = Ajustes.DURACAO_DA_VENTANIA
				_riscos.color.a = 0.85
				Sons.tocar("ventania")
		"soprando":
			_tempo -= delta
			_icaro.soprar(lado * Ajustes.FORCA_DA_VENTANIA)   # Éolo desconta em Icaro.soprar
			if _tempo <= 0.0:
				estado = "acabou"
				_riscos.emitting = false
				get_tree().create_timer(2.0).timeout.connect(queue_free)


## Começa o aviso (o menu de teste chama direto).
func comecar() -> void:
	estado = "aviso"
	_tempo = Ajustes.TEMPO_DO_AVISO_DA_VENTANIA
	_riscos.direction = Vector3(lado, 0.0, 0.0)
	_riscos.color.a = 0.25
	_riscos.emitting = true
	Sons.tocar("ventania_aviso")
	var hud := get_tree().current_scene.get_node_or_null("Hud")
	if hud != null:
		hud.avisar(Textos.VENTANIA)
