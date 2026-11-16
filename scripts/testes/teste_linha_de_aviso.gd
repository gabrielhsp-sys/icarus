extends CasoDeTeste
## A linha do aviso de ataque (G-032): a geometria sai de (origem, destino, largura) e vale para
## uma malha de 1 × 1 no plano do jogo (x ao longo da linha, y na largura). Os valores esperados
## são as pontas e os cantos calculados à mão; quem desenha só aplica a transformação.

const PONTA_DE_TRAS := Vector3(-0.5, 0.0, 0.0)
const PONTA_DA_FRENTE := Vector3(0.5, 0.0, 0.0)
const TOLERANCIA := 0.001


func _perto(obtido: Vector3, esperado: Vector3, descricao: String) -> void:
	verdadeiro(obtido.distance_to(esperado) <= TOLERANCIA, "%s: esperado %s, obtido %s" % [descricao, esperado, obtido])


func teste_alvo_a_seis_metros_na_horizontal_mede_seis_metros() -> void:
	# Guarda em (2; 1,35), Ícaro em (8; 1,35): era o caso do toco de 1,02 m.
	var linha := LinhaDeAviso.transformacao(Vector3(2.0, 1.35, 0.0), Vector3(8.0, 1.35, 0.0), 0.1)
	_perto(linha * PONTA_DE_TRAS, Vector3(2.0, 1.35, 0.0), "começa no guarda")
	_perto(linha * PONTA_DA_FRENTE, Vector3(8.0, 1.35, 0.0), "termina no alvo")
	quase_igual((linha * PONTA_DA_FRENTE).distance_to(linha * PONTA_DE_TRAS), 6.0, "mede 6 m", TOLERANCIA)


func teste_na_diagonal_aponta_para_o_alvo() -> void:
	# De (0; 0) até (6; 4): 7,2111 m. Era o caso do risco 44,6° fora.
	var de := Vector3.ZERO
	var ate := Vector3(6.0, 4.0, 0.0)
	var linha := LinhaDeAviso.transformacao(de, ate, 0.1)
	_perto(linha * PONTA_DA_FRENTE, ate, "termina no alvo")
	var desenhada := (linha * PONTA_DA_FRENTE) - (linha * PONTA_DE_TRAS)
	quase_igual(rad_to_deg(desenhada.angle_to(Vector3(6.0, 4.0, 0.0))), 0.0, "0° fora do alvo", 0.01)
	quase_igual(desenhada.length(), 7.2111, "comprimento", TOLERANCIA)


func teste_na_vertical_continua_certa() -> void:
	var linha := LinhaDeAviso.transformacao(Vector3(1.0, 9.0, 0.0), Vector3(1.0, 3.0, 0.0), 0.1)
	_perto(linha * PONTA_DE_TRAS, Vector3(1.0, 9.0, 0.0), "começa em cima")
	_perto(linha * PONTA_DA_FRENTE, Vector3(1.0, 3.0, 0.0), "termina embaixo")


func teste_a_largura_nao_muda_com_o_comprimento_nem_com_o_angulo() -> void:
	# Antes, na horizontal, o que esticava era a grossura (0,035 × 6 = 21 cm para cada lado).
	for ate: Vector3 in [Vector3(6.0, 0.0, 0.0), Vector3(6.0, 4.0, 0.0), Vector3(0.0, 6.0, 0.0), Vector3(-3.0, -9.0, 0.0)]:
		var linha := LinhaDeAviso.transformacao(Vector3.ZERO, ate, 0.1)
		var lado := (linha * Vector3(0.0, 0.5, 0.0)) - (linha * Vector3(0.0, -0.5, 0.0))
		quase_igual(lado.length(), 0.1, "largura até %s" % ate, TOLERANCIA)
		quase_igual(lado.dot(ate), 0.0, "largura a 90° da linha até %s" % ate, TOLERANCIA)


func teste_a_faixa_do_grifo_e_um_retangulo_com_a_largura_certa() -> void:
	# Grifo em x = -3, altura 20,8; investe até a borda direita (x = 11); corpo de 1,7 m.
	var faixa := LinhaDeAviso.transformacao(Vector3(-3.0, 20.8, 0.0), Vector3(11.0, 20.8, 0.0), 1.7)
	_perto(faixa * Vector3(-0.5, -0.5, 0.0), Vector3(-3.0, 19.95, 0.0), "canto de baixo, atrás")
	_perto(faixa * Vector3(-0.5, 0.5, 0.0), Vector3(-3.0, 21.65, 0.0), "canto de cima, atrás")
	_perto(faixa * Vector3(0.5, -0.5, 0.0), Vector3(11.0, 19.95, 0.0), "canto de baixo, na frente")
	_perto(faixa * Vector3(0.5, 0.5, 0.0), Vector3(11.0, 21.65, 0.0), "canto de cima, na frente")


func teste_fica_no_plano_do_jogo_virada_para_a_camera() -> void:
	var linha := LinhaDeAviso.transformacao(Vector3(0.0, 0.0, 0.0), Vector3(6.0, 4.0, 0.0), 0.1)
	_perto(linha.basis.z, Vector3(0.0, 0.0, 1.0), "a frente da malha olha para a câmera")


func teste_origem_e_destino_iguais_nao_quebram_a_conta() -> void:
	var linha := LinhaDeAviso.transformacao(Vector3(2.0, 2.0, 0.0), Vector3(2.0, 2.0, 0.0), 0.1)
	verdadeiro(linha.is_finite(), "sem NaN")
	_perto(linha.origin, Vector3(2.0, 2.0, 0.0), "fica no ponto")


