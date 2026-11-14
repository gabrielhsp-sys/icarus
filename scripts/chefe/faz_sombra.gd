class_name FazSombra
extends MeshInstance3D
## A sombra de uma cobertura, só na batalha do chefe (G-030): uma caixa invisível que só projeta
## sombra, da luz do Sol, no fundo de luz e sombra. Quem a cria é LuzESombra, uma por Cobertura
## (plataforma, coluna, nuvem de Poseidon, escudo de bronze), com o tamanho da própria cobertura.
## Como a luz do Sol não tem componente em z (ela corre paralela ao fundo) e a caixa atravessa o
## plano do jogo e o fundo, a sombra que aparece na tela é a que o teste de sombra calcula: nada
## mais projeta sombra no fundo. Na subida não existe nenhuma.

const CAMADA_DO_SOL := 11            ## camada de desenho que só a luz do Sol enxerga

var _cobertura: Cobertura


## A sombra da cobertura (uma só por cobertura).
static func para(cobertura: Cobertura) -> FazSombra:
	var existente := cobertura.get_node_or_null("FazSombra") as FazSombra
	if existente != null:
		return existente
	var sombra := FazSombra.new()
	sombra.name = "FazSombra"
	sombra._cobertura = cobertura
	var malha := BoxMesh.new()
	malha.size = Vector3(cobertura.tamanho.x, cobertura.tamanho.y, Cobertura.FRENTE - Cobertura.ATRAS)
	sombra.mesh = malha
	sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	sombra.layers = 1 << (CAMADA_DO_SOL - 1)
	sombra.position.z = (Cobertura.FRENTE + Cobertura.ATRAS) / 2.0
	cobertura.add_child(sombra)
	return sombra


func _process(_delta: float) -> void:
	visible = _cobertura.ligada
