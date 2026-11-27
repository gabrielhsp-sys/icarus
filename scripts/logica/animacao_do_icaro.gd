class_name AnimacaoDoIcaro
extends RefCounted
## Os clipes do Ícaro animado (assets/models/icaro_animado.glb, 2026-11-26). O Idle toca sempre,
## inclusive onde o modelo não tem clipe (andar, cair, planar, tomar dano, morrer); o pulo e o arco
## tocam por cima, cada um só nos seus ossos (OneShot com filtro, em ModeloDoIcaro). O quadril e as
## asas ficam sempre com o Idle: nos clipes de pulo e de arco o quadril vem uns 4,7 m para o lado e
## as asas param no primeiro segundo do Idle (como o arquivo veio).

const IDLE := "Icaro_Idle"
const PULO := "IcaroJump"
const ARCO := "Icaro_Arco"

const OSSOS_DO_PULO := ["mixamorig_LeftUpLeg", "mixamorig_LeftLeg", "mixamorig_LeftFoot", "mixamorig_LeftToeBase",
	"mixamorig_LeftToe_End", "mixamorig_RightUpLeg", "mixamorig_RightLeg", "mixamorig_RightFoot",
	"mixamorig_RightToeBase", "mixamorig_RightToe_End"]
const OSSOS_DO_ARCO := ["mixamorig_LeftShoulder", "mixamorig_LeftArm", "mixamorig_LeftForeArm", "mixamorig_LeftHand",
	"mixamorig_LeftHandIndex1", "mixamorig_LeftHandIndex2", "mixamorig_LeftHandIndex3", "mixamorig_LeftHandIndex4",
	"mixamorig_RightShoulder", "mixamorig_RightArm", "mixamorig_RightForeArm", "mixamorig_RightHand",
	"mixamorig_RightHandIndex1", "mixamorig_RightHandIndex2", "mixamorig_RightHandIndex3", "mixamorig_RightHandIndex4"]
