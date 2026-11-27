extends CasoDeTeste
## O Senhor do Sol (decisão E de 2026-11-16, G-057: Moon Lord + Radiance; detalhes em G-059).
## Fases: MÃOS (o olho da palma abre e atira; só aberto leva dano) → MÁSCARA (raio da morte que
## varre e chuva de lanças; as colunas protegem) → CORAÇÃO (a casca se parte; Olhos do Sol e orbes;
## só leva dano quando pulsa aberto) → ASCENSÃO (o chão some, feixes giram; nada leva dano) → ALTO
## (o golpe final) → com a vida zero, SUPERNOVA e os dois finais pelas relíquias (decisão 4 de
## 2026-11-26): sem o requisito, Ícaro cai (o mito); com ele, o VOO DE OURO, em que Ícaro voa
## livre, não morre e vence tocando o coração (as asas de ouro).
## A casca de bronze cobre o coração até mãos e máscara caírem: a flecha ricocheteia.
## Números fixos nestes testes (os do jogo ficam em Ajustes).

const F := ChefeSol.Fase
const R := ChefeSol.Flechada
const O := ChefeSol.Olho
const VIDAS := {"mao_esq": 4, "mao_dir": 4, "mascara": 6, "coracao": 8, "alto": 3}
const TEMPOS := {"mao_fechada": 2.0, "mao_abrindo": 0.5, "mao_aberta": 2.0,
	"coracao_fechado": 2.0, "coracao_abrindo": 0.5, "coracao_aberto": 1.5,
	"raio_da_morte": 7.0, "primeiro_raio_da_morte": 2.0,
	"lancas": 2.5, "orbes": 4.0}


func _novo(reliquias := 0) -> ChefeSol:
	return ChefeSol.new(VIDAS, TEMPOS, reliquias)


## Passa `segundos` de 0,05 em 0,05 s e devolve os ataques que começaram.
func _passar(chefe: ChefeSol, segundos: float) -> Array:
	var lista := []
	for i in roundi(segundos / 0.05):
		lista.append_array(chefe.avancar(0.05))
	return lista


## Flecha a parte até cair, esperando o olho abrir quando precisa. Devolve a última flechada.
func _derrubar(chefe: ChefeSol, parte: String) -> ChefeSol.Flechada:
	var ultima := R.IGNORADA
	var limite := 400
	while chefe.viva(parte) and limite > 0:
		limite -= 1
		if chefe.vulneravel(parte):
			ultima = chefe.flechada(parte)
		else:
			chefe.avancar(0.05)
	return ultima


func _ate_o_coracao(chefe: ChefeSol) -> void:
	_derrubar(chefe, "mao_esq")
	_derrubar(chefe, "mao_dir")
	_derrubar(chefe, "mascara")


func _ate_o_alto(chefe: ChefeSol) -> void:
	_ate_o_coracao(chefe)
	var limite := 400
	while chefe.fase == F.CORACAO and limite > 0:
		limite -= 1
		if chefe.vulneravel("coracao"):
			chefe.flechada("coracao")
		else:
			chefe.avancar(0.05)
	chefe.chegou_ao_alto()


func _nomes(ataques: Array) -> Array:
	return ataques.map(func(a: Dictionary) -> String: return a["ataque"])


# --- a casca e as fases --------------------------------------------------------------------

func teste_comeca_nas_maos_com_a_casca_inteira_e_a_flecha_no_coracao_ricocheteia() -> void:
	var chefe := _novo()
	igual(chefe.fase, F.MAOS, "começa nas mãos")
	igual(chefe.placas(), ChefeSol.PLACAS_DA_CASCA, "casca inteira")
	var vida := chefe.vida
	igual(chefe.flechada("coracao"), R.RICOCHETEOU, "a flecha no coração ricocheteia")
	igual(chefe.vida, vida, "e não fere")


func teste_a_mao_so_leva_dano_com_o_olho_da_palma_aberto() -> void:
	var chefe := _novo()
	igual(chefe.olho("mao_esq"), O.FECHADO, "o olho começa fechado")
	igual(chefe.flechada("mao_esq"), R.IGNORADA, "fechado, a flecha não fere")
	var limite := 200
	while chefe.olho("mao_esq") != O.ABERTO and limite > 0:
		limite -= 1
		chefe.avancar(0.05)
	igual(chefe.olho("mao_esq"), O.ABERTO, "o olho abre sozinho")
	igual(chefe.flechada("mao_esq"), R.FERIU, "aberto, a flecha fere")


