extends CasoDeTeste
## O chefe Sun Lord (PROPOSTA G-052, na estrutura do Moon Lord do Terraria): o núcleo, o olho e
## as duas mãos; cada parte viva ataca no seu ritmo; as partes caem e a batalha muda de fase.
## Os atos (arena, subida com o fogo, alto, supernova) e os finais pelas relíquias continuam.
## Números fixos nestes testes: mãos com 6 flechas, olho com 8, núcleo com 10; ritmo-base 3 s.

const A := ChefeSol.Ato
const F := ChefeSol.Flechada
const VIDAS := {"mao_esq": 6, "mao_dir": 6, "olho": 8, "nucleo": 10}


func _novo(reliquias := 0) -> ChefeSol:
	return ChefeSol.new(VIDAS, 3.0, reliquias)


func _flechar(chefe: ChefeSol, parte: String, quantas: int) -> ChefeSol.Flechada:
	var ultima := F.IGNORADA
	for i in quantas:
		ultima = chefe.flechada(parte)
	return ultima


func _ate_o_alto(chefe: ChefeSol) -> void:
	_flechar(chefe, "mao_esq", 6)
	_flechar(chefe, "mao_dir", 6)
	chefe.chegou_ao_alto()


## Os ataques que começam em `segundos`, de 0,1 em 0,1 s: [{"ataque", "parte"}, ...].
func _ataques_em(chefe: ChefeSol, segundos: float, semente := 1) -> Array:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = semente
	var lista := []
	for i in roundi(segundos / 0.1):
		lista.append_array(chefe.avancar(0.1, sorteio))
	return lista


func teste_comeca_na_arena_e_so_as_maos_levam_dano() -> void:
	var chefe := _novo()
	igual(chefe.ato, A.ARENA, "ato")
	igual(chefe.vida, 30, "vida total: 6 + 6 + 8 + 10")
	verdadeiro(chefe.vulneravel("mao_esq") and chefe.vulneravel("mao_dir"), "as mãos levam dano")
	verdadeiro(not chefe.vulneravel("olho") and not chefe.vulneravel("nucleo"), "o olho e o núcleo, não")
	igual(chefe.flechada("nucleo"), F.IGNORADA, "flecha no núcleo na arena não fere")
	igual(chefe.vida, 30, "nada mudou")


func teste_a_mao_cai_com_a_ultima_flecha_e_depois_ignora_as_outras() -> void:
	var chefe := _novo()
	igual(_flechar(chefe, "mao_esq", 5), F.FERIU, "5 flechas ferem")
	igual(chefe.vida_da("mao_esq"), 1, "sobra 1")
	igual(chefe.flechada("mao_esq"), F.PARTE_CAIU, "a 6ª derruba a mão")
	verdadeiro(not chefe.viva("mao_esq"), "caída")
	igual(chefe.flechada("mao_esq"), F.IGNORADA, "mão caída não leva mais flecha")
	igual(chefe.ato, A.ARENA, "ainda na arena com a outra mão")


func teste_as_duas_maos_caidas_comecam_a_subida_onde_nada_leva_dano() -> void:
	var chefe := _novo()
	_flechar(chefe, "mao_esq", 6)
	igual(_flechar(chefe, "mao_dir", 6), F.MUDOU_DE_ATO, "a última flecha da segunda mão muda o ato")
	igual(chefe.ato, A.SUBIDA, "subida com o fogo")
	igual(chefe.partes_vulneraveis(), [], "na subida nenhuma parte leva dano")


func teste_no_alto_so_o_olho_leva_dano_e_ele_caido_expoe_o_nucleo() -> void:
	var chefe := _novo()
	_ate_o_alto(chefe)
	igual(chefe.ato, A.ALTO, "alto")
	igual(chefe.partes_vulneraveis(), ["olho"], "só o olho")
	igual(_flechar(chefe, "olho", 8), F.PARTE_CAIU, "o olho cai")
	igual(chefe.partes_vulneraveis(), ["nucleo"], "o núcleo fica exposto")
	verdadeiro(chefe.em_furia(), "fase de fúria")


