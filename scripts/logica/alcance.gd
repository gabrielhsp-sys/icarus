class_name Alcance
extends RefCounted
## Regra de alcance dos pedaços (G-027): de uma plataforma, Ícaro chega à próxima com o pulo
## máximo (Espaço segurado), sem asas e sem dash? Roda sobre os dados (tipo, x, y do topo), sem
## abrir o jogo. Da fixa e da móvel, Ícaro corre e decola da borda; da instável (quebra logo
## depois de pisada) e do pula-pula (lança sozinho), conta saindo parado do centro.
## Plataformas em dicionários {"tipo", "x", "y"} e, opcional, "largura" (G-028: menores nas
## fases altas; sem ela, 2 × MEIA_LARGURA); a móvel conta pelo centro do vaivém. A desmoronável e
## a nuvem (G-028) aguentam o bastante para correr e decolar da borda.
## A regra dos pedaços (do_jogo) não conta o dash nem o bater de asas: eles ajudam, mas nenhum
## pedaço pode exigir (docs/REWORK.md, Movimento). com_ajudas() mostra quanto eles somam.

## Folga de altura para pousar: a física roda em passos e Ícaro precisa passar do topo.
const FOLGA_DE_ALTURA := 0.4
const MEIA_LARGURA := 1.5        ## das plataformas sem "largura" (as cenas têm 3 m; teste_pedacos confere)
const POUSO_PARA_DENTRO := 0.5   ## Ícaro tem de pousar pelo menos isto para dentro da borda
const FOLGA_LATERAL := 0.9       ## usa só 90% do que Ícaro anda no ar
const FOLGA_DA_QUEDA := 0.5      ## metros antes da borda de baixo da tela
const DECOLAGEM_NA_BORDA := 0.3  ## correndo, Ícaro decola com o centro a isto da borda da plataforma
const SEM_CORRIDA := ["instavel", "pula_pula"]  ## daqui, conta saindo parado do centro

var salto: float
var gravidade: float
var lateral: float
var aceleracao: float
var multiplicador_do_pula_pula: float
var queda_permitida: float  ## quanto abaixo do topo do salto a câmera (que não desce) ainda mostra Ícaro
var dash_extra := 0.0       ## metros a mais para o lado com um dash (0 = sem ajuda)
var asas_extra := 0.0       ## velocidade para cima do bater de asas no topo do salto (0 = sem ajuda)


func _init(salto_: float, gravidade_: float, lateral_: float, aceleracao_: float,
		queda_permitida_: float, multiplicador_do_pula_pula_: float) -> void:
	salto = salto_
	gravidade = gravidade_
	lateral = lateral_
	aceleracao = aceleracao_
	multiplicador_do_pula_pula = multiplicador_do_pula_pula_
	queda_permitida = queda_permitida_


## A regra com a física do jogo (Ajustes). A câmera nunca desce: a plataforma de destino tem de
## ficar à vista, acima da borda de baixo da tela com Ícaro no topo do salto, com uma folga.
static func do_jogo() -> Alcance:
	var meia_altura_da_tela := Ajustes.DISTANCIA_DA_CAMERA * tan(deg_to_rad(Ajustes.CAMPO_DE_VISAO_DA_CAMERA / 2.0))
	var queda := meia_altura_da_tela - Ajustes.CAMERA_ACIMA_DE_ICARO - FOLGA_DA_QUEDA
	return Alcance.new(Ajustes.VELOCIDADE_DO_SALTO, Ajustes.GRAVIDADE, Ajustes.VELOCIDADE_LATERAL,
		Ajustes.ACELERACAO_LATERAL, queda, Ajustes.MULTIPLICADOR_DO_PULA_PULA)


## A mesma física com as ajudas: um dash (metros a mais para o lado) e um bater de asas
## (velocidade para cima no topo do salto). Quem não usa as ajudas cai na regra sem elas, então
## as ajudas só somam alcance.
func com_ajudas(dash_metros: float, velocidade_das_asas: float) -> Alcance:
	var outro := Alcance.new(salto, gravidade, lateral, aceleracao, queda_permitida, multiplicador_do_pula_pula)
	outro.dash_extra = dash_metros
	outro.asas_extra = velocidade_das_asas
	return outro


func alcanca(origem: Dictionary, destino: Dictionary) -> bool:
	var subida: float = destino["y"] - origem["y"]
	var topo := altura_do_salto(origem)
	var topo_com_asas := topo + asas_extra * asas_extra / (2.0 * gravidade)
	# Para baixo, a câmera conta o topo sem asas: quem bate as asas sobe mais e perde de vista o
	# que ficou embaixo, então a ajuda só vale para cima.
	if subida > topo_com_asas - FOLGA_DE_ALTURA or subida < topo - queda_permitida:
		return false
	var voo := tempo_de_voo(origem, destino)
	var preciso := absf(destino["x"] - origem["x"]) - _meia(destino) + POUSO_PARA_DENTRO
	var no_ar := _distancia_no_ar(voo)
	if not origem["tipo"] in SEM_CORRIDA:
		preciso -= _meia(origem) - DECOLAGEM_NA_BORDA
		no_ar = lateral * voo
	return preciso <= no_ar * FOLGA_LATERAL + dash_extra


## Altura máxima do salto que sai desta plataforma.
func altura_do_salto(origem: Dictionary) -> float:
	var v := _salto_de(origem)
	return v * v / (2.0 * gravidade)


## Tempo do salto até pousar no topo do destino, já descendo. Acima do topo do salto (só com
## as asas), conta o tempo até o topo, que é menor que o voo de verdade.
func tempo_de_voo(origem: Dictionary, destino: Dictionary) -> float:
	var subida: float = destino["y"] - origem["y"]
	var v := _salto_de(origem)
	return (v + sqrt(maxf(0.0, v * v - 2.0 * gravidade * subida))) / gravidade


func _salto_de(origem: Dictionary) -> float:
	return salto * (multiplicador_do_pula_pula if origem["tipo"] == "pula_pula" else 1.0)


## Quanto Ícaro anda para o lado em `tempo` segundos, saindo parado.
func _distancia_no_ar(tempo: float) -> float:
	var ate_o_maximo := lateral / aceleracao
	if tempo <= ate_o_maximo:
		return aceleracao * tempo * tempo / 2.0
	return lateral * tempo - lateral * lateral / (2.0 * aceleracao)


static func _meia(plataforma: Dictionary) -> float:
	return plataforma.get("largura", 2.0 * MEIA_LARGURA) / 2.0
