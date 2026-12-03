class_name EspiritoDeFogo
extends InimigoVoador
## Espírito de fogo (Céu, G-028): flutua na direção de Ícaro, carrega (aviso: a linha e o
## brilho) e cospe uma bola de fogo. Desde G-030 não depende de luz: vale sempre o que era o
## comportamento "na luz" (a velocidade e o tamanho); o "na sombra, só se arrasta" saiu.

const CENA_DA_BOLA := preload("res://scenes/inimigos/bola_de_fogo.tscn")


func _alcance() -> float:
	return Ajustes.ALCANCE_DO_ESPIRITO


func _comecar_ataque() -> void:
	var bola: FlechaInimiga = CENA_DA_BOLA.instantiate()
	bola.get_node("Visual").add_child(Cometa.criar(0.32, 1.7))   # decisão H: cometa, não disco
	get_parent().add_child(bola)
	bola.velocidade = Ajustes.VELOCIDADE_DA_BOLA_DE_FOGO * Partida.modo.velocidade
	bola.lancar(centro(), (_alvo_do_ataque - centro()).normalized())
	Sons.tocar("espirito_de_fogo_ataque")


## Persegue devagar.
func _mover_vigiando(delta: float) -> void:
	var rapidez := Ajustes.VELOCIDADE_DO_ESPIRITO * Partida.modo.velocidade
	var alvo := _ponto - Vector3(0.0, 0.8, 0.0) + Vector3(0.0, 1.5, 0.0)
	if global_position.distance_to(alvo) > 2.5:
		global_position = global_position.move_toward(alvo, rapidez * delta)
	_visual.scale = Vector3.ONE * (Ajustes.ESCALA_DA_ELITE if elite else 1.0) * (1.0 + 0.06 * sin(_tempo * 7.0)) * 1.15


func _cor_do_estouro() -> Color:
	return Paleta.BRASA
