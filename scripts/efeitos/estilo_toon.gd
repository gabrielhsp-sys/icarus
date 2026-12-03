class_name EstiloToon
extends RefCounted
## Aplica o toon shading e o contorno a todas as malhas de um nó (e dos filhos). Lê a cor e a
## textura do material original; se o NOME do material for da paleta ("marmore", "terracota",
## "bronze"…), a cor vem de Paleta.MATERIAIS: é assim que os modelos seguem a paleta única
## (G-031) sem a cor ficar gravada no .glb. Personagens (Ícaro, inimigos) pedem um contorno mais
## grosso com `personagem()`: o traço de nanquim é a assinatura do estilo.
## Ficam como estão: materiais sem sombra (os itens de poder 2D, por exemplo) e malhas com
## material_override (que já escolheram o próprio material).
## Liga/desliga: Ajustes.TOON_E_CONTORNO.

const SHADER_TOON := preload("res://assets/shaders/toon.gdshader")
const SHADER_CONTORNO := preload("res://assets/shaders/contorno.gdshader")

static var _cache := {}


## contorno e espessura: a borda (G-028: a elite tem borda dourada e mais grossa).
## `nevoa` e `quanto`: mistura a cor com a da névoa (o cenário de fundo, longe); com espessura 0
## não há contorno (o traço é de quem está no plano do jogo).
static func aplicar(raiz: Node, contorno := Paleta.CONTORNO, espessura := Ajustes.ESPESSURA_DO_CONTORNO,
		nevoa := Color.WHITE, quanto := 0.0) -> void:
	if not Ajustes.TOON_E_CONTORNO or raiz == null:
		return
	var malhas: Array = raiz.find_children("*", "MeshInstance3D", true, false)
	if raiz is MeshInstance3D:
		malhas.append(raiz)
	for malha: MeshInstance3D in malhas:
		if malha.mesh == null or malha.material_override != null:
			continue
		for superficie in malha.mesh.get_surface_count():
			var original := malha.get_active_material(superficie)
			if original is StandardMaterial3D and original.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
				# Sem sombreamento (chamas, moedas, barras): fica como é, mas com a cor da paleta pelo nome.
				if Paleta.MATERIAIS.has(original.resource_name):
					malha.set_surface_override_material(superficie, _sem_sombra_da_paleta(original))
				continue
			var cor := Color.WHITE
			var textura: Texture2D = null
			if original is StandardMaterial3D:
				textura = original.albedo_texture
				cor = Paleta.do_material(original.resource_name, original.albedo_color)
			malha.set_surface_override_material(superficie, material_da_cor(cor.lerp(nevoa, quanto), textura, contorno, espessura))


## Um material toon (com o contorno como segunda passada) por cor e textura, compartilhado.
## A cópia de um material sem sombreamento com a cor da paleta, uma por material de origem e
## guardada: um material novo por objeto era solto junto com o objeto, e o motor acusava
## "material is null" ao apagar a flecha, o altar ou a dracma.
static func _sem_sombra_da_paleta(original: StandardMaterial3D) -> StandardMaterial3D:
	var chave := "plano:" + (original.resource_path if original.resource_path != "" else str(original.get_instance_id()))
	if not _cache.has(chave):
		var pintado := original.duplicate() as StandardMaterial3D
		pintado.albedo_color = Color(Paleta.do_material(original.resource_name, original.albedo_color), original.albedo_color.a)
		_cache[chave] = pintado
	return _cache[chave]


## Personagens: o mesmo estilo, com o contorno de personagem (mais grosso que o do cenário).
static func personagem(raiz: Node, contorno := Paleta.CONTORNO) -> void:
	aplicar(raiz, contorno, Ajustes.ESPESSURA_DO_CONTORNO_DOS_PERSONAGENS)


static func material_da_cor(cor: Color, textura: Texture2D = null, cor_do_contorno := Paleta.CONTORNO,
		espessura := Ajustes.ESPESSURA_DO_CONTORNO) -> ShaderMaterial:
	var chave := cor.to_html() + (str(textura.get_rid()) if textura != null else "") + cor_do_contorno.to_html() + str(espessura)
	if _cache.has(chave):
		return _cache[chave]
	var toon := ShaderMaterial.new()
	toon.shader = SHADER_TOON
	toon.set_shader_parameter("cor", cor)
	if textura != null:
		toon.set_shader_parameter("textura", textura)
	toon.set_shader_parameter("faixas", Ajustes.FAIXAS_DE_SOMBRA)
	toon.set_shader_parameter("sombra_minima", Ajustes.SOMBRA_MINIMA)
	toon.set_shader_parameter("cor_da_sombra", Paleta.SOMBRA_DO_TOON)
	toon.set_shader_parameter("borda_de_luz", Ajustes.BORDA_DE_LUZ)
	if espessura > 0.0:
		var contorno := ShaderMaterial.new()
		contorno.shader = SHADER_CONTORNO
		contorno.set_shader_parameter("cor", cor_do_contorno)
		contorno.set_shader_parameter("espessura", espessura)
		toon.next_pass = contorno
	_cache[chave] = toon
	return toon
