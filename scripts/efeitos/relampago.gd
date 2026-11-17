class_name Relampago
extends Node3D
## O raio de Zeus da tempestade da subida (2026-11-17; antes era a linha de 1 pixel de
## Efeitos.raio e uma coluna amarela de aviso): um relâmpago com forma (tronco quebrado, galhos que
## se abrem), miolo quase branco e brilho azul aditivo, que tremeluz e some, e um clarão
## (OmniLight3D) que acende a cena em volta e apaga. O aviso também mudou: uma nuvem escura se fecha
## no alto, no x do raio, clareando por dentro, e faíscas estalam no ponto onde ele vai cair
## (`avisar`). Só o desenho: quem decide se acertou é a Tempestade.
##
## O sorteio: o tronco usa exatamente os mesmos 14 `randf_range` do Efeitos.raio de antes, na mesma
## ordem, e o estouro no chão é o mesmo; os galhos e o detalhe saem de um gerador LOCAL semeado com
## esses números. Assim o gerador global (o mesmo das plataformas e inimigos da subida) é consumido
## igual a antes e a sonda da subida não muda.
## Liga/desliga junto com os outros raios: Ajustes.RAIO_DE_ZEUS_VISIVEL.

const SHADER := preload("res://assets/shaders/relampago.gdshader")
const SHADER_DA_NUVEM := preload("res://assets/shaders/nuvem_de_tempestade.gdshader")
const SHADER_DAS_FAISCAS := preload("res://assets/shaders/faiscas.gdshader")
const PASSOS := 8               ## pontos do tronco (como em Efeitos.raio)
const DESVIO := 0.35            ## o desvio sorteado de cada ponto (como em Efeitos.raio)
const ZIGUEZAGUE := 2.4         ## o desenho abre o desvio sorteado nisto (o golpe não muda)
const LARGURA := 0.9            ## metros da fita do tronco (o traço é ~1/5; o resto é brilho)
const GALHOS := 3
const DURACAO := 0.42           ## segundos até apagar
const ENERGIA_DO_CLARAO := 5.0  ## a luz do clarão (com "menos clarões" menor)
const ALCANCE_DO_CLARAO := 16.0
const TAMANHO_DA_NUVEM := Vector2(5.5, 3.2)
const TAMANHO_DAS_FAISCAS := 2.2

var _material: ShaderMaterial
var _luz: OmniLight3D


## Cria o relâmpago de `de` (o céu) até `ate` (o chão) na cena atual.
static func cair(de: Vector3, ate: Vector3) -> Relampago:
	var cena := (Engine.get_main_loop() as SceneTree).current_scene
	if cena == null or not Ajustes.RAIO_DE_ZEUS_VISIVEL:
		return null
	var tronco: Array[Vector3] = []
	var sorteados := PackedFloat32Array()
	for i in PASSOS + 1:
		var t := float(i) / PASSOS
		var ponto := de.lerp(ate, t)
		if i > 0 and i < PASSOS:
			var desvio := Vector3(randf_range(-DESVIO, DESVIO), randf_range(-DESVIO, DESVIO), 0.0)
			sorteados.append(desvio.x)
			sorteados.append(desvio.y)
			ponto += Vector3(desvio.x * ZIGUEZAGUE, desvio.y, 0.0)
		tronco.append(ponto)
	var relampago := Relampago.new()
	cena.add_child(relampago)
	relampago._montar(tronco, hash(sorteados))
	Efeitos.estouro(ate, Paleta.EGEU_CLARO, 12, 4.0)
	return relampago


## O aviso: a nuvem escura no alto (no x do raio) e as faíscas no ponto onde ele cai. Quem chama
## move os dois e passa o progresso (0 a 1) com `mostrar_aviso`.
static func avisar(pai: Node) -> Node3D:
	var aviso := Node3D.new()
	aviso.top_level = true
	pai.add_child(aviso)
	var semente := float(aviso.get_instance_id() % 97)
	var nuvem := _quadro("Nuvem", TAMANHO_DA_NUVEM, SHADER_DA_NUVEM, semente)
	(nuvem.material_override as ShaderMaterial).set_shader_parameter("escura", Color(Paleta.EGEU_FUNDO, 1.0))
	(nuvem.material_override as ShaderMaterial).set_shader_parameter("clara", Color(Paleta.EGEU_CLARO, 1.0))
	aviso.add_child(nuvem)
	var faiscas := _quadro("Faiscas", Vector2.ONE * TAMANHO_DAS_FAISCAS, SHADER_DAS_FAISCAS, semente)
	(faiscas.material_override as ShaderMaterial).set_shader_parameter("intensidade", Efeitos.forca_do_flash(1.6))
	(faiscas.material_override as ShaderMaterial).set_shader_parameter("cor", Color(Paleta.EGEU_CLARO, 1.0))
	aviso.add_child(faiscas)
	return aviso


static func mostrar_aviso(aviso: Node3D, x: float, ceu_y: float, chao_y: float, progresso: float) -> void:
	var nuvem := aviso.get_node("Nuvem") as MeshInstance3D
	var faiscas := aviso.get_node("Faiscas") as MeshInstance3D
	nuvem.global_position = Vector3(x, ceu_y, -0.6)
	faiscas.global_position = Vector3(x, chao_y, 0.4)
	for quadro: MeshInstance3D in [nuvem, faiscas]:
		(quadro.material_override as ShaderMaterial).set_shader_parameter("progresso", progresso)


