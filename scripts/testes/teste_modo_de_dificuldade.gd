extends CasoDeTeste
## Os três modos (decisão J de 2026-11-16; números: PROPOSTA G-061). Um ponto único, lido pela
## subida e pelo Senhor do Sol. No Normal nada muda: é o jogo de hoje, número por número.

const VIDAS := {"mao_esq": 12, "mao_dir": 12, "mascara": 22, "coracao": 12, "alto": 10}
const TEMPOS := {"mao_fechada": 2.6, "lancas": 2.8}


func teste_o_normal_nao_muda_nenhum_numero() -> void:
	var modo := ModoDeDificuldade.de("normal")
	igual(modo.penas(5), 5, "penas")
	quase_igual(modo.velocidade, 1.0, "velocidade dos inimigos")
	quase_igual(modo.tempo_de_aviso(0.9), 0.9, "aviso dos inimigos")
	verdadeiro(not modo.absorve(1) and not modo.absorve(2), "todo golpe tira pena")
	igual(modo.vidas_do_chefe(VIDAS), VIDAS, "vidas do chefe")
	igual(modo.tempos_do_chefe(TEMPOS), TEMPOS, "ritmo do chefe")


func teste_o_facil_da_mais_penas_menos_dano_e_inimigos_mais_lentos() -> void:
	var modo := ModoDeDificuldade.de("facil")
	verdadeiro(modo.penas(5) > 5, "mais penas (%d)" % modo.penas(5))
	verdadeiro(modo.velocidade < 1.0, "inimigos mais lentos")
	verdadeiro(modo.tempo_de_aviso(0.9) > 0.9, "avisos mais longos")
	verdadeiro(modo.absorve(1) != modo.absorve(2), "golpe sim, golpe não: metade do dano")
	verdadeiro(modo.vidas_do_chefe(VIDAS)["mascara"] < VIDAS["mascara"], "o chefe aguenta menos")
	verdadeiro(modo.tempos_do_chefe(TEMPOS)["lancas"] > TEMPOS["lancas"], "o chefe ataca mais espaçado")


func teste_o_dificil_e_o_contrario() -> void:
	var modo := ModoDeDificuldade.de("dificil")
	verdadeiro(modo.penas(5) < 5 and modo.penas(5) >= 3, "menos penas (%d)" % modo.penas(5))
	verdadeiro(modo.velocidade > 1.0, "inimigos mais rápidos")
	verdadeiro(modo.tempo_de_aviso(0.9) < 0.9, "avisos mais curtos")
	verdadeiro(not modo.absorve(1) and not modo.absorve(2), "todo golpe tira pena")
	verdadeiro(modo.vidas_do_chefe(VIDAS)["mascara"] > VIDAS["mascara"], "o chefe aguenta mais")
	verdadeiro(modo.tempos_do_chefe(TEMPOS)["lancas"] < TEMPOS["lancas"], "o chefe ataca mais seguido")


func teste_toda_parte_do_chefe_fica_com_pelo_menos_uma_vida() -> void:
	var vidas := ModoDeDificuldade.de("facil").vidas_do_chefe({"mao_esq": 1, "mao_dir": 1, "mascara": 1, "coracao": 1, "alto": 2})
	for parte: String in vidas:
		verdadeiro(vidas[parte] >= 1, "%s com %d" % [parte, vidas[parte]])
	verdadeiro(vidas["alto"] >= 2, "o alto precisa de 2 (um golpe e a supernova)")


func teste_modo_desconhecido_vira_normal() -> void:
	igual(ModoDeDificuldade.de("impossivel").nome, "normal", "normal")
