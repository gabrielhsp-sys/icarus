class_name ChefeSol
extends RefCounted
## As regras do Senhor do Sol (decisão E de 2026-11-16, G-057: Moon Lord do Terraria + Radiance do
## Hollow Knight, só a estrutura da luta; detalhes em G-059, PROPOSTA). Sem cena.
## Partes: duas MÃOS com um olho na palma, a MÁSCARA de Hélios (a cabeça, um olho) e o CORAÇÃO do
## Sol no peito, coberto por uma CASCA de placas de bronze enquanto mãos e máscara vivem (a flecha
## ricocheteia); cada parte caída quebra um terço das placas. Fases:
##   MAOS      o olho de cada palma abre (aviso), atira um leque de bolas de fogo e fecha; só
##             aberto leva dano; a mão que sobra abre mais seguido;
##   MASCARA   o olho da máscara dispara o RAIO DA MORTE, que varre a arena (as colunas protegem:
##             Luz e Sombra, só aqui), e chove lanças de luz (que esperam o raio da morte);
##   CORACAO   a casca se parte; o coração solta os Olhos do Sol (orbitam e atiram) e orbes que
##             perseguem; só leva dano quando pulsa aberto;
##   ASCENSAO  o coração chega à vida do alto: o chão some e Ícaro sobe por plataformas enquanto
##             feixes giram; nada leva dano;
##   ALTO      no alto, o coração fica aberto: o golpe final; a um golpe, a SUPERNOVA;
##   SUPERNOVA sem as 3 relíquias Ícaro cai (final verdadeiro); com as 3 ele aguenta, o Sol fica
##             EXAUSTO e a próxima flecha no coração vence (final secreto).
## Quem desenha e anuncia cada ataque é a cena (scripts/chefe/). Os números vêm de Ajustes.

enum Fase { MAOS, MASCARA, CORACAO, ASCENSAO, ALTO, SUPERNOVA, EXAUSTO, VENCIDO, ICARO_CAIU }
enum Flechada { RICOCHETEOU, IGNORADA, FERIU, PARTE_CAIU, MUDOU_DE_FASE, SUPERNOVA, VENCEU }
enum Desfecho { ICARO_CAI, ICARO_AGUENTA }
enum Olho { FECHADO, ABRINDO, ABERTO }

const PARTES := ["mao_esq", "mao_dir", "mascara", "coracao"]
const PLACAS_DA_CASCA := 6
const RITMO_DA_MAO_SOZINHA := 0.7          ## a mão que sobra fica fechada só isto do tempo
const DEFASAGEM_DA_MAO_DIREITA := 0.5      ## a direita começa meio ciclo depois: não abrem juntas
const PRIMEIRA_LANCA := 0.8                ## segundos depois do começo da máscara
const PRIMEIROS_ORBES := 2.5               ## segundos depois do começo do coração
const OLHOS_DO_SOL_DEPOIS_DE := 0.6
## A ascensão: metros do chão da arena até o alto e o degrau entre as plataformas (em ziguezague).
const ALTURA_DA_ASCENSAO := 22.4
const DEGRAU_DA_ASCENSAO := 2.8
const LADOS_DA_ASCENSAO := [-4.5, 0.0, 4.5, 0.0]

var fase := Fase.MAOS
var vida: int            ## soma das vidas das partes (a barra)
var vida_cheia: int
var _vidas := {}
var _vida_do_alto: int
var _tempos: Dictionary
var _reliquias: int
var _olhos := {}         ## parte -> Olho (mãos e coração)
var _no_olho := {}       ## parte -> segundos no estado atual do olho
var _relogio := {}       ## ataque -> segundos até o próximo
var _soltou_os_olhos := false
var _feixes := false
var _ultimo := {}