func teste_as_maos_nao_abrem_juntas() -> void:
	var chefe := _novo()
	var juntas := 0
	for i in 200:
		chefe.avancar(0.05)
		if chefe.olho("mao_esq") == O.ABERTO and chefe.olho("mao_dir") == O.ABERTO:
			juntas += 1
	verdadeiro(juntas < 40, "as duas abertas ao mesmo tempo só um pouco (%d de 200 quadros)" % juntas)


func teste_cada_parte_caida_quebra_placas_da_casca() -> void:
	var chefe := _novo()
	_derrubar(chefe, "mao_esq")
	igual(chefe.placas(), ChefeSol.PLACAS_DA_CASCA * 2 / 3, "uma mão: um terço das placas sai")
	_derrubar(chefe, "mao_dir")
	igual(chefe.placas(), ChefeSol.PLACAS_DA_CASCA / 3, "as duas mãos: dois terços")
	_derrubar(chefe, "mascara")
	igual(chefe.placas(), 0, "a máscara: a casca se parte")


func teste_as_duas_maos_caidas_passam_para_a_mascara_e_a_casca_ainda_protege() -> void:
	var chefe := _novo()
	_derrubar(chefe, "mao_esq")
	igual(chefe.fase, F.MAOS, "com uma mão de pé, continua nas mãos")
	igual(_derrubar(chefe, "mao_dir"), R.MUDOU_DE_FASE, "a segunda mão muda a fase")
	igual(chefe.fase, F.MASCARA, "agora a máscara")
	verdadeiro(chefe.vulneravel("mascara"), "a máscara leva dano")
	igual(chefe.flechada("coracao"), R.RICOCHETEOU, "o coração ainda está na casca")


func teste_a_mascara_caida_parte_a_casca_e_o_coracao_so_leva_dano_quando_pulsa_aberto() -> void:
	var chefe := _novo()
	_derrubar(chefe, "mao_esq")
	_derrubar(chefe, "mao_dir")
	igual(_derrubar(chefe, "mascara"), R.MUDOU_DE_FASE, "a máscara caída muda a fase")
	igual(chefe.fase, F.CORACAO, "agora o coração")
	igual(chefe.olho("coracao"), O.FECHADO, "o coração começa fechado")
	igual(chefe.flechada("coracao"), R.IGNORADA, "fechado, não fere (e não ricocheteia: não há casca)")
	var limite := 200
	while chefe.olho("coracao") != O.ABERTO and limite > 0:
		limite -= 1
		chefe.avancar(0.05)
	igual(chefe.flechada("coracao"), R.FERIU, "pulsando aberto, fere")


func teste_o_coracao_ferido_ate_a_vida_do_alto_comeca_a_ascensao_onde_nada_leva_dano() -> void:
	var chefe := _novo()
	_ate_o_coracao(chefe)
	var limite := 400
	var ultima := R.IGNORADA
	while chefe.fase == F.CORACAO and limite > 0:
		limite -= 1
		if chefe.vulneravel("coracao"):
			ultima = chefe.flechada("coracao")
		else:
			chefe.avancar(0.05)
	igual(ultima, R.MUDOU_DE_FASE, "a flecha que leva o coração à vida do alto muda a fase")
	igual(chefe.fase, F.ASCENSAO, "ascensão")
	igual(chefe.vida_da("coracao"), VIDAS["alto"], "o coração guarda a vida do golpe final")
	igual(chefe.partes_vulneraveis(), [], "na ascensão nada leva dano")
	verdadeiro(chefe.chegou_ao_alto(), "chegar ao alto muda a fase")
	igual(chefe.fase, F.ALTO, "o alto")
	verdadeiro(chefe.vulneravel("coracao"), "no alto o coração fica aberto: o golpe final")


func teste_no_alto_a_vida_zero_solta_a_supernova() -> void:
	var chefe := _novo()
	_ate_o_alto(chefe)
	igual(chefe.vida_da("coracao"), 3, "no alto, o coração tem a vida do alto")
	igual(chefe.flechada("coracao"), R.FERIU, "1")
	igual(chefe.flechada("coracao"), R.FERIU, "2")
	igual(chefe.flechada("coracao"), R.SUPERNOVA, "a terceira zera a vida: o colapso e a supernova")
	igual(chefe.vida, 0, "a barra do Sol fica vazia")
	igual(chefe.fase, F.SUPERNOVA, "supernova")
	igual(chefe.partes_vulneraveis(), [], "na supernova nada leva dano")


