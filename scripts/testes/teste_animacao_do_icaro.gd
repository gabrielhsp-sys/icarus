extends CasoDeTeste
## Os clipes do Ícaro animado (assets/models/icaro_animado.glb, 2026-11-26): o Idle toca sempre; o
## pulo e o arco tocam por cima só nos ossos de cada um. O quadril e as asas ficam sempre com o Idle:
## nos clipes de pulo e de arco o quadril vem 4,7 m para o lado (como o arquivo veio) e as asas
## pararam no primeiro segundo do Idle.


func teste_o_pulo_so_mexe_nas_pernas() -> void:
	verdadeiro(not AnimacaoDoIcaro.OSSOS_DO_PULO.is_empty(), "o pulo tem ossos")
	for osso: String in AnimacaoDoIcaro.OSSOS_DO_PULO:
		verdadeiro(osso.contains("Leg") or osso.contains("Foot") or osso.contains("Toe"), "%s é da perna" % osso)


func teste_o_arco_so_mexe_nos_bracos() -> void:
	verdadeiro(not AnimacaoDoIcaro.OSSOS_DO_ARCO.is_empty(), "o arco tem ossos")
	for osso: String in AnimacaoDoIcaro.OSSOS_DO_ARCO:
		verdadeiro(osso.contains("Shoulder") or osso.contains("Arm") or osso.contains("Hand"), "%s é do braço" % osso)


func teste_quadril_e_asas_ficam_com_o_idle() -> void:
	for osso: String in AnimacaoDoIcaro.OSSOS_DO_PULO + AnimacaoDoIcaro.OSSOS_DO_ARCO:
		verdadeiro(not osso in ["mixamorig_Hips", "Wing_R", "wing_L"], "%s não entra nos filtros" % osso)
