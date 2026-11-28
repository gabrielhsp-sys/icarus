class_name Narracao
extends RefCounted
## A narração das cutscenes (decisão 5 de Gabriel, 2026-11-27: as frases narradas com a voz dele, que
## ele grava depois). Um arquivo por quadro, pelo nome da ilustração do quadro, em
## assets/audio/narracao/<quadro>.(wav|ogg|mp3) (abertura_01.wav, mito_03.ogg...). Com o arquivo, o
## quadro dura a fala mais FOLGA_DEPOIS_DA_FALA e a música abaixa enquanto a voz fala; sem ele, o
## quadro segue como antes, só com o texto. O roteiro: docs/ROTEIRO_NARRACAO.md.

const PASTA := "res://assets/audio/narracao/"
const EXTENSOES := ["wav", "ogg", "mp3"]


## O caminho da fala gravada do quadro, ou "" se não houver.
static func arquivo(quadro: String, pasta := PASTA) -> String:
	for extensao: String in EXTENSOES:
		var caminho := pasta + quadro + "." + extensao
		if ResourceLoader.exists(caminho):
			return caminho
	return ""


## O nome do quadro (abertura_01) a partir do caminho da ilustração.
static func quadro_da_imagem(caminho_da_imagem: String) -> String:
	return caminho_da_imagem.get_file().get_basename()


## Segundos que o quadro fica na tela: a fala mais a folga, se houver fala; senão, o tempo de antes.
static func duracao_do_quadro(tempo_sem_fala: float, duracao_da_fala: float) -> float:
	if duracao_da_fala <= 0.0:
		return tempo_sem_fala
	return duracao_da_fala + Ajustes.FOLGA_DEPOIS_DA_FALA
