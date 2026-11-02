class_name Alvo
extends RefCounted
## Para onde um inimigo olha (G-028): o boneco de cera (grupo "isca") mais perto, dentro do
## alcance, atrai os inimigos no lugar de Ícaro por alguns segundos.

const GRUPO_DA_ISCA := "isca"


## A isca mais perto de `de`, a até `alcance` metros, ou null.
static func isca_perto(arvore: SceneTree, de: Vector3, alcance: float) -> Node3D:
	var melhor: Node3D = null
	var distancia := alcance
	for isca in arvore.get_nodes_in_group(GRUPO_DA_ISCA):
		var d := de.distance_to((isca as Node3D).global_position)
		if d <= distancia:
			distancia = d
			melhor = isca
	return melhor
