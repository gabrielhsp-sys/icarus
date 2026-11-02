class_name Fenix
extends Harpia
## Fênix (Céu, G-028): 4 flechas e renasce uma vez com 2 (VidaDoInimigo). Mergulha como a
## harpia, com aviso, mas vê Ícaro na luz ou na sombra.


func _ve() -> bool:
	return global_position.distance_to(_ponto) <= _alcance()


func _alcance() -> float:
	return Ajustes.ALCANCE_DA_FENIX


func _cor_do_estouro() -> Color:
	return Color(1.0, 0.45, 0.08)
