extends CasoDeTeste
## A narração das cutscenes (decisão 5 de Gabriel, 2026-11-27; regra: PROPOSTA). Um arquivo por quadro
## em assets/audio/narracao/<quadro>.(wav|ogg|mp3), pelo nome da ilustração (abertura_01...): com ele,
## o quadro dura o tempo da fala mais 0,8 s; sem ele, o tempo de antes, só com o texto.


func teste_sem_fala_o_quadro_dura_o_de_antes() -> void:
	quase_igual(Narracao.duracao_do_quadro(6.5, 0.0), 6.5, "sem arquivo de voz")


func teste_com_fala_o_quadro_dura_a_fala_mais_0_8_s() -> void:
	quase_igual(Narracao.duracao_do_quadro(6.5, 4.0), 4.8, "fala curta: o quadro encurta")
	quase_igual(Narracao.duracao_do_quadro(6.5, 9.2), 10.0, "fala longa: o quadro espera a fala")


func teste_acha_o_arquivo_do_quadro_em_wav_ogg_ou_mp3() -> void:
	igual(Narracao.arquivo("abertura_99"), "", "quadro sem gravação: nenhum arquivo")
	# a busca é a mesma em qualquer pasta: um som que já está no projeto faz de fala gravada
	igual(Narracao.arquivo("1_freesound_785947", "res://assets/audio/sons/onda_bateu/"),
		"res://assets/audio/sons/onda_bateu/1_freesound_785947.ogg", "achou o .ogg")
	igual(Narracao.quadro_da_imagem("res://assets/interface/cutscenes/mito_02.jpg"), "mito_02", "o nome do quadro vem da ilustração")