func teste_com_o_nucleo_a_um_golpe_vem_a_supernova() -> void:
	var chefe := _novo()
	_ate_o_alto(chefe)
	_flechar(chefe, "olho", 8)
	igual(_flechar(chefe, "nucleo", 8), F.FERIU, "8 flechas: sobram 2")
	igual(chefe.flechada("nucleo"), F.SUPERNOVA, "a 9ª deixa 1 e chama a supernova")
	igual(chefe.ato, A.SUPERNOVA, "supernova")
	igual(chefe.vida_da("nucleo"), 1, "o núcleo fica com 1")
	igual(chefe.partes_vulneraveis(), [], "durante a supernova nada leva dano")


func teste_sem_as_tres_reliquias_icaro_cai_na_supernova() -> void:
	var chefe := _novo(2)
	_ate_o_alto(chefe)
	_flechar(chefe, "olho", 8)
	_flechar(chefe, "nucleo", 9)
	igual(chefe.supernova_acabou(), ChefeSol.Desfecho.ICARO_CAI, "com 2 relíquias, cai")
	igual(chefe.ato, A.ICARO_CAIU, "fim")


func teste_com_as_tres_reliquias_icaro_aguenta_e_vence_com_mais_uma_flecha() -> void:
	var chefe := _novo(3)
	_ate_o_alto(chefe)
	_flechar(chefe, "olho", 8)
	_flechar(chefe, "nucleo", 9)
	igual(chefe.supernova_acabou(), ChefeSol.Desfecho.ICARO_AGUENTA, "com as 3, aguenta")
	igual(chefe.ato, A.EXAUSTO, "o Sol fica exausto")
	igual(chefe.partes_vulneraveis(), ["nucleo"], "o núcleo exausto leva a última flecha")
	igual(chefe.flechada("nucleo"), F.VENCEU, "e vence")
	igual(chefe.ato, A.VENCIDO, "vencido")


func teste_cada_parte_viva_ataca_no_seu_ritmo_com_os_seus_ataques() -> void:
	# Na arena, em 12 s com ritmo-base 3 s, as quatro partes atacam (é o que faz o Moon Lord
	# difícil: ataques de partes diferentes se sobrepõem), cada uma com os ataques dela.
	var chefe := _novo()
	var ataques := _ataques_em(chefe, 12.0)
	var partes := {}
	for a: Dictionary in ataques:
		partes[a["parte"]] = true
		verdadeiro(a["ataque"] in ChefeSol.ataques_da_parte(A.ARENA, a["parte"], false), "%s é ataque de %s" % [a["ataque"], a["parte"]])
	igual(partes.keys().size(), 4, "as quatro partes atacaram")
	var lancas := ataques.filter(func(a: Dictionary) -> bool: return a["ataque"] == "lancas").size()
	verdadeiro(lancas >= 3 and lancas <= 5, "a mão esquerda ataca a cada ~3 s (%d vezes em 12 s)" % lancas)


func teste_parte_caida_nao_ataca_mais() -> void:
	var chefe := _novo()
	_flechar(chefe, "mao_esq", 6)
	var ataques := _ataques_em(chefe, 20.0)
	verdadeiro(ataques.all(func(a: Dictionary) -> bool: return a["parte"] != "mao_esq"), "a mão caída não ataca")
	verdadeiro(ataques.any(func(a: Dictionary) -> bool: return a["parte"] == "mao_dir"), "a outra continua")


func teste_a_mao_que_sobra_fica_mais_rapida() -> void:
	var inteira := _novo()
	var so_uma := _novo()
	_flechar(so_uma, "mao_esq", 6)
	var antes := _ataques_em(inteira, 30.0).filter(func(a: Dictionary) -> bool: return a["parte"] == "mao_dir").size()
	var depois := _ataques_em(so_uma, 30.0).filter(func(a: Dictionary) -> bool: return a["parte"] == "mao_dir").size()
	verdadeiro(depois > antes, "sozinha, a mão direita ataca mais vezes (%d contra %d)" % [depois, antes])


func teste_na_furia_o_nucleo_ataca_mais_seguido_e_com_mais_ataques() -> void:
	var calmo := _novo()
	_ate_o_alto(calmo)
	var furioso := _novo()
	_ate_o_alto(furioso)
	_flechar(furioso, "olho", 8)
	var antes := _ataques_em(calmo, 30.0).filter(func(a: Dictionary) -> bool: return a["parte"] == "nucleo")
	var depois := _ataques_em(furioso, 30.0).filter(func(a: Dictionary) -> bool: return a["parte"] == "nucleo")
	verdadeiro(depois.size() > antes.size(), "mais ataques do núcleo na fúria (%d contra %d)" % [depois.size(), antes.size()])
	verdadeiro(depois.any(func(a: Dictionary) -> bool: return a["ataque"] in ["lancas", "feixes"]), "na fúria o núcleo herda lanças e feixes")