func teste_a_trava_aparece_a_linha_engrossa_e_muda_de_cor() -> void:
	# Proposta G-036: seguindo, a linha é fina e translúcida; travada, grossa, opaca e de outra cor.
	var seguindo := LinhaDeAviso.aparencia(0.6, false)
	var travada := LinhaDeAviso.aparencia(0.7, true)
	verdadeiro(travada.largura > seguindo.largura, "travada é mais grossa")
	verdadeiro(travada.cor != seguindo.cor, "travada tem outra cor")
	quase_igual(travada.cor.a, 1.0, "travada é opaca")
	verdadeiro(seguindo.cor.a < 1.0, "seguindo é translúcida")
	verdadeiro(travada.travada and not seguindo.travada, "o desenho sabe se travou")


func teste_linha_fina_dourada_que_fica_branca_ao_travar() -> void:
	# Decisão F (2026-11-16): uma linha fina e contínua; dourada seguindo, branca na trava.
	var seguindo := LinhaDeAviso.aparencia(0.5, false)
	var travada := LinhaDeAviso.aparencia(0.9, true)
	verdadeiro(seguindo.largura <= 0.1 and travada.largura <= 0.12, "fina: %.2f e %.2f m" % [seguindo.largura, travada.largura])
	verdadeiro(Color(seguindo.cor, 1.0).is_equal_approx(Paleta.DOURADO), "seguindo é dourada")
	verdadeiro(Color(travada.cor, 1.0).is_equal_approx(Paleta.LUZ_DO_AVISO), "travada é branca")
	verdadeiro(Paleta.LUZ_DO_AVISO.get_luminance() > 0.95, "o branco do aviso é branco de verdade")


func teste_o_aviso_fica_mais_forte_ate_o_ataque() -> void:
	var comeco := LinhaDeAviso.aparencia(0.0, false)
	var fim := LinhaDeAviso.aparencia(1.0, false)
	verdadeiro(fim.cor.a > comeco.cor.a, "mais opaca no fim")
	verdadeiro(comeco.cor.a >= 0.35, "legível desde o começo")


const QUADRO := 1.0 / 60.0


## Ícaro correndo a `velocidade` m/s por `segundos`; devolve [maior distância da ponta ao peito
## depois de `assentar` s, maior passo da ponta num quadro].
func _correr(ponta: PontaDaLinha, peito: Vector3, velocidade: Vector3, segundos: float, assentar: float) -> Array:
	var longe := 0.0
	var maior_passo := 0.0
	var tempo := 0.0
	var anterior := ponta.atualizar(peito, peito + Vector3(3.0, 1.0, 0.0), false, QUADRO)
	while tempo < segundos:
		tempo += QUADRO
		peito += velocidade * QUADRO
		var agora := ponta.atualizar(peito, peito + Vector3(3.0, 1.0, 0.0), false, QUADRO)
		maior_passo = maxf(maior_passo, agora.distance_to(anterior))
		anterior = agora
		if tempo >= assentar:
			longe = maxf(longe, agora.distance_to(peito))
	return [longe, maior_passo]


func teste_seguindo_a_linha_termina_no_icaro_mesmo_com_ele_correndo() -> void:
	# Polimento 2026-11-16: com Ícaro se mexendo a linha terminava até 3,5 m fora dele, no ponto
	# antecipado da flecha. Seguindo, ela vai ao peito (com um atraso pequeno, que deixa o
	# movimento suave); a flecha continua mirando adiante.
	var ponta := PontaDaLinha.new()
	var medido := _correr(ponta, Vector3(2.0, 3.15, 0.0), Vector3(7.0, 0.0, 0.0), 1.0, 0.3)
	verdadeiro(medido[0] <= 0.35, "correndo a 7 m/s, a ponta fica a %.2f m do peito (até 0,35)" % medido[0])


func teste_a_ponta_aparece_no_alvo_e_nao_no_inimigo() -> void:
	var ponta := PontaDaLinha.new()
	var peito := Vector3(2.0, 3.15, 0.0)
	_perto(ponta.atualizar(peito, peito, false, QUADRO), peito, "o primeiro quadro já termina no peito")


func teste_a_ponta_nao_salta_mesmo_quando_icaro_cai_de_repente() -> void:
	# Decisão F (2026-11-16): a linha segue Ícaro suavemente, sem saltos. Ícaro caindo a 18 m/s.
	var ponta := PontaDaLinha.new()
	var medido := _correr(ponta, Vector3.ZERO, Vector3(0.0, -18.0, 0.0), 0.5, 0.0)
	verdadeiro(medido[1] <= PontaDaLinha.PASSO_MAXIMO * QUADRO + 0.0001, "maior passo num quadro: %.2f m" % medido[1])


func teste_travada_a_ponta_desliza_ate_o_caminho_da_flecha_sem_saltar() -> void:
	var ponta := PontaDaLinha.new()
	var peito := Vector3(2.0, 3.15, 0.0)
	var flecha_vai_para := Vector3(3.6, 4.9, 0.0)    # 2,37 m adiante
	var anterior := ponta.atualizar(peito, flecha_vai_para, false, QUADRO)
	var maior_passo := 0.0
	var tempo := 0.0
	while tempo < 0.15:
		tempo += QUADRO
		var agora := ponta.atualizar(peito, flecha_vai_para, true, QUADRO)
		maior_passo = maxf(maior_passo, agora.distance_to(anterior))
		anterior = agora
	verdadeiro(anterior.distance_to(flecha_vai_para) < 0.05, "em 0,15 s de trava a linha mostra onde a flecha vai (%.3f m)" % anterior.distance_to(flecha_vai_para))
	verdadeiro(maior_passo < flecha_vai_para.distance_to(peito) * 0.5, "sem salto: maior passo %.2f m" % maior_passo)