static func _quadro(nome: String, tamanho: Vector2, shader: Shader, semente: float) -> MeshInstance3D:
	var quadro := MeshInstance3D.new()
	quadro.name = nome
	var malha := QuadMesh.new()
	malha.size = tamanho
	quadro.mesh = malha
	quadro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = shader
	material.render_priority = 2
	material.set_shader_parameter("semente", semente)
	quadro.material_override = material
	return quadro


func _montar(tronco: Array[Vector3], semente: int) -> void:
	var sorte := RandomNumberGenerator.new()
	sorte.seed = semente
	var tracos: Array = [[_detalhar(tronco, sorte, 0.18), LARGURA]]
	for g in GALHOS:
		# um galho sai de um ponto do terço de cima ao de baixo e desce abrindo para um lado
		var de: Vector3 = tronco[sorte.randi_range(2, PASSOS - 2)]
		var lado := -1.0 if sorte.randf() < 0.5 else 1.0
		var comprimento := sorte.randf_range(2.0, 4.5)
		var ate := de + Vector3(lado * comprimento * sorte.randf_range(0.5, 0.9), -comprimento, 0.0)
		var galho: Array[Vector3] = [de, de.lerp(ate, 0.5) + Vector3(sorte.randf_range(-0.4, 0.4), 0.0, 0.0), ate]
		tracos.append([_detalhar(galho, sorte, 0.14), LARGURA * 0.55])
	var malha := ImmediateMesh.new()
	malha.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for traco: Array in tracos:
		_fita(malha, traco[0], traco[1])
	malha.surface_end()
	_desenhar(malha)
	_luz = OmniLight3D.new()
	_luz.light_color = Paleta.EGEU_CLARO
	_luz.omni_range = ALCANCE_DO_CLARAO
	_luz.light_energy = 0.0
	_luz.shadow_enabled = false
	_luz.position = tronco[PASSOS] + Vector3(0.0, 1.5, 2.0)
	add_child(_luz)
	_apagar()


func _desenhar(malha: ImmediateMesh) -> void:
	var desenho := MeshInstance3D.new()
	desenho.mesh = malha
	desenho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.render_priority = 3
	_material.set_shader_parameter("miolo", Color(Paleta.LUZ_DO_AVISO, 1.0))
	_material.set_shader_parameter("corpo", Color(Paleta.EGEU_CLARO, 1.0))
	_material.set_shader_parameter("intensidade", Efeitos.forca_do_flash(2.2))
	desenho.material_override = _material
	add_child(desenho)


## O raio acende, tremeluz (dois lampejos) e apaga; o clarão acompanha.
func _apagar() -> void:
	var energia := Efeitos.forca_do_flash(ENERGIA_DO_CLARAO)
	var vida := create_tween()
	vida.tween_method(_forca.bind(energia), 1.0, 0.3, 0.06)
	vida.tween_method(_forca.bind(energia), 0.3, 1.0, 0.05)
	vida.tween_method(_forca.bind(energia), 1.0, 0.0, DURACAO - 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	vida.tween_callback(queue_free)


func _forca(valor: float, energia: float) -> void:
	_material.set_shader_parameter("forca", valor)
	_luz.light_energy = energia * valor


## Divide cada trecho ao meio duas vezes, empurrando o meio para o lado (o zigue-zague fino).
static func _detalhar(pontos: Array[Vector3], sorte: RandomNumberGenerator, quanto: float) -> Array[Vector3]:
	var atual := pontos
	for volta in 2:
		var novo: Array[Vector3] = [atual[0]]
		for i in range(1, atual.size()):
			var a: Vector3 = atual[i - 1]
			var b: Vector3 = atual[i]
			var meio := a.lerp(b, 0.5)
			var lado := Vector3(-(b - a).y, (b - a).x, 0.0).normalized()
			novo.append(meio + lado * sorte.randf_range(-1.0, 1.0) * a.distance_to(b) * quanto)
			novo.append(b)
		atual = novo
	return atual


## Uma fita de `largura` ao longo dos pontos, de frente para a câmera (plano xy).
static func _fita(malha: ImmediateMesh, pontos: Array[Vector3], largura: float) -> void:
	var total := 0.0
	for i in range(1, pontos.size()):
		total += pontos[i].distance_to(pontos[i - 1])
	var andado := 0.0
	for i in range(1, pontos.size()):
		var a: Vector3 = pontos[i - 1]
		var b: Vector3 = pontos[i]
		var lado := Vector3(-(b - a).y, (b - a).x, 0.0).normalized() * largura / 2.0
		# afina para a ponta
		var fa := lerpf(1.0, 0.45, andado / total)
		var u0 := andado / total
		andado += a.distance_to(b)
		var fb := lerpf(1.0, 0.45, andado / total)
		var u1 := andado / total
		for v: Array in [[a - lado * fa, Vector2(u0, 0.0)], [a + lado * fa, Vector2(u0, 1.0)], [b + lado * fb, Vector2(u1, 1.0)],
				[a - lado * fa, Vector2(u0, 0.0)], [b + lado * fb, Vector2(u1, 1.0)], [b - lado * fb, Vector2(u1, 0.0)]]:
			malha.surface_set_uv(v[1])
			malha.surface_add_vertex(v[0])
