class_name Grifo
extends InimigoVoador
## Grifo (Nuvens, G-028). Patrulha de um lado para o outro perto do ninho. Quando
## Ícaro entra na faixa de altura dele, empina e marca a faixa inteira com a linha vermelha
## (aviso); depois investe na horizontal até a outra borda, onde fica o ninho novo.

var _destino_x := 0.0


func _ve() -> bool:
	return absf(_ponto.y - centro().y) <= Ajustes.FAIXA_DO_GRIFO and global_position.distance_to(_ponto) <= _alcance()


func _alcance() -> float:
	return Ajustes.ALCANCE_DO_GRIFO


func _tempo_de_aviso() -> float:
	return Ajustes.TEMPO_DO_AVISO_DO_GRIFO


func _comecar_ataque() -> void:
	var lado := signf(_alvo_do_ataque.x - global_position.x)
	if lado == 0.0:
		lado = -signf(global_position.x) if global_position.x != 0.0 else 1.0
	_virado = lado
	_destino_x = lado * Ajustes.LIMITE_LATERAL
	Sons.tocar("grifo_ataque")


func _mover_atacando(delta: float) -> bool:
	global_position.x = move_toward(global_position.x, _destino_x, Ajustes.VELOCIDADE_DA_INVESTIDA * Partida.modo.velocidade * delta)
	if is_equal_approx(global_position.x, _destino_x):
		ninho.x = _destino_x - signf(_destino_x) * 1.5
		return false
	return true


func _mover_vigiando(delta: float) -> void:
	var alvo := ninho + Vector3(sin(_tempo * 0.6) * 1.5, sin(_tempo * 1.7) * 0.3, 0.0)
	global_position = global_position.move_toward(alvo, Ajustes.VELOCIDADE_DE_VOLTA_DOS_VOADORES * delta)


## A faixa inteira na altura do grifo, até a borda para onde ele vai investir.
func _fim_da_linha() -> Vector3:
	var lado := signf(_ponto.x - global_position.x)
	return Vector3((lado if lado != 0.0 else 1.0) * Ajustes.LIMITE_LATERAL, centro().y, 0.0)


## A faixa tem a altura do corpo do grifo (a colisão): é por onde a investida passa.
func _largura_da_faixa() -> float:
	var forma := ($Colisao as CollisionShape3D).shape as SphereShape3D
	return forma.radius * 2.0 if forma != null else 1.7


func _cor_do_estouro() -> Color:
	return Paleta.TERRACOTA_CLARA
