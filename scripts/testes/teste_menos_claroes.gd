extends CasoDeTeste
## "Menos clarões" (G-045, menu de pausa) vale para todo clarão e raio, não só para o flash de dano
## (bloco 8 do polimento, fechado em 2026-11-16).


func _com_menos_claroes(ligado: bool, medir: Callable) -> float:
	var antes: bool = Sons.opcoes.menos_claroes
	Sons.opcoes.menos_claroes = ligado
	var valor: float = medir.call()
	Sons.opcoes.menos_claroes = antes
	return valor


func _intensidade_do_raio_de_luz() -> float:
	var raio := RaioDeLuz.new()
	raio.mostrar(Vector3.ZERO, Vector3(0.0, -10.0, 0.0), 1.0)
	var valor: float = raio.material_override.get_shader_parameter("intensidade")
	raio.free()
	return valor


func teste_o_raio_de_luz_fica_mais_fraco_com_menos_claroes() -> void:
	var normal := _com_menos_claroes(false, _intensidade_do_raio_de_luz)
	var fraco := _com_menos_claroes(true, _intensidade_do_raio_de_luz)
	verdadeiro(fraco < normal * 0.75, "raio de luz: %.2f com menos clarões contra %.2f" % [fraco, normal])


func teste_o_brilho_somado_ao_ambiente_respeita_menos_claroes() -> void:
	var normal := _com_menos_claroes(false, func() -> float: return Efeitos.brilho_do_ambiente(1.4))
	var fraco := _com_menos_claroes(true, func() -> float: return Efeitos.brilho_do_ambiente(1.4))
	quase_igual(normal, 1.4, "sem a opção, o brilho é o pedido")
	verdadeiro(fraco < normal * 0.75, "bloom: %.2f com menos clarões contra %.2f" % [fraco, normal])


func teste_o_raio_de_zeus_fica_mais_fraco_com_menos_claroes() -> void:
	var normal := _com_menos_claroes(false, func() -> float: return Efeitos.energia_do_raio_de_zeus())
	var fraco := _com_menos_claroes(true, func() -> float: return Efeitos.energia_do_raio_de_zeus())
	verdadeiro(fraco < normal * 0.75, "raio de Zeus: %.2f com menos clarões contra %.2f" % [fraco, normal])
