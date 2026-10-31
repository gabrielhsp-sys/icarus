class_name Opcoes
extends RefCounted
## Opções de quem joga (G-027, menu de pausa): volume da música e dos efeitos, de 0 (mudo) a 1
## (volume do arquivo). Ficam guardadas entre partidas em user://opcoes.cfg, na pasta do recorde.

const CAMINHO_PADRAO := "user://opcoes.cfg"
const SECAO := "volume"

var musica := 1.0
var efeitos := 1.0


func salvar(caminho := CAMINHO_PADRAO) -> Error:
	var arquivo := ConfigFile.new()
	arquivo.set_value(SECAO, "musica", musica)
	arquivo.set_value(SECAO, "efeitos", efeitos)
	return arquivo.save(caminho)


static func ler(caminho := CAMINHO_PADRAO) -> Opcoes:
	var opcoes := Opcoes.new()
	var arquivo := ConfigFile.new()
	if arquivo.load(caminho) != OK:
		return opcoes
	opcoes.musica = clampf(float(arquivo.get_value(SECAO, "musica", 1.0)), 0.0, 1.0)
	opcoes.efeitos = clampf(float(arquivo.get_value(SECAO, "efeitos", 1.0)), 0.0, 1.0)
	return opcoes


## Volume de 0 a 1 em decibéis para o barramento de áudio: 1 = 0 dB, 0 = mudo (-80 dB).
static func em_decibeis(volume: float) -> float:
	return maxf(-80.0, linear_to_db(volume)) if volume > 0.0 else -80.0
