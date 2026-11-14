class_name RajadaLateral
extends Node3D
## Rajada de vento lateral (Nuvens, G-028): uma faixa da altura em que, de tempos em tempos, o
## vento sopra para um lado. Sempre anunciada: riscos finos e o som do vento crescendo
## (TEMPO_DO_AVISO_DA_RAJADA), depois o sopro (TEMPO_DO_SOPRO_DA_RAJADA), que arrasta Ícaro para
## o lado se ele estiver na faixa. O relógio é um CicloAnunciado (calmo, aviso, sopro).
## A faixa vai da posição do nó até `altura` metros acima.

var altura := 3.0
var lado := 1.0
var ciclo := CicloAnunciado.new(Ajustes.INTERVALO_DA_RAJADA, Ajustes.TEMPO_DO_AVISO_DA_RAJADA, Ajustes.TEMPO_DO_SOPRO_DA_RAJADA)
var _estado := CicloAnunciado.Estado.CALMO
var _icaro: Icaro

@onready var _riscos: CPUParticles3D = $Riscos


func _ready() -> void:
	ciclo.avancar(randf() * Ajustes.INTERVALO_DA_RAJADA)   # rajadas vizinhas fora de compasso
	_riscos.position = Vector3(-lado * 12.0, altura / 2.0, 0.6)
	_riscos.emission_box_extents = Vector3(0.2, altura / 2.0, 0.4)
	_riscos.direction = Vector3(lado, 0.0, 0.0)
	_riscos.emitting = false


## O sopro está acontecendo e pega quem está na faixa (o teste de fumaça olha isto).
func soprando() -> bool:
	return ciclo.estado() == CicloAnunciado.Estado.ATIVO


func _physics_process(delta: float) -> void:
	ciclo.avancar(delta)
	var estado := ciclo.estado()
	if estado != _estado:
		_estado = estado
		match estado:
			CicloAnunciado.Estado.AVISO:
				Sons.tocar("rajada_aviso")
				_riscos.emitting = true
				_riscos.color.a = 0.25
			CicloAnunciado.Estado.ATIVO:
				Sons.tocar("rajada")
				_riscos.color.a = 0.85
			CicloAnunciado.Estado.CALMO:
				_riscos.emitting = false
	if not soprando():
		return
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
	if _icaro == null:
		return
	var y := _icaro.global_position.y + 0.8 - global_position.y
	if y >= 0.0 and y <= altura:
		_icaro.soprar(lado * Ajustes.FORCA_DA_RAJADA)