## vidas: flechas de cada parte {"mao_esq", "mao_dir", "mascara", "coracao", "alto"} ("alto" é o
## que o coração guarda para o golpe final, além de "coracao"); tempos: veja Ajustes.TEMPOS_DO_SENHOR_DO_SOL;
## reliquias: as guardadas.
func _init(vidas: Dictionary, tempos: Dictionary, reliquias: int) -> void:
	_vida_do_alto = int(vidas["alto"])
	for parte: String in ["mao_esq", "mao_dir", "mascara"]:
		_vidas[parte] = int(vidas[parte])
	_vidas["coracao"] = int(vidas["coracao"]) + _vida_do_alto
	vida = _soma()
	vida_cheia = vida
	_tempos = tempos
	_reliquias = reliquias
	for parte: String in ["mao_esq", "mao_dir", "coracao"]:
		_olhos[parte] = Olho.FECHADO
		_no_olho[parte] = 0.0
	# a direita começa adiantada no ciclo fechado: abre meio ciclo depois da esquerda
	_no_olho["mao_esq"] = 0.0
	_no_olho["mao_dir"] = -_ciclo_da_mao() * DEFASAGEM_DA_MAO_DIREITA


func vida_da(parte: String) -> int:
	return _vidas.get(parte, 0)


func viva(parte: String) -> bool:
	return vida_da(parte) > 0


## Placas de bronze ainda na casca do coração (cada mão e a máscara quebram um terço).
func placas() -> int:
	var caidas := ["mao_esq", "mao_dir", "mascara"].filter(func(p: String) -> bool: return not viva(p)).size()
	return PLACAS_DA_CASCA - caidas * PLACAS_DA_CASCA / 3


## O olho de uma mão ou o coração: fechado, abrindo (o aviso) ou aberto (leva dano).
func olho(parte: String) -> Olho:
	if parte == "mascara":
		return Olho.ABERTO if fase == Fase.MASCARA else Olho.FECHADO
	if parte == "coracao" and fase in [Fase.ALTO, Fase.EXAUSTO]:
		return Olho.ABERTO
	return _olhos.get(parte, Olho.FECHADO)


## Os feixes giram (ascensão e alto, até a supernova).
func feixes_girando() -> bool:
	return _feixes and fase in [Fase.ASCENSAO, Fase.ALTO]


## As partes que levam dano agora.
func partes_vulneraveis() -> Array:
	match fase:
		Fase.MAOS:
			return ["mao_esq", "mao_dir"].filter(func(p: String) -> bool: return viva(p) and olho(p) == Olho.ABERTO)
		Fase.MASCARA:
			return ["mascara"]
		Fase.CORACAO:
			return ["coracao"] if olho("coracao") == Olho.ABERTO else []
		Fase.ALTO, Fase.EXAUSTO:
			return ["coracao"]
	return []


func vulneravel(parte: String) -> bool:
	return parte in partes_vulneraveis()


func fracao_da_vida() -> float:
	return float(vida) / float(vida_cheia)


## Uma flecha de Ícaro acertou a parte.
func flechada(parte: String) -> Flechada:
	if parte == "coracao" and placas() > 0:
		return Flechada.RICOCHETEOU
	if not vulneravel(parte):
		return Flechada.IGNORADA
	if fase == Fase.EXAUSTO:
		_vidas["coracao"] = 0
		vida = _soma()
		fase = Fase.VENCIDO
		return Flechada.VENCEU
	_vidas[parte] -= 1
	vida = _soma()
	if parte == "coracao":
		if fase == Fase.ALTO and _vidas["coracao"] <= 1:
			_vidas["coracao"] = 1
			vida = _soma()
			fase = Fase.SUPERNOVA
			_feixes = false
			return Flechada.SUPERNOVA
		if fase == Fase.CORACAO and _vidas["coracao"] <= _vida_do_alto:
			fase = Fase.ASCENSAO
			_relogio = {"feixes": 0.0}
			return Flechada.MUDOU_DE_FASE
		return Flechada.FERIU
	if _vidas[parte] > 0:
		return Flechada.FERIU
	if fase == Fase.MAOS and not viva("mao_esq") and not viva("mao_dir"):
		fase = Fase.MASCARA
		_relogio = {"raio_da_morte": _tempos["primeiro_raio_da_morte"], "lancas": PRIMEIRA_LANCA}
		return Flechada.MUDOU_DE_FASE
	if parte == "mascara":
		fase = Fase.CORACAO
		_olhos["coracao"] = Olho.FECHADO
		_no_olho["coracao"] = 0.0
		_soltou_os_olhos = false
		_relogio = {"olhos_do_sol": OLHOS_DO_SOL_DEPOIS_DE, "orbes": PRIMEIROS_ORBES}
		return Flechada.MUDOU_DE_FASE
	return Flechada.PARTE_CAIU


