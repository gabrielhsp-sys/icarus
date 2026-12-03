class_name Cobertura
extends Node3D
## Cobertura (docs/REWORK.md, glossário): a caixa de uma coisa que fica no caminho de um perigo
## que vem em linha reta: plataforma, coluna, a nuvem de Poseidon, o escudo de bronze. Tapa a visão
## dos guardas, abriga do raio de Zeus e é onde o gancho se prende. Não depende de luz: na subida
## não há sombra (G-030). Na batalha do chefe, LuzESombra faz cada cobertura projetar sombra
## (FazSombra) e usa as mesmas caixas no teste de sombra.

const GRUPO := "cobertura"
const FRENTE := 1.0      ## a caixa vai de z = FRENTE (na frente do plano do jogo)...
const ATRAS := -3.0      ## ...até z = ATRAS (atrás do fundo de luz e sombra do chefe)

var tamanho := Vector2.ONE   ## largura e altura, em metros
var ligada := true


## Põe uma cobertura em `dono`, com o centro em `centro` (x, y locais do dono).
static func anexar(dono: Node3D, centro: Vector2, tamanho_: Vector2) -> Cobertura:
	var cobertura := Cobertura.new()
	cobertura.name = "Cobertura"
	cobertura.tamanho = tamanho_
	cobertura.position = Vector3(centro.x, centro.y, 0.0)
	dono.add_child(cobertura)
	return cobertura


## As caixas de todas as coberturas ligadas, no mundo.
static func caixas(arvore: SceneTree) -> Array:
	var lista := []
	for no in arvore.get_nodes_in_group(GRUPO):
		var cobertura := no as Cobertura
		if cobertura.ligada and cobertura.is_inside_tree():
			lista.append(cobertura.caixa())
	return lista


## Alguma caixa corta o caminho reto entre os dois pontos? `folga` engrossa as caixas no plano do
## jogo (x e y): a flecha do guarda tem espessura, e um raio fino passava raspando a quina de uma
## plataforma em que a flecha batia (G-027).
static func no_caminho(de: Vector3, ate: Vector3, caixas_: Array, folga := 0.0) -> bool:
	for caixa_: AABB in caixas_:
		var grossa := AABB(caixa_.position - Vector3(folga, folga, 0.0), caixa_.size + Vector3(2.0 * folga, 2.0 * folga, 0.0))
		if grossa.intersects_segment(de, ate) != null:
			return true
	return false


func _ready() -> void:
	add_to_group(GRUPO)
	# A caixa fica centrada no plano do jogo, seja qual for o z do dono (a coluna fica atrás).
	position.z = -get_parent().global_position.z


func desligar() -> void:
	ligada = false


func ligar() -> void:
	ligada = true


## A caixa no mundo (acompanha a plataforma móvel).
func caixa() -> AABB:
	var meia := Vector3(tamanho.x / 2.0, tamanho.y / 2.0, 0.0)
	var centro := global_position
	return AABB(Vector3(centro.x - meia.x, centro.y - meia.y, ATRAS), Vector3(tamanho.x, tamanho.y, FRENTE - ATRAS))
