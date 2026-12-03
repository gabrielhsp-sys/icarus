class_name FeixesDoSol
extends RefCounted
## Os feixes que giram em volta do coração do Senhor do Sol, na ascensão e no alto (decisão E;
## regra nova em 2026-11-17, item 10: "impossível de evitar"). Antes eles giravam sem parar e varriam
## a tela inteira: todo ponto era cruzado por um feixe a cada 8 s e nada protegia. Agora (PROPOSTA,
## veja docs/DECISIONS.md) os feixes acendem em JANELAS, num ciclo:
##   aviso    o coração acende e pulsa, com pontas curtas de luz saindo dele nas direções em que os
##            feixes vão nascer (a fonte), e o som sobe de tom: AVISO_DOS_FEIXES segundos;
##   aceso    os feixes acendem e giram FEIXES_ACESOS segundos (varrem só uma fatia);
##   apagado  descanso, FEIXES_APAGADOS segundos; depois outro aviso, com outro ângulo.
## O ângulo de cada janela é sorteado, mas só vale se deixar um lugar seguro a um pulo de Ícaro
## (a plataforma onde ele está ou a próxima) pela janela inteira (escolher_angulo). Regra pura, com
## teste (teste_feixes_do_sol.gd).

enum Estado { AVISO, ACESO, APAGADO }

const AMOSTRAS_DA_JANELA := 24   ## instantes conferidos dentro de uma janela acesa
const TENTATIVAS := 36


static func ciclo() -> float:
	return Ajustes.AVISO_DOS_FEIXES + Ajustes.FEIXES_ACESOS + Ajustes.FEIXES_APAGADOS


## Em que parte do ciclo está `t` segundos depois do começo do primeiro aviso.
static func estado(t: float) -> Estado:
	var no_ciclo := fposmod(t, ciclo())
	if no_ciclo < Ajustes.AVISO_DOS_FEIXES:
		return Estado.AVISO
	if no_ciclo < Ajustes.AVISO_DOS_FEIXES + Ajustes.FEIXES_ACESOS:
		return Estado.ACESO
	return Estado.APAGADO


## Os ângulos (radianos) dos feixes `aceso_ha` segundos depois de acenderem, a partir do ângulo da
## janela (o do aviso).
static func angulos(angulo_da_janela: float, aceso_ha: float) -> Array[float]:
	var lista: Array[float] = []
	var giro := angulo_da_janela + Ajustes.GIRO_DOS_FEIXES * clampf(aceso_ha, 0.0, Ajustes.FEIXES_ACESOS)
	for i in Ajustes.FEIXES_GIRANDO:
		lista.append(giro + TAU * i / Ajustes.FEIXES_GIRANDO)
	return lista


## Algum feixe com estes ângulos, saindo de `centro`, passa a `folga` metros de `ponto`?
static func acerta(centro: Vector3, angulos_: Array[float], ponto: Vector3, folga: float) -> bool:
	for angulo in angulos_:
		var rumo := Vector3(cos(angulo), sin(angulo), 0.0)
		var ao_longo := (ponto - centro).dot(rumo)
		if ao_longo < 0.0 or ao_longo > Ajustes.ALCANCE_DOS_FEIXES:
			continue
		if (ponto - centro - rumo * ao_longo).length() <= Ajustes.LARGURA_DO_FEIXE / 2.0 + folga:
			return true
	return false


## `ponto` fica fora de todos os feixes durante a janela acesa inteira?
static func seguro_na_janela(centro: Vector3, angulo_da_janela: float, ponto: Vector3) -> bool:
	for i in AMOSTRAS_DA_JANELA + 1:
		var t := Ajustes.FEIXES_ACESOS * i / AMOSTRAS_DA_JANELA
		if acerta(centro, angulos(angulo_da_janela, t), ponto, Ajustes.RAIO_DO_ICARO + Ajustes.FOLGA_DOS_FEIXES):
			return false
	return true


## O ângulo da próxima janela: sorteado, mas só um que deixe pelo menos um dos `lugares` (o centro
## de Ícaro em cada lugar onde ele pode estar: onde está e a um pulo) seguro pela janela inteira.
## Se nenhum sorteio servir, o que deixa mais lugares seguros, procurando em volta.
static func escolher_angulo(sorteio: RandomNumberGenerator, centro: Vector3, lugares: Array) -> float:
	for i in TENTATIVAS:
		var angulo := sorteio.randf() * TAU
		if _seguros(centro, angulo, lugares) > 0:
			return angulo
	var melhor := 0.0
	var mais := -1
	for i in 72:
		var angulo := TAU * i / 72.0
		var quantos := _seguros(centro, angulo, lugares)
		if quantos > mais:
			mais = quantos
			melhor = angulo
	return melhor


static func _seguros(centro: Vector3, angulo: float, lugares: Array) -> int:
	var quantos := 0
	for lugar: Vector3 in lugares:
		if seguro_na_janela(centro, angulo, lugar):
			quantos += 1
	return quantos


## Os lugares onde Ícaro pode estar na janela, a partir da plataforma em que ele pisou por último
## (`piso_y`): ela mesma e a próxima da ascensão (ou, no alto, as lajes do alto), em pontos ao longo
## de cada plataforma, na altura do centro dele.
static func lugares_perto(piso_y: float, plataformas: Array, largura: float) -> Array:
	var lista := []
	var perto := plataformas.filter(func(p: Dictionary) -> bool:
		return p["y"] >= piso_y - 0.5 and p["y"] <= piso_y + ChefeSol.DEGRAU_DA_ASCENSAO + 0.5)
	for p: Dictionary in perto:
		for k in [-0.35, 0.0, 0.35]:
			lista.append(Vector3(p["x"] + k * largura, p["y"] + 0.8, 0.0))
	return lista
