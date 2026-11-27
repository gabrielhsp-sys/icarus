class_name Flecha
extends Area3D
## Flecha disparada por Ícaro. Anda em linha reta; o inimigo atingido perde uma flecha de vida
## (G-008, G-027) ou, com escudo, bloqueia a que vem de frente. Para no que é sólido (G-029, Solido).

const PONTA := 0.4   ## do centro da flecha até a ponta
const COR_DA_BATIDA := Color(Paleta.NUVEM, 0.85)

var _direcao := Vector3.UP
var _vida := 0.0
var _atingidos: Array = []
var _velocidade := Ajustes.VELOCIDADE_DA_FLECHA
var _quicou := false   ## bateu num escudo: volta sem ferir ninguém   ## Flecha de Ártemis (G-028): a flecha atravessa, cada inimigo uma vez


## O quique no escudo do guarda (2026-11-26): volta para o lado de onde veio, subindo um pouco.
static func quique(direcao: Vector3) -> Vector3:
	return (Vector3(-direcao.x, direcao.y, 0.0) + Vector3(0.0, Ajustes.SUBIDA_DO_QUIQUE, 0.0)).normalized()


func lancar(saida: Vector3, direcao: Vector3) -> void:
	global_position = saida
	_direcao = direcao
	rotation.z = atan2(direcao.y, direcao.x)


func _ready() -> void:
	area_entered.connect(_ao_tocar)
	EstiloToon.aplicar($Visual)
	$Rastro.emitting = Ajustes.RASTRO_NA_FLECHA


func _physics_process(delta: float) -> void:
	var passo := _direcao * _velocidade * delta
	var batida: Variant = Solido.no_caminho(get_world_3d(), global_position, global_position + passo + _direcao * PONTA)
	if batida != null:
		Efeitos.poeira(batida, COR_DA_BATIDA)
		queue_free()
		return
	position += passo
	_vida += delta
	if _vida > Ajustes.DURACAO_DA_FLECHA:
		queue_free()


func _ao_tocar(area: Area3D) -> void:
	if _quicou:
		return
	if area.is_in_group(Inimigo.GRUPO) and not area in _atingidos:
		_atingidos.append(area)
		if Partida.bencaos.tem(Bencaos.Deus.ZEUS):
			_raio_de_zeus(area)
		if area.has_method("bloqueia") and area.bloqueia(_direcao):
			area.atingido(_direcao)   # o guarda toca o som do bronze e solta as faíscas; não perde vida
			_quicar()
			return
		area.atingido(_direcao)
		if not Partida.bencaos.tem(Bencaos.Deus.FLECHA_DE_ARTEMIS):
			queue_free()


## Bateu no escudo do guarda (decisão 3): volta subindo, mais devagar, e some logo.
func _quicar() -> void:
	_quicou = true
	_direcao = quique(_direcao)
	_velocidade *= Ajustes.VELOCIDADE_DO_QUIQUE
	rotation.z = atan2(_direcao.y, _direcao.x)
	_vida = maxf(_vida, Ajustes.DURACAO_DA_FLECHA - Ajustes.TEMPO_DO_QUIQUE)


## Zeus: o raio pula do inimigo atingido para o mais próximo, e daí para o próximo, até
## SALTOS_DO_RAIO_DE_ZEUS inimigos a mais, cada salto até ALCANCE_DO_RAIO_DE_ZEUS metros.
func _raio_de_zeus(primeiro: Node3D) -> void:
	var atingidos := [primeiro]
	var de := primeiro.global_position
	for i in Ajustes.SALTOS_DO_RAIO_DE_ZEUS:
		var proximo: Node3D = null
		var melhor := Ajustes.ALCANCE_DO_RAIO_DE_ZEUS
		for inimigo in get_tree().get_nodes_in_group(Inimigo.GRUPO):
			if inimigo in atingidos:
				continue
			var distancia := de.distance_to(inimigo.global_position)
			if distancia < melhor:
				melhor = distancia
				proximo = inimigo
		if proximo == null:
			break
		Efeitos.raio(de, proximo.global_position)
		atingidos.append(proximo)
		de = proximo.global_position
	if atingidos.size() > 1:
		Sons.tocar("raio")
	for inimigo in atingidos.slice(1):
		inimigo.atingido()
