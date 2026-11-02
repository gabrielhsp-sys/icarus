class_name EspiritoDeFogo
extends InimigoVoador
## Espírito de fogo (Céu, G-028): 2 flechas, mais forte na luz. Flutua na direção de Ícaro, mais
## rápido com ele na luz; só na luz ele carrega (aviso: a linha e o brilho) e cospe uma bola de
## fogo. Na sombra, só se arrasta devagar.

const CENA_DA_BOLA := preload("res://scenes/inimigos/bola_de_fogo.tscn")


func _ve() -> bool:
	return global_position.distance_to(_ponto) <= _alcance() and _na_luz()


func _na_luz() -> bool:
	return not _luz.na_sombra(_icaro.centro())


func _alcance() -> float:
	return Ajustes.ALCANCE_DO_ESPIRITO


func _comecar_ataque() -> void:
	var bola: FlechaInimiga = CENA_DA_BOLA.instantiate()
	get_parent().add_child(bola)
	bola.velocidade = Ajustes.VELOCIDADE_DA_BOLA_DE_FOGO
	bola.lancar(centro(), (_alvo_do_ataque - centro()).normalized())
	Sons.tocar("espirito_de_fogo_ataque")


## Persegue devagar: mais rápido na luz.
func _mover_vigiando(delta: float) -> void:
	var rapidez := Ajustes.VELOCIDADE_DO_ESPIRITO_NA_LUZ if _icaro != null and _na_luz() else Ajustes.VELOCIDADE_DO_ESPIRITO_NA_SOMBRA
	var alvo := _ponto - Vector3(0.0, 0.8, 0.0) + Vector3(0.0, 1.5, 0.0)
	if global_position.distance_to(alvo) > 2.5:
		global_position = global_position.move_toward(alvo, rapidez * delta)
	_visual.scale = Vector3.ONE * (Ajustes.ESCALA_DA_ELITE if elite else 1.0) * (1.0 + 0.06 * sin(_tempo * 7.0)) * (1.15 if _icaro != null and _na_luz() else 1.0)


func _cor_do_estouro() -> Color:
	return Color(1.0, 0.45, 0.08)
