extends WorldEnvironment
## Clima da subida (G-031, Grécia estilizada; proposta G-043): a luz, a luz ambiente, a névoa e as
## partículas mudam com a altura, sem corte de fase, pelas paradas de Paleta: do amanhecer morno
## de Creta ao dourado perto do Sol. A luz não passa de ENERGIA_DA_LUZ_NO_CEU e o tonemap (Filmic)
## segura os claros: é o que acabou com o estouro de branco das fases altas. O brilho (bloom)
## cresce pouco no fim. Liga/desliga: PALETA_POR_CENARIO, LUZ_ESQUENTA_NA_SUBIDA,
## BLOOM_PERTO_DO_CEU e PARTICULAS_AMBIENTE, em Ajustes.

@export var sol: DirectionalLight3D
@export var particulas: CPUParticles3D

## Brilho (glow) somado por fora: a explosão do olhar do Sol, na batalha do chefe (LuzESombra).
var brilho_extra := 0.0
var _brilho_da_subida := 0.0
var _eclipse := 0.0
var _altura := 0.0


func _ready() -> void:
	environment = environment.duplicate()
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_white = Ajustes.BRANCO_DO_TONEMAP
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_energy = Ajustes.ENERGIA_DA_LUZ_AMBIENTE
	environment.fog_enabled = Ajustes.PALETA_POR_CENARIO
	environment.fog_density = Ajustes.DENSIDADE_DA_NEVOA
	environment.fog_sky_affect = 0.0
	environment.adjustment_enabled = Ajustes.PALETA_POR_CENARIO
	environment.adjustment_saturation = Ajustes.SATURACAO
	environment.adjustment_contrast = Ajustes.CONTRASTE
	environment.glow_enabled = Ajustes.BLOOM_PERTO_DO_CEU or Ajustes.BLOOM_NA_EXPLOSAO
	environment.glow_hdr_threshold = Ajustes.LIMIAR_DO_BLOOM
	if sol != null:
		sol.shadow_enabled = Ajustes.SOMBRAS_DO_MUNDO
		sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sol.directional_shadow_max_distance = 40.0
		sol.shadow_blur = 0.6
		sol.shadow_bias = 0.06
		sol.shadow_normal_bias = 1.5
		sol.shadow_opacity = Ajustes.OPACIDADE_DAS_SOMBRAS_DO_MUNDO
		sol.shadow_caster_mask = sol.light_cull_mask   # as caixas de sombra do chefe (camada 11) não entram aqui
	if particulas != null:
		particulas.amount = Ajustes.QUANTIDADE_DE_PARTICULAS_AMBIENTE
		particulas.emitting = Ajustes.PARTICULAS_AMBIENTE
	atualizar(0.0)


## O eclipse da batalha do chefe (decisão E): 0 = dia, 1 = noite.
func definir_eclipse(quanto: float) -> void:
	_eclipse = clampf(quanto, 0.0, 1.0)
	atualizar(_altura)


## Chamado pela cena do jogo a cada quadro, com a maior altura alcançada.
func atualizar(altura: float) -> void:
	_altura = altura
	var fator := clampf(altura / Ajustes.ALTURA_DO_CEU, 0.0, 1.0)
	if Ajustes.PALETA_POR_CENARIO:
		environment.fog_light_color = Paleta.por_altura(Paleta.NEVOA, fator)
		environment.ambient_light_color = Paleta.por_altura(Paleta.LUZ_AMBIENTE, fator)
	if sol != null:
		sol.light_color = Paleta.por_altura(Paleta.LUZ, fator) if Ajustes.PALETA_POR_CENARIO else Color.WHITE
		sol.light_energy = lerpf(Ajustes.ENERGIA_DA_LUZ_NO_CHAO, Ajustes.ENERGIA_DA_LUZ_NO_CEU, fator) \
			if Ajustes.LUZ_ESQUENTA_NA_SUBIDA else Ajustes.ENERGIA_DA_LUZ_NO_CHAO
	if Ajustes.BLOOM_PERTO_DO_CEU:
		_brilho_da_subida = Ajustes.BLOOM_NO_CEU * smoothstep(Ajustes.BLOOM_COMECA_EM, 1.0, fator)
	environment.glow_intensity = _brilho_da_subida + brilho_extra
	# eclipse (batalha do chefe): a luz do mundo baixa; o que brilha é o Senhor do Sol e os golpes
	environment.ambient_light_energy = Ajustes.ENERGIA_DA_LUZ_AMBIENTE * (1.0 - 0.35 * _eclipse)
	environment.fog_light_energy = 1.0 - 0.7 * _eclipse
	if sol != null:
		sol.light_energy *= 1.0 - 0.45 * _eclipse
	if particulas != null and Ajustes.PARTICULAS_AMBIENTE:
		particulas.color = Paleta.por_altura(Paleta.PARTICULAS, fator)
