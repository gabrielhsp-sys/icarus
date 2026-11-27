class_name CameraDaSubida
extends Camera3D
## Câmera em perspectiva (G-014) que acompanha a subida de Ícaro e nunca desce.
## Na arena do Senhor do Sol (2026-11-17, item 5: pular muito escondia o chão), `na_arena` liga
## outro jeito: a câmera fica um pouco mais longe e enquadra pelo "piso" (o chão da arena nas fases
## 1 a 3; na ascensão, a última plataforma em que Ícaro pisou), com MARGEM_DO_CHAO_NA_ARENA de folga
## embaixo, por mais que Ícaro pule; sobe e desce suave quando o piso muda (passo_na_arena).
## Apresentação (provisória, com liga/desliga em Ajustes): olha um pouco à frente quando Ícaro
## sobe, treme por "trauma" (Efeitos.tremer) e abre o campo de visão no impulso.
## A antecipação e o tremor mexem só em h_offset/v_offset (deslocam a imagem). A posição da
## câmera, usada para decidir a queda e gerar as plataformas, é a mesma com ou sem efeito.
## No Voo de Ouro (decisão 3 de 2026-11-27), `atras_de` liga o terceiro jeito: a câmera vai, sem
## corte, de lado para trás de Ícaro (CAMERA_ATRAS_NO_VOO), olhando para o fundo (−z), onde está o
## coração; o Sol e as partes dele são planos virados para +z e continuam de frente.

@export var alvo: Node3D
var na_arena := false
var piso := 0.0                 ## na arena: a altura que nunca sai da tela (a batalha atualiza)
var atras_de: Node3D            ## no voo de ouro: a câmera segue atrás deste nó (Ícaro)

var _trauma := 0.0
var _fov_extra := 0.0
var _antecipacao := 0.0
var _ruido := FastNoiseLite.new()
var _tempo := 0.0


func _ready() -> void:
	projection = Camera3D.PROJECTION_PERSPECTIVE
	fov = Ajustes.CAMPO_DE_VISAO_DA_CAMERA
	position = Vector3(0.0, Ajustes.CAMERA_ACIMA_DE_ICARO, Ajustes.DISTANCIA_DA_CAMERA)
	_ruido.frequency = Ajustes.FREQUENCIA_DO_TREMOR
	Efeitos.trauma_somado.connect(func(quanto: float) -> void: _trauma = minf(1.0, _trauma + quanto))
	Efeitos.fov_extra_somado.connect(func(graus: float) -> void: _fov_extra = maxf(_fov_extra, graus))


func _physics_process(delta: float) -> void:
	if alvo == null:
		return
	if atras_de != null:
		var suave := 1.0 - exp(-Ajustes.SUAVIDADE_DA_CAMERA_NO_VOO * delta)
		position = position.lerp(atras_de.global_position + Ajustes.CAMERA_ATRAS_NO_VOO, suave)
		rotation.x = lerpf(rotation.x, Ajustes.INCLINACAO_DA_CAMERA_NO_VOO, suave)
		_antecipacao = 0.0
		return
	if na_arena:
		position.z = Ajustes.DISTANCIA_DA_CAMERA_NA_ARENA
		position.y = passo_na_arena(position.y, piso, meia_altura_na_arena(), delta)
		_antecipacao = 0.0
		return
	var desejada := alvo.global_position.y + Ajustes.CAMERA_ACIMA_DE_ICARO
	var olhar_a_frente := 0.0
	if Ajustes.ANTECIPACAO_DA_CAMERA and alvo is CharacterBody3D:
		olhar_a_frente = maxf(0.0, (alvo as CharacterBody3D).velocity.y) * Ajustes.ANTECIPACAO
	_antecipacao = lerpf(_antecipacao, olhar_a_frente, 1.0 - exp(-Ajustes.SUAVIDADE_DA_ANTECIPACAO * delta))
	if desejada > position.y:
		position.y = lerpf(position.y, desejada, 1.0 - exp(-Ajustes.SUAVIDADE_DA_CAMERA * delta))


func _process(delta: float) -> void:
	_tempo += delta
	_trauma = maxf(0.0, _trauma - Ajustes.QUEDA_DO_TRAUMA * delta)
	var tremor := _trauma * _trauma * Ajustes.TREMOR_MAXIMO
	h_offset = _ruido.get_noise_2d(_tempo * 60.0, 0.0) * tremor
	v_offset = _ruido.get_noise_2d(0.0, _tempo * 60.0) * tremor + _antecipacao
	_fov_extra = maxf(0.0, _fov_extra - Ajustes.QUEDA_DO_FOV_EXTRA * delta)
	var fov_da_velocidade := 0.0
	if Ajustes.FOV_NO_IMPULSO and Partida.poderes.ativo() == Poderes.Tipo.VELOCIDADE:
		fov_da_velocidade = Ajustes.FOV_EXTRA_NA_VELOCIDADE
	var fov_desejado := Ajustes.CAMPO_DE_VISAO_DA_CAMERA + maxf(_fov_extra, fov_da_velocidade)
	fov = lerpf(fov, fov_desejado, 1.0 - exp(-Ajustes.SUAVIDADE_DO_FOV * delta))


## Metade da altura que a câmera da arena mostra no plano do jogo (z = 0).
static func meia_altura_na_arena() -> float:
	return Ajustes.DISTANCIA_DA_CAMERA_NA_ARENA * tan(deg_to_rad(Ajustes.CAMPO_DE_VISAO_DA_CAMERA / 2.0))


## Um passo da câmera da arena: corre (suave) para a altura que deixa o `piso` MARGEM_DO_CHAO_NA_ARENA
## acima da borda de baixo da tela, sem passar dela para cima. Com `delta` 0, vai direto.
static func passo_na_arena(camera_y: float, piso_y: float, meia_altura: float, delta: float) -> float:
	var alvo_y := piso_y + meia_altura - Ajustes.MARGEM_DO_CHAO_NA_ARENA
	if delta <= 0.0:
		return alvo_y
	var seguido := lerpf(camera_y, alvo_y, 1.0 - exp(-Ajustes.SUAVIDADE_DA_CAMERA * delta))
	return minf(seguido, alvo_y) if camera_y <= alvo_y else seguido


## Altura da borda de baixo da tela, no plano do jogo (z = 0), com o campo de visão normal.
func borda_de_baixo() -> float:
	return position.y - position.z * tan(deg_to_rad(Ajustes.CAMPO_DE_VISAO_DA_CAMERA / 2.0))
