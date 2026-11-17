class_name SenhorDoSol
extends Node3D
## O Senhor do Sol na cena (decisão E de 2026-11-16): a figura colossal de luz atrás da arena e as
## quatro partes (ParteDoSol): a máscara de Hélios em cima, as duas mãos dos lados e o coração no
## peito, com a casca. A origem deste nó é o coração. Não decide nada: a batalha (BatalhaDoSol)
## lê as regras (ChefeSol) e manda aqui o que mostrar. Movimento suave: o conjunto corre atrás do
## lugar pedido com atraso; crescer e voltar são curvas, não saltos.

signal flechado(parte: String)

const SEGUE := 1.2   ## 1/s: quanto o conjunto corre atrás do lugar pedido

var lugar := Vector3.ZERO     ## onde o coração quer ficar (no mundo)
var partes := {}              ## "mao_esq", "mao_dir", "mascara", "coracao" -> ParteDoSol
var _corpo: ParteDoSol
var _escala := 1.0


## Monta o corpo e as partes; `alvo` é para onde os olhos olham (Ícaro).
func montar(alvo: Node3D) -> void:
	_corpo = ParteDoSol.criar("corpo", 1.0)
	_corpo.lugar = Vector3(0.0, 2.0, 0.0)
	_corpo.position = _corpo.lugar
	add_child(_corpo)
	var lugares := {"mascara": Ajustes.LUGAR_DA_MASCARA, "coracao": Vector3.ZERO,
		"mao_esq": Vector3(-Ajustes.LUGAR_DAS_MAOS.x, Ajustes.LUGAR_DAS_MAOS.y, 0.0), "mao_dir": Ajustes.LUGAR_DAS_MAOS}
	var tamanhos := {"mascara": Ajustes.TAMANHO_DA_MASCARA, "coracao": Ajustes.TAMANHO_DO_CORACAO,
		"mao_esq": Ajustes.TAMANHO_DA_MAO, "mao_dir": Ajustes.TAMANHO_DA_MAO}
	for nome: String in lugares:
		var parte := ParteDoSol.criar(nome, tamanhos[nome])
		parte.lugar = lugares[nome]
		parte.position = parte.lugar
		parte.alvo = alvo
		parte.flechado.connect(func(qual: String) -> void: flechado.emit(qual))
		add_child(parte)
		partes[nome] = parte
	position = lugar


func centro() -> Vector3:
	return Vector3(global_position.x, global_position.y, 0.0)


## O olho da máscara (de onde sai o raio da morte).
func olho_da_mascara() -> Vector3:
	return (partes["mascara"] as ParteDoSol).centro() + Vector3(0.0, 0.0, 0.0)


## A supernova: o Senhor do Sol cresce e queima (curva lenta).
func crescer(escala: float, tempo: float) -> void:
	var cresce := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	cresce.tween_method(_escalar, _escala, escala, tempo)
	for nome: String in partes:
		partes[nome].avisar()


func voltar_ao_tamanho(tempo: float) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).tween_method(_escalar, _escala, 1.0, tempo)


## Exausto (final secreto): a luz baixa e o coração fica aberto, pulsando devagar.
func definir_exausto(sim: bool) -> void:
	if _corpo != null:
		create_tween().tween_method(_corpo.definir_luz, 1.0 if sim else 0.45, 0.45 if sim else 1.0, 1.2)


## O eclipse (0 dia, 1 noite): a matéria que não brilha (contorno, bronze) escurece com o céu; a
## luz do Senhor do Sol, não.
func definir_eclipse(quanto: float) -> void:
	var tinta := Color.WHITE.lerp(Ajustes.TINTA_DO_ECLIPSE, clampf(quanto, 0.0, 1.0))
	for parte: ParteDoSol in partes.values():
		parte.definir_tinta(tinta)


func _escalar(valor: float) -> void:
	_escala = valor
	scale = Vector3.ONE * valor


func _process(delta: float) -> void:
	position = position.lerp(lugar, 1.0 - exp(-SEGUE * delta))
