class_name Solido
extends RefCounted
## O que para flecha (G-029): plataformas, colunas, torres. Atirar de baixo e acertar quem está em
## cima da plataforma é roubado. Plataforma é sólida para Ícaro por cima; coluna e torre ficam só
## na camada SOLIDOS, em que Ícaro não colide (ele passa na frente delas).
## Cada flecha olha o caminho do próximo quadro com um raio, antes de andar: o contato de área só
## avisa depois de a flecha ter entrado, e numa plataforma fina ela já estaria tocando o inimigo.

const CAMADA_DAS_PLATAFORMAS := 2     ## camada 2 do projeto
const CAMADA_DOS_SOLIDOS := 32        ## camada 6 do projeto


## Põe em `dono` um corpo sólido, centro e tamanho no local do dono (x, y). Atravessa o plano do
## jogo em z, seja qual for o z do dono (a coluna fica um pouco atrás).
static func anexar(dono: Node3D, centro: Vector2, tamanho: Vector2) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	corpo.name = "Solido"
	corpo.collision_layer = CAMADA_DOS_SOLIDOS
	corpo.collision_mask = 0
	var forma := BoxShape3D.new()
	forma.size = Vector3(tamanho.x, tamanho.y, 2.0)
	var colisao := CollisionShape3D.new()
	colisao.shape = forma
	corpo.add_child(colisao)
	corpo.position = Vector3(centro.x, centro.y, -dono.position.z)
	dono.add_child(corpo)
	return corpo


## O ponto em que a flecha de `de` a `ate` bate em algo sólido, ou null. Começar dentro de uma
## plataforma conta como bater (a cabeça de Ícaro atravessando-a por baixo); dentro de uma coluna,
## não (Ícaro em pé na frente da coluna atira normalmente).
static func no_caminho(mundo: World3D, de: Vector3, ate: Vector3) -> Variant:
	var espaco := mundo.direct_space_state
	var raio := PhysicsRayQueryParameters3D.create(de, ate, CAMADA_DAS_PLATAFORMAS)
	raio.hit_from_inside = true
	var batida := espaco.intersect_ray(raio)
	if batida.is_empty():
		raio = PhysicsRayQueryParameters3D.create(de, ate, CAMADA_DOS_SOLIDOS)
		batida = espaco.intersect_ray(raio)
	return batida.get("position")