func teste_a_mesma_parte_nao_repete_o_ataque_em_seguida() -> void:
	var chefe := _novo()
	_ate_o_alto(chefe)
	var do_olho := _ataques_em(chefe, 60.0).filter(func(a: Dictionary) -> bool: return a["parte"] == "olho")
	verdadeiro(do_olho.size() >= 4, "o olho atacou várias vezes")
	for i in range(1, do_olho.size()):
		verdadeiro(do_olho[i]["ataque"] != do_olho[i - 1]["ataque"], "olho: %d diferente do anterior" % i)


func teste_na_subida_so_o_nucleo_ataca_e_sem_lajes_sumindo() -> void:
	var chefe := _novo()
	_flechar(chefe, "mao_esq", 6)
	_flechar(chefe, "mao_dir", 6)
	var ataques := _ataques_em(chefe, 20.0)
	verdadeiro(not ataques.is_empty(), "há ataques na subida")
	verdadeiro(ataques.all(func(a: Dictionary) -> bool: return a["parte"] == "nucleo" and a["ataque"] != "plataformas"), "só o núcleo, sem plataformas")


func teste_na_supernova_e_depois_nao_ha_ataques() -> void:
	var chefe := _novo(3)
	_ate_o_alto(chefe)
	_flechar(chefe, "olho", 8)
	_flechar(chefe, "nucleo", 9)
	igual(_ataques_em(chefe, 30.0), [], "supernova")
	chefe.supernova_acabou()
	igual(_ataques_em(chefe, 30.0), [], "exausto")


func teste_a_subida_do_chefe_da_para_subir_so_com_o_pulo() -> void:
	# As plataformas da subida com o fogo seguem a mesma regra de alcance dos pedaços (sem asas nem dash).
	var alcance := Alcance.do_jogo()
	var plataformas: Array = ChefeSol.plataformas_da_subida()
	verdadeiro(plataformas.size() >= 10, "pelo menos 10 plataformas")
	for i in range(1, plataformas.size()):
		verdadeiro(alcance.alcanca(plataformas[i - 1], plataformas[i]), "da %d para a %d" % [i - 1, i])
	verdadeiro(plataformas[-1]["y"] >= ChefeSol.ALTURA_DA_SUBIDA - 3.0, "a última fica perto do alto")


func teste_o_atalho_de_teste_leva_ao_fim_da_batalha() -> void:
	# F1 (só debug): "Sol a um golpe" põe o chefe no alto, sem olho, com o núcleo a 2 de vida.
	var chefe := _novo()
	chefe.pular_para_o_fim()
	igual(chefe.ato, A.ALTO, "ato final")
	igual(chefe.partes_vulneraveis(), ["nucleo"], "o núcleo exposto")
	igual(chefe.flechada("nucleo"), F.SUPERNOVA, "uma flecha e vem a supernova")


## docs/REWORK.md, "Chefe Sol": "plataformas que somem". No alto (três lajes), some a laje em que
## Ícaro está ou a mais perto dele: ele precisa sair dela durante o aviso (G-046).
func teste_no_alto_as_plataformas_somem() -> void:
	verdadeiro("plataformas" in ChefeSol.ataques_da_parte(A.ALTO, "nucleo", false), "plataformas que somem é ataque do alto")
	verdadeiro(not "plataformas" in ChefeSol.ataques_da_parte(A.SUBIDA, "nucleo", false), "na subida não (o caminho é um só)")


func teste_some_a_laje_mais_perto_de_icaro() -> void:
	var lajes: Array[float] = [-6.5, 0.0, 6.5]
	igual(ChefeSol.laje_que_some(0.3, lajes), 1, "em cima da do meio, some a do meio")
	igual(ChefeSol.laje_que_some(-5.0, lajes), 0, "perto da esquerda, some a da esquerda")
	igual(ChefeSol.laje_que_some(9.0, lajes), 2, "fora das lajes, some a mais perto")
	igual(ChefeSol.laje_que_some(0.0, [] as Array[float]), -1, "sem lajes, nenhuma")
