class_name Alcance
extends RefCounted
## Regra de alcance dos pedaços: de uma plataforma, Ícaro chega à próxima com o salto
## automático e o controle no ar? Roda sobre os dados (tipo, x, y do topo), sem abrir o jogo.
## Plataformas em dicionários {"tipo", "x", "y"}; a móvel conta pelo centro do vaivém.

## Folga de altura para pousar: a física roda em passos e Ícaro precisa passar do topo.
const FOLGA_DE_ALTURA := 0.4
const MEIA_LARGURA := 1.5        ## das plataformas (todas têm 3 m; teste_pedacos confere nas cenas)
const POUSO_PARA_DENTRO := 0.5   ## Ícaro tem de pousar pelo menos isto para dentro da borda
const FOLGA_LATERAL := 0.9       ## usa só 90% do que Ícaro anda no ar
const FOLGA_DA_QUEDA := 0.5      ## metros antes da borda de baixo da tela

var salto: float
var gravidade: float
var lateral: float
var aceleracao: float
var multiplicador_do_pula_pula: float
var queda_permitida: float  ## quanto abaixo do topo do salto a câmera (que não desce) ainda mostra Ícaro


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


func alcanca(origem: Dictionary, destino: Dictionary) -> bool:
	var subida: float = destino["y"] - origem["y"]
	var topo := altura_do_salto(origem)
	if subida > topo - FOLGA_DE_ALTURA or subida < topo - queda_permitida:
		return false
	var voo := tempo_de_voo(origem, destino)
	var preciso := absf(destino["x"] - origem["x"]) - MEIA_LARGURA + POUSO_PARA_DENTRO
	return preciso <= _distancia_no_ar(voo) * FOLGA_LATERAL


## Altura máxima do salto que sai desta plataforma.
func altura_do_salto(origem: Dictionary) -> float:
	var v := _salto_de(origem)
	return v * v / (2.0 * gravidade)


## Tempo do salto até pousar no topo do destino, já descendo.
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
