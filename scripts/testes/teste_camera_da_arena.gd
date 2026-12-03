extends CasoDeTeste
## Item 5 de 2026-11-17 (Gabriel): na arena do Senhor do Sol, pular muito fazia a câmera subir, o
## chão sumir da tela e Ícaro "praticamente cair". Pedido: margem grande para baixo; o chão da arena
## e as lajes sempre na tela nas fases 1 a 3, por mais que Ícaro pule; na ascensão, a câmera
## acompanha a subida sem esconder a plataforma de onde ele saiu.

const MARGEM_PEDIDA := 2.0   ## metros: o chão fica pelo menos isto acima da borda de baixo da tela
const QUADRO := 1.0 / 60.0


## A câmera da arena não lê a altura de Ícaro (é por isso que pular não esconde o chão): só o
## piso decide. Partindo de qualquer altura de câmera (de baixo do chão a bem acima, como depois de
## um pulo alto com a regra antiga), em todo quadro depois de assentar a borda de baixo fica abaixo
## do chão com folga, e nunca sobe acima do ponto em que o chão sai da tela.
func teste_o_chao_da_arena_fica_na_tela_de_qualquer_altura_de_camera() -> void:
	var meia := CameraDaSubida.meia_altura_na_arena()
	for inicio in [-3.0, 0.0, 3.0, 8.0, 14.0, 20.0]:
		var camera_y: float = inicio
		for i in 60 * 6:
			camera_y = CameraDaSubida.passo_na_arena(camera_y, 0.0, meia, QUADRO)
			if inicio <= 3.0:   # vindo de baixo, nunca passa do ponto
				verdadeiro(camera_y - meia <= 0.0 - MARGEM_PEDIDA,
					"câmera vinda de %.1f, quadro %d: borda de baixo em %.2f" % [inicio, i, camera_y - meia])
		verdadeiro(camera_y - meia <= 0.0 - MARGEM_PEDIDA, "câmera vinda de %.1f assenta com o chão à vista (borda %.2f)" % [inicio, camera_y - meia])


## A câmera que vinha de cima (o fim da batalha anterior, um teleporte do F1) desce até mostrar o chão.
func teste_a_camera_que_estava_alta_desce_ate_mostrar_o_chao() -> void:
	var meia := CameraDaSubida.meia_altura_na_arena()
	var camera_y := 14.0
	for i in 60 * 3:
		camera_y = CameraDaSubida.passo_na_arena(camera_y, 0.0, meia, QUADRO)
	verdadeiro(camera_y - meia <= -MARGEM_PEDIDA, "depois de 3 s a borda de baixo está em %.2f" % (camera_y - meia))


## Na ascensão o "chão" é a plataforma de onde Ícaro saiu (a última em que pisou): ela continua
## na tela, com folga, enquanto ele pula para a próxima, 2,8 m acima.
func teste_na_ascensao_a_plataforma_de_onde_ele_saiu_fica_na_tela() -> void:
	var meia := CameraDaSubida.meia_altura_na_arena()
	var camera_y := CameraDaSubida.passo_na_arena(Ajustes.CAMERA_ACIMA_DE_ICARO, 0.0, meia, 0.0)
	var piso := 0.0
	for degrau in 8:
		for i in 60:   # um segundo em cada plataforma, pulando para a próxima
			camera_y = CameraDaSubida.passo_na_arena(camera_y, piso, meia, QUADRO)
			verdadeiro(camera_y - meia <= piso - MARGEM_PEDIDA * 0.5,
				"degrau %d: a plataforma de onde saiu (%.1f) some da tela (borda %.2f)" % [degrau, piso, camera_y - meia])
		piso += 2.8
	# e, parado na última, a próxima (2,8 m acima) também aparece
	for i in 120:
		camera_y = CameraDaSubida.passo_na_arena(camera_y, piso, meia, QUADRO)
	verdadeiro(camera_y + meia >= piso + 2.8 + 3.0, "a plataforma de cima aparece: topo da tela em %.2f" % (camera_y + meia))


## A queda (fio de Ariadne) continua valendo: cair da plataforma para o vão passa da borda de baixo.
func teste_cair_no_vao_ainda_sai_da_tela() -> void:
	var meia := CameraDaSubida.meia_altura_na_arena()
	var camera_y := CameraDaSubida.passo_na_arena(0.0, 0.0, meia, 0.0)
	var borda := camera_y - meia
	verdadeiro(-12.0 < borda - Ajustes.MARGEM_DA_QUEDA, "12 m abaixo do chão, Ícaro está fora da tela (borda %.2f)" % borda)