func teste_sem_as_tres_reliquias_a_supernova_derrete_as_asas() -> void:
	var chefe := _novo(2)
	_ate_o_alto(chefe)
	while chefe.flechada("coracao") != R.SUPERNOVA:
		pass
	igual(chefe.supernova_acabou(), ChefeSol.Desfecho.ICARO_CAI, "duas relíquias não bastam")
	igual(chefe.fase, F.ICARO_CAIU, "final do mito")
	verdadeiro(not chefe.tocou_o_coracao(), "não há voo para tocar o coração")


func teste_com_as_tres_reliquias_vem_o_voo_de_ouro_e_tocar_o_coracao_vence() -> void:
	var chefe := _novo(3)
	_ate_o_alto(chefe)
	while chefe.flechada("coracao") != R.SUPERNOVA:
		pass
	igual(chefe.supernova_acabou(), ChefeSol.Desfecho.ICARO_AGUENTA, "as relíquias viram asas de ouro")
	igual(chefe.fase, F.VOO_DE_OURO, "o voo de ouro")
	igual(chefe.flechada("coracao"), R.IGNORADA, "no voo, a flecha não decide nada")
	verdadeiro(chefe.tocou_o_coracao(), "o golpe final é encostar no coração")
	igual(chefe.fase, F.VENCIDO, "final das asas de ouro")


func teste_no_voo_de_ouro_icaro_nao_morre() -> void:
	var chefe := _novo(3)
	verdadeiro(chefe.icaro_pode_morrer(), "na luta, pode")
	_ate_o_alto(chefe)
	while chefe.flechada("coracao") != R.SUPERNOVA:
		pass
	chefe.supernova_acabou()
	verdadeiro(not chefe.icaro_pode_morrer(), "no voo de ouro, não")


func teste_tocar_o_coracao_fora_do_voo_nao_faz_nada() -> void:
	var chefe := _novo(3)
	_ate_o_alto(chefe)
	verdadeiro(not chefe.tocou_o_coracao(), "no alto, encostar não vence")
	igual(chefe.fase, F.ALTO, "segue no alto")


# --- os ataques ----------------------------------------------------------------------------

func teste_a_mao_avisa_ao_abrir_e_atira_o_leque_quando_abre() -> void:
	var chefe := _novo()
	var ataques := _passar(chefe, 6.0)
	var da_esquerda := ataques.filter(func(a: Dictionary) -> bool: return a["parte"] == "mao_esq")
	verdadeiro(_nomes(da_esquerda).has("abrir"), "a palma avisa (brilho) antes de abrir")
	verdadeiro(_nomes(da_esquerda).has("leque"), "aberta, atira o leque de bolas de fogo")
	verdadeiro(_nomes(da_esquerda).find("abrir") < _nomes(da_esquerda).find("leque"), "o aviso vem antes")


func teste_a_mao_que_sobra_abre_mais_seguido() -> void:
	var com_as_duas := _novo()
	var leques_antes := _nomes(_passar(com_as_duas, 20.0)).count("leque") / 2.0
	var sozinha := _novo()
	_derrubar(sozinha, "mao_esq")
	var leques_sozinha := _nomes(_passar(sozinha, 20.0)).count("leque")
	verdadeiro(leques_sozinha > leques_antes, "sozinha: %d leques em 20 s contra %.1f de cada uma" % [leques_sozinha, leques_antes])


func teste_a_mascara_dispara_o_raio_da_morte_e_chove_lancas_ao_mesmo_tempo() -> void:
	# Decisão E, fase 2: "o raio da morte VARRE a arena [...] ao mesmo tempo, chuva de lanças de luz".
	var chefe := _novo()
	_derrubar(chefe, "mao_esq")
	_derrubar(chefe, "mao_dir")
	var linha := []   # [tempo, ataque]
	var tempo := 0.0
	for i in 400:   # 20 s
		tempo += 0.05
		for a: Dictionary in chefe.avancar(0.05):
			linha.append([tempo, a["ataque"]])
	var raios := linha.filter(func(x: Array) -> bool: return x[1] == "raio_da_morte")
	verdadeiro(raios.size() >= 2, "o raio da morte volta (%d em 20 s)" % raios.size())
	var durante := linha.filter(func(x: Array) -> bool:
		return x[1] == "lancas" and raios.any(func(r: Array) -> bool: return x[0] > r[0] and x[0] < r[0] + 3.5))
	verdadeiro(not durante.is_empty(), "chovem lanças enquanto o raio da morte varre (%d)" % durante.size())