## Ícaro chegou ao alto da ascensão: o golpe final. Devolve se mudou de fase.
func chegou_ao_alto() -> bool:
	if fase != Fase.ASCENSAO:
		return false
	fase = Fase.ALTO
	return true


## A supernova (luz total) acabou: as 3 relíquias protegem as penas, ou Ícaro cai.
func supernova_acabou() -> Desfecho:
	if fase != Fase.SUPERNOVA:
		return Desfecho.ICARO_AGUENTA if fase in [Fase.EXAUSTO, Fase.VENCIDO] else Desfecho.ICARO_CAI
	if Finais.aguenta_a_supernova(_reliquias):
		fase = Fase.EXAUSTO
		return Desfecho.ICARO_AGUENTA
	fase = Fase.ICARO_CAIU
	return Desfecho.ICARO_CAI


## Menu de teste (F1, só debug): o alto, mãos e máscara caídas, coração com 2 de vida (a próxima
## flecha chama a supernova), para ver os dois finais sem lutar a batalha inteira.
func pular_para_o_fim() -> void:
	if fase in [Fase.SUPERNOVA, Fase.EXAUSTO, Fase.VENCIDO, Fase.ICARO_CAIU]:
		return
	for parte: String in ["mao_esq", "mao_dir", "mascara"]:
		_vidas[parte] = 0
	_vidas["coracao"] = 2
	vida = _soma()
	fase = Fase.ALTO
	_feixes = true
	_relogio = {}


## Passa o tempo; devolve os ataques e avisos que começam agora: [{"ataque", "parte"}, ...].
##   mãos:    "abrir" (o brilho da palma, aviso) e "leque" (abriu: o leque de bolas de fogo);
##   máscara: "raio_da_morte" e "lancas";
##   coração: "olhos_do_sol" (uma vez), "orbes" e "pulsar" (o aviso antes de abrir);
##   ascensão: "feixes" (uma vez: eles ficam girando).
func avancar(delta: float) -> Array:
	var comecam := []
	match fase:
		Fase.MAOS:
			for parte: String in ["mao_esq", "mao_dir"]:
				if viva(parte):
					comecam.append_array(_ciclo_do_olho(parte, delta, "abrir", "leque",
						_tempos["mao_fechada"] * _ritmo_da_mao(), _tempos["mao_abrindo"], _tempos["mao_aberta"]))
		Fase.MASCARA:
			if _vence("lancas", delta, _tempos["lancas"]):
				comecam.append({"ataque": "lancas", "parte": "mascara"})
			if _vence("raio_da_morte", delta, _tempos["raio_da_morte"]):
				comecam.append({"ataque": "raio_da_morte", "parte": "mascara"})
				# as lanças esperam o raio da morte passar (um ataque grande por vez)
				_relogio["lancas"] = maxf(_relogio["lancas"], _tempos["duracao_do_raio_da_morte"])
		Fase.CORACAO:
			comecam.append_array(_ciclo_do_olho("coracao", delta, "pulsar", "",
				_tempos["coracao_fechado"], _tempos["coracao_abrindo"], _tempos["coracao_aberto"]))
			if not _soltou_os_olhos and _vence("olhos_do_sol", delta, INF):
				_soltou_os_olhos = true
				comecam.append({"ataque": "olhos_do_sol", "parte": "coracao"})
			if _vence("orbes", delta, _tempos["orbes"]):
				comecam.append({"ataque": "orbes", "parte": "coracao"})
		Fase.ASCENSAO:
			if not _feixes:
				_feixes = true
				comecam.append({"ataque": "feixes", "parte": "coracao"})
	for pedido: Dictionary in comecam:
		_ultimo[pedido["parte"]] = pedido["ataque"]
	return comecam


