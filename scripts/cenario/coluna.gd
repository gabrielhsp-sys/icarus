class_name Coluna
extends Node3D
## Coluna grega de Creta, em pé numa plataforma, um pouco atrás do plano do jogo: Ícaro passa
## na frente, sem colidir. É cenário e cobertura (tapa a visão dos guardas) e é sólida para as
## flechas (G-029, Solido); na batalha do chefe também faz sombra (G-030). A origem fica na base.


func _ready() -> void:
	EstiloToon.aplicar($Visual)
	Cobertura.anexar(self, Vector2(0.0, Ajustes.ALTURA_DA_COLUNA / 2.0),
		Vector2(Ajustes.LARGURA_DA_COLUNA, Ajustes.ALTURA_DA_COLUNA))
	Solido.anexar(self, Vector2(0.0, Ajustes.ALTURA_DA_COLUNA / 2.0),
		Vector2(Ajustes.LARGURA_DA_COLUNA, Ajustes.ALTURA_DA_COLUNA))
