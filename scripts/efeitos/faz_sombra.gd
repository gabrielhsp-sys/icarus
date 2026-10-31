class_name FazSombra
extends MeshInstance3D
## Uma coisa que faz sombra (plataforma, coluna, nuvem, escudo de bronze): uma caixa invisível
## que só projeta sombra, da luz do Sol, no fundo de luz e sombra. A mesma caixa vai para o
## teste de sombra (Sombra.na_sombra). Como a luz do Sol não tem componente em z (ela corre
## paralela ao fundo) e a caixa atravessa o plano do jogo e o fundo, a sombra que aparece na
## tela é exatamente a que o teste calcula: nada mais projeta sombra no fundo.

const GRUPO := "faz_sombra"
const CAMADA_DO_SOL := 11            ## camada de desenho que só a luz do Sol enxerga
const FRENTE := 1.0                  ## a caixa vai de z = FRENTE até atrás do fundo

var tamanho := Vector2.ONE           ## largura e altura da caixa, em metros
var ligada := true


## Põe uma caixa de sombra em `dono`, com o centro em `centro` (x, y locais do dono).
static func anexar(dono: Node3D, centro: Vector2, tamanho_: Vector2) -> FazSombra:
	var sombra := FazSombra.new()
	sombra.name = "FazSombra"
	sombra.tamanho = tamanho_
	sombra.position = Vector3(centro.x, centro.y, 0.0)
	dono.add_child(sombra)
	return sombra


## As caixas de todas as coisas ligadas que fazem sombra, no mundo.
static func caixas(arvore: SceneTree) -> Array:
	var lista := []
	for no in arvore.get_nodes_in_group(GRUPO):
		var sombra := no as FazSombra
		if sombra.ligada and sombra.is_inside_tree():
			lista.append(sombra.caixa())
	return lista


func _ready() -> void:
	add_to_group(GRUPO)
	var atras := Ajustes.PROFUNDIDADE_DO_FUNDO_DE_SOMBRA - 1.0
	var profundidade := FRENTE - atras
	var malha := BoxMesh.new()
	malha.size = Vector3(tamanho.x, tamanho.y, profundidade)
	mesh = malha
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	layers = 1 << (CAMADA_DO_SOL - 1)
	# O centro em z fica no meio da caixa no mundo, seja qual for o z do dono (a coluna fica atrás).
	position.z = (FRENTE + atras) / 2.0 - get_parent().global_position.z


func desligar() -> void:
	ligada = false
	visible = false


## A caixa no mundo (acompanha a plataforma móvel).
func caixa() -> AABB:
	var meia := (mesh as BoxMesh).size / 2.0
	return global_transform * AABB(-meia, meia * 2.0)
