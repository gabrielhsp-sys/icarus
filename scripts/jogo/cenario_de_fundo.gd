class_name CenarioDeFundo
extends Node3D
## Cenário 3D atrás do plano do jogo (G-031, proposta G-043): ilhas de ruína com oliveiras,
## ciprestes, ânforas, colunas e templos em Creta e na Cidade; rochas com ciprestes na Subida;
## nuvens nas Nuvens e no Céu. Só enfeite: fica longe atrás (z negativo), não colide, não tapa
## visão, não é cobertura. Para não se confundir com as plataformas do jogo, é maior, fica longe,
## não tem contorno e tem a cor puxada para a névoa da altura (perspectiva atmosférica). O sorteio é por faixa de altura, com semente própria: não mexe no
## sorteio da partida (a dificuldade não muda). Liga/desliga: Ajustes.CENARIO_DE_FUNDO.

const FAIXA := 13.0          ## metros de altura entre uma ilha e a próxima
const PASTA := "res://assets/models/grecia/"
const MODELOS := {
	"oliveira": preload("res://assets/models/grecia/oliveira.glb"),
	"cipreste": preload("res://assets/models/grecia/cipreste.glb"),
	"anfora": preload("res://assets/models/grecia/anfora.glb"),
	"coluna": preload("res://assets/models/grecia/coluna.glb"),
	"templo": preload("res://assets/models/grecia/templo.glb"),
	"nuvem": preload("res://assets/models/grecia/nuvem.glb"),
}
## O que pode ficar em cima de uma ilha, por fase (Creta … Céu); vazio = só nuvens.
const ENFEITES_POR_FASE := [
	["oliveira", "oliveira", "cipreste", "anfora", "coluna"],
	["templo", "coluna", "coluna", "anfora", "oliveira"],
	["cipreste", "cipreste", "coluna"],
	[],
	[],
]

var _proxima := 0


## Chamado pela cena do jogo a cada quadro, com a altura da câmera e da borda de baixo.
func atualizar(altura_da_camera: float, borda_de_baixo: float) -> void:
	if not Ajustes.CENARIO_DE_FUNDO:
		return
	var limite := altura_da_camera + Ajustes.ALCANCE_DA_GERACAO_ACIMA + 8.0
	_proxima = maxi(_proxima, floori((borda_de_baixo - 20.0) / FAIXA))
	while _proxima * FAIXA < limite and _proxima * FAIXA < Ajustes.ALTURA_DO_CEU + 30.0:
		_criar(_proxima)
		_proxima += 1
	for filho in get_children():
		if (filho as Node3D).position.y < borda_de_baixo - 25.0:
			filho.queue_free()


func _criar(faixa: int) -> void:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash(faixa * 7919 + 104729)
	var altura := faixa * FAIXA + sorteio.randf_range(0.0, FAIXA * 0.6)
	var fase := clampi(floori(altura / (Ajustes.PEDACOS_POR_FASE * Pedacos.ALTURA)), 0, ENFEITES_POR_FASE.size() - 1)
	var lado := 1.0 if faixa % 2 == 0 else -1.0
	var longe := sorteio.randf_range(16.0, 30.0)
	var onde := Vector3(lado * sorteio.randf_range(11.0, 22.0) * (1.0 + longe / 40.0), altura, -longe)
	var enfeites: Array = ENFEITES_POR_FASE[fase]
	var grupo := Node3D.new()
	grupo.position = onde
	if enfeites.is_empty():
		var nuvem: Node3D = MODELOS["nuvem"].instantiate()
		nuvem.scale = Vector3.ONE * sorteio.randf_range(2.6, 5.0)
		grupo.add_child(nuvem)
		if sorteio.randf() < 0.5:
			var outra: Node3D = MODELOS["nuvem"].instantiate()
			outra.scale = Vector3.ONE * sorteio.randf_range(1.6, 2.8)
			outra.position = Vector3(sorteio.randf_range(-8.0, 8.0), sorteio.randf_range(-3.0, 3.0), -2.5)
			grupo.add_child(outra)
	else:
		var escala := sorteio.randf_range(1.9, 2.8)
		grupo.add_child(_rochedo(escala, sorteio))
		var meia := 1.2 * escala
		var quantos := sorteio.randi_range(1, 3)
		for i in quantos:
			var nome: String = enfeites[sorteio.randi_range(0, enfeites.size() - 1)]
			var enfeite: Node3D = MODELOS[nome].instantiate()
			if nome == "templo":
				enfeite.scale = Vector3.ONE * 0.5 * escala / 1.9
				enfeite.position = Vector3(0.0, 0.0, -0.2)
				grupo.add_child(enfeite)
				break
			enfeite.position = Vector3(lerpf(-meia, meia, (i + 0.5) / quantos) + sorteio.randf_range(-0.3, 0.3), 0.0, sorteio.randf_range(-0.6, 0.3))
			enfeite.scale = Vector3.ONE * sorteio.randf_range(0.8, 1.15) * (0.75 if nome == "coluna" else 1.0)
			enfeite.rotation.y = sorteio.randf_range(-0.5, 0.5)
			grupo.add_child(enfeite)
	for malha: MeshInstance3D in grupo.find_children("*", "MeshInstance3D", true, false):
		malha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # enfeite longe não faz sombra no jogo
	add_child(grupo)
	var nevoa := Paleta.por_altura(Paleta.NEVOA, altura / Ajustes.ALTURA_DO_CEU)
	EstiloToon.aplicar(grupo, Paleta.CONTORNO, 0.0, nevoa, remap(longe, 16.0, 30.0, 0.5, 0.68))


## A base de uma ilha de fundo: um rochedo em cone invertido com um tapete de mato em cima. De
## propósito não é a laje de mármore das plataformas: nada no fundo pode parecer lugar de pisar.
func _rochedo(escala: float, sorteio: RandomNumberGenerator) -> Node3D:
	var rochedo := Node3D.new()
	var pedra := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 1.5 * escala
	cone.bottom_radius = 0.25 * escala
	cone.height = sorteio.randf_range(1.0, 1.7) * escala
	cone.radial_segments = 7
	cone.rings = 1
	cone.material = _material("pedra")
	pedra.mesh = cone
	pedra.position.y = -cone.height / 2.0 - 0.12
	pedra.rotation.y = sorteio.randf_range(0.0, TAU)
	rochedo.add_child(pedra)
	var mato := MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 1.5 * escala
	disco.bottom_radius = 1.56 * escala
	disco.height = 0.24
	disco.radial_segments = 7
	disco.rings = 1
	disco.material = _material("oliva")
	mato.mesh = disco
	mato.position.y = -0.12
	mato.rotation.y = pedra.rotation.y
	rochedo.add_child(mato)
	return rochedo


## Um material com o nome de uma cor da paleta (EstiloToon pinta pelo nome).
func _material(nome: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.resource_name = nome
	material.albedo_color = Paleta.MATERIAIS[nome]
	return material
