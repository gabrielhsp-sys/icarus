extends CasoDeTeste
## Os inimigos de cada fase (G-028, tabela de REWORK.md): flechas para derrubar, a elite (mais
## resistente, mais dracmas, a partir da Cidade) e a fênix que renasce uma vez com 2.

const TABELA := {
	"guarda": 1, "guarda_com_escudo": 2, "guarda_em_torre": 2, "harpia": 3, "grifo": 4,
	"espirito_de_fogo": 2, "fenix": 4,
}


func teste_flechas_para_derrubar_cada_inimigo_da_tabela() -> void:
	for tipo in TABELA:
		igual(TiposDeInimigo.flechas(tipo, false), TABELA[tipo], tipo)


func teste_a_elite_aguenta_mais_e_da_mais_dracmas() -> void:
	for tipo in TABELA:
		verdadeiro(TiposDeInimigo.flechas(tipo, true) > TABELA[tipo], "%s de elite aguenta mais" % tipo)
		verdadeiro(TiposDeInimigo.dracmas(tipo, true) > TiposDeInimigo.dracmas(tipo, false), "%s de elite dá mais dracmas" % tipo)
		verdadeiro(TiposDeInimigo.dracmas(tipo, false) > 0, "%s dá dracmas" % tipo)


func teste_so_o_guarda_com_escudo_bloqueia_de_frente() -> void:
	for tipo in TABELA:
		var vida := TiposDeInimigo.vida(tipo, false)
		var bloqueou := vida.acertar(Vector3.LEFT, 1.0) == VidaDoInimigo.Resultado.BLOQUEADA
		igual(bloqueou, tipo == "guarda_com_escudo", tipo)


func teste_a_fenix_renasce_uma_vez_com_duas_flechas() -> void:
	var vida := TiposDeInimigo.vida("fenix", false)
	for i in 3:
		igual(vida.acertar(Vector3.LEFT, 1.0), VidaDoInimigo.Resultado.FERIDO, "flecha %d" % (i + 1))
	igual(vida.acertar(Vector3.LEFT, 1.0), VidaDoInimigo.Resultado.RENASCEU, "a 4ª flecha: renasce")
	igual(vida.restante(), 2, "renasceu com 2")
	igual(vida.acertar(Vector3.LEFT, 1.0), VidaDoInimigo.Resultado.FERIDO, "5ª")
	igual(vida.acertar(Vector3.LEFT, 1.0), VidaDoInimigo.Resultado.DERRUBADO, "6ª: cai de vez")


func teste_a_elite_comeca_na_cidade_e_a_chance_sobe_com_a_fase() -> void:
	quase_igual(TiposDeInimigo.chance_de_elite(0), 0.0, "Creta sem elite")
	for fase in range(1, 5):
		verdadeiro(TiposDeInimigo.chance_de_elite(fase) > TiposDeInimigo.chance_de_elite(fase - 1), "fase %d mais que a %d" % [fase, fase - 1])