## A fumaça e a captura calam os ataques por um tempo, para conferir uma coisa de cada vez.
func adiar_ataques(segundos: float) -> void:
	for ataque: String in _relogio:
		_relogio[ataque] = segundos
	for parte: String in _no_olho:   # os olhos fecham e esperam
		_olhos[parte] = Olho.FECHADO
		_no_olho[parte] = -segundos


## A fumaça e a captura abrem o olho de uma mão (ou o coração) na hora, sem esperar o ciclo.
func abrir(parte: String) -> void:
	if _olhos.has(parte):
		_olhos[parte] = Olho.ABERTO
		_no_olho[parte] = 0.0


## O último ataque de cada parte (a fumaça confere que o chefe ataca sozinho).
func ultimos_ataques() -> Dictionary:
	return _ultimo.duplicate()


## O raio da morte vai do olho da máscara até `chao`, com `largura` metros: acerta Ícaro (`alvo`,
## o centro dele) se ele estiver no caminho e nada que faz sombra (uma coluna, uma plataforma:
## `caixas`, as de Cobertura) estiver entre o olho e ele.
static func raio_da_morte_acerta(olho_: Vector3, chao: Vector3, alvo: Vector3, largura: float, caixas: Array) -> bool:
	var caminho := chao - olho_
	var t := clampf((alvo - olho_).dot(caminho) / caminho.length_squared(), 0.0, 1.0)
	var perto := olho_ + caminho * t
	if Vector2(alvo.x - perto.x, alvo.y - perto.y).length() > largura / 2.0 + 0.35:
		return false
	return not Cobertura.no_caminho(olho_, alvo, caixas)


## As plataformas da ascensão, de baixo para cima, como os pedaços as descrevem ({"tipo", "x",
## "y"}; y a partir do chão da arena). Seguem a regra de alcance (teste).
static func plataformas_da_ascensao() -> Array:
	var lista := []
	var quantas := floori(ALTURA_DA_ASCENSAO / DEGRAU_DA_ASCENSAO)
	for i in range(1, quantas + 1):
		lista.append({"tipo": "fixa", "x": LADOS_DA_ASCENSAO[(i - 1) % LADOS_DA_ASCENSAO.size()], "y": i * DEGRAU_DA_ASCENSAO})
	return lista


# --- por dentro ----------------------------------------------------------------------------

func _ciclo_da_mao() -> float:
	return _tempos["mao_fechada"] + _tempos["mao_abrindo"] + _tempos["mao_aberta"]


func _ritmo_da_mao() -> float:
	return 1.0 if viva("mao_esq") and viva("mao_dir") else RITMO_DA_MAO_SOZINHA


## Fechado → abrindo (devolve `aviso`) → aberto (devolve `ataque`, se houver) → fechado.
func _ciclo_do_olho(parte: String, delta: float, aviso: String, ataque: String, fechado: float, abrindo: float, aberto: float) -> Array:
	_no_olho[parte] += delta
	var comecam := []
	match _olhos[parte]:
		Olho.FECHADO:
			if _no_olho[parte] >= fechado - 0.0001:
				_olhos[parte] = Olho.ABRINDO
				_no_olho[parte] = 0.0
				comecam.append({"ataque": aviso, "parte": parte})
		Olho.ABRINDO:
			if _no_olho[parte] >= abrindo - 0.0001:
				_olhos[parte] = Olho.ABERTO
				_no_olho[parte] = 0.0
				if ataque != "":
					comecam.append({"ataque": ataque, "parte": parte})
		Olho.ABERTO:
			if _no_olho[parte] >= aberto - 0.0001:
				_olhos[parte] = Olho.FECHADO
				_no_olho[parte] = 0.0
	return comecam


## O relógio do ataque chegou a zero? Se sim, recomeça com `intervalo`.
func _vence(ataque: String, delta: float, intervalo: float) -> bool:
	if not _relogio.has(ataque):
		return false
	_relogio[ataque] -= delta
	if _relogio[ataque] > 0.0001:
		return false
	_relogio[ataque] += intervalo
	return true


func _soma() -> int:
	var total := 0
	for parte: String in PARTES:
		total += _vidas[parte]
	return total
