class_name PontaDaLinha
extends RefCounted
## Onde a linha de mira termina, quadro a quadro (decisão F de 2026-11-16, no lugar de
## LinhaDeAviso.ponta): seguindo, vai ao alvo (o peito de Ícaro ou a isca) com um atraso pequeno,
## que deixa o movimento suave; travada, desliza até onde o golpe vai de verdade (o ponto da flecha
## do guarda). Nunca anda mais que PASSO_MAXIMO metros por segundo: a linha não salta. Regra pura;
## guardas e voadores guardam uma por linha.

const SEGUINDO := 40.0       ## 1/s: quanto a ponta corre atrás do alvo (atraso ≈ velocidade / SEGUINDO)
const TRAVANDO := 60.0       ## 1/s: na trava, mais depressa, para chegar dentro dos 0,2 s da trava
const PASSO_MAXIMO := 30.0   ## m/s: limite de velocidade da ponta (sem salto, nem quando Ícaro cai)

var _ponta := Vector3.ZERO
var _comecou := false


## Um quadro: devolve a ponta desenhada. O primeiro quadro (ou depois de `reiniciar`) já nasce no alvo.
func atualizar(alvo_agora: Vector3, ponto_do_golpe: Vector3, travada: bool, delta: float) -> Vector3:
	var destino := ponto_do_golpe if travada else alvo_agora
	if not _comecou:
		_comecou = true
		_ponta = destino
		return _ponta
	var rapidez := TRAVANDO if travada else SEGUINDO
	var passo := (destino - _ponta) * (1.0 - exp(-rapidez * delta))
	_ponta += passo.limit_length(PASSO_MAXIMO * delta)
	return _ponta


## A linha sumiu (o aviso acabou): a próxima nasce de novo no alvo.
func reiniciar() -> void:
	_comecou = false