func teste_o_coracao_solta_os_olhos_do_sol_uma_vez_e_orbes_seguidos() -> void:
	var chefe := _novo()
	_ate_o_coracao(chefe)
	var nomes := _nomes(_passar(chefe, 12.0))
	igual(nomes.count("olhos_do_sol"), 1, "os Olhos do Sol saem uma vez e ficam orbitando")
	verdadeiro(nomes.count("orbes") >= 2, "orbes que perseguem (%d em 12 s)" % nomes.count("orbes"))
	verdadeiro(nomes.has("pulsar"), "o coração avisa antes de abrir")


func teste_na_ascensao_os_feixes_comecam_uma_vez_e_continuam_no_alto() -> void:
	var chefe := _novo()
	_ate_o_coracao(chefe)
	while chefe.fase == F.CORACAO:
		if chefe.vulneravel("coracao"):
			chefe.flechada("coracao")
		else:
			chefe.avancar(0.05)
	var nomes := _nomes(_passar(chefe, 5.0))
	igual(nomes.count("feixes"), 1, "os feixes começam a girar uma vez")
	verdadeiro(chefe.feixes_girando(), "e giram durante a ascensão")
	chefe.chegou_ao_alto()
	verdadeiro(chefe.feixes_girando(), "e no alto")


func teste_na_supernova_e_depois_nao_ha_ataques() -> void:
	var chefe := _novo(3)
	_ate_o_alto(chefe)
	while chefe.flechada("coracao") != R.SUPERNOVA:
		pass
	igual(_passar(chefe, 10.0), [], "na supernova, nada")
	verdadeiro(not chefe.feixes_girando(), "os feixes param")
	chefe.supernova_acabou()
	igual(_passar(chefe, 10.0), [], "no voo de ouro, nada")


func teste_o_atalho_de_teste_leva_ao_alto_com_o_coracao_a_um() -> void:
	# F1 (só debug): "Sol a um golpe" põe o chefe no alto com o coração a 1 de vida.
	var chefe := _novo()
	chefe.pular_para_o_fim()
	igual(chefe.fase, F.ALTO, "o alto")
	igual(chefe.placas(), 0, "sem casca")
	igual(chefe.flechada("coracao"), R.SUPERNOVA, "uma flecha e vem a supernova")


# --- o raio da morte e as colunas (Luz e Sombra, só no chefe) ------------------------------

func teste_o_raio_da_morte_acerta_quem_esta_no_caminho() -> void:
	var olho := Vector3(0.0, 12.0, 0.0)
	var chao := Vector3(4.0, 0.0, 0.0)
	var no_caminho := olho.lerp(chao, 0.85)
	verdadeiro(ChefeSol.raio_da_morte_acerta(olho, chao, no_caminho, 1.0, []), "no caminho do raio")
	verdadeiro(not ChefeSol.raio_da_morte_acerta(olho, chao, Vector3(-3.0, 1.0, 0.0), 1.0, []), "longe do raio")


func teste_a_coluna_entre_o_olho_e_icaro_bloqueia_o_raio_da_morte() -> void:
	var olho := Vector3(0.0, 12.0, 0.0)
	var chao := Vector3(8.0, 0.0, 0.0)
	var icaro := olho.lerp(chao, 0.92)                 # perto do chão, atrás da coluna
	var coluna := AABB(Vector3(5.5, 0.0, -1.0), Vector3(0.8, 5.0, 2.0))   # entre o olho e Ícaro
	verdadeiro(ChefeSol.raio_da_morte_acerta(olho, chao, icaro, 1.0, []), "sem coluna, acerta")
	verdadeiro(not ChefeSol.raio_da_morte_acerta(olho, chao, icaro, 1.0, [coluna]), "a coluna faz sombra e protege")


# --- a ascensão ----------------------------------------------------------------------------

func teste_a_ascensao_da_para_subir_so_com_o_pulo() -> void:
	var alcance := Alcance.do_jogo()
	var plataformas: Array = ChefeSol.plataformas_da_ascensao()
	verdadeiro(plataformas.size() >= 6, "pelo menos 6 plataformas")
	for i in range(1, plataformas.size()):
		verdadeiro(alcance.alcanca(plataformas[i - 1], plataformas[i]), "da %d para a %d" % [i - 1, i])
	verdadeiro(plataformas[-1]["y"] >= ChefeSol.ALTURA_DA_ASCENSAO - 3.0, "a última fica perto do alto")
