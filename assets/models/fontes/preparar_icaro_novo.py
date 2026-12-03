# Prepara o Ícaro novo (Icaro.blend de 2026-11-27) com as animações antigas (icaro.glb).
# Roda em: blender --background --factory-startup --offline-mode --python este.py -- <blend_novo> <glb_antigo> <blend_saida> <glb_saida>
# Trabalha numa cópia; nada é salvo por cima da entrada.
#
# Conversão (decisões 1 e 9 de Gabriel): para cada peça animada p e cada quadro-chave A(t) do clipe antigo,
# o movimento em relação ao repouso antigo, Delta(t) = A(t) @ R_antigo^-1 (no espaço do pai), é aplicado ao
# repouso novo, com o pivô levado para o ponto correspondente da peça nova (mesma posição relativa na caixa
# da peça). Com o repouso novo = (T_antigo + o, Q_antigo, |S_antigo|), isso dá chaves exatas:
#   translação = translação antiga + o;  rotação = rotação antiga;  escala = escala antiga * sinal(S_antigo).
# Nenhuma pose é criada: o mesmo movimento, só que sobre o repouso novo.
import bpy, sys, json, struct, bmesh
from mathutils import Vector, Quaternion, Matrix

args = sys.argv[sys.argv.index("--") + 1:]
BLEND_NOVO, GLB_ANTIGO, BLEND_SAIDA, GLB_SAIDA = args[:4]

# peça animada -> [peça principal do modelo novo, acessórios...]; acessório: (nome no .blend, nome novo)
GRUPOS = {
    "Corpo": ("Corpo", [("Cylinder.003", "Alça_Dir"), ("Cylinder.002", "Alça_Esq"),
                        ("Decoração_Cinto_1", "Decoração_Cinto_1"), ("Decoração_Cinto_1.001", "Decoração_Cinto_3"),
                        ("Decoração_Cinto_2", "Decoração_Cinto_2"), ("Fivela", "Fivela"), ("Medalhão", "Medalhão")]),
    "Cabeça": ("Cabeça", [("Cylinder.010", "Cabelo"), ("Cube.002", "Louro_Dir"), ("Cube.001", "Louro_Esq"),
                          ("Cylinder", "Boca"), ("Olhos", "Olhos"), ("Sombrancelhas", "Sombrancelhas"),
                          ("Icosphere", "Olho_Dir"), ("Icosphere.002", "Brilho_Olho_Dir"),
                          ("Icosphere.001", "Olho_Esq"), ("Icosphere.003", "Brilho_Olho_Esq")]),
    "Asa_Dir": ("Asa_Dir", []),
    "Asa_Esq": ("Asa_Esq", []),
    "Braço_Dir": ("Cylinder.029", [("Cylinder.007", "Bracelete_Dir")]),
    "Braço_Esq": ("Cylinder.001", [("Cylinder.006", "Bracelete_Esq")]),
    "Perna_Dir": ("Perna_Dir", [("Cylinder.004", "Sandália_Dir"), ("Cube", "Sola_Dir")]),
    "Perna_Esq": ("Perna_Dir.001", [("Cylinder.005", "Sandália_Esq"), ("Cube.003", "Sola_Esq")]),
}
PECAS = list(GRUPOS)
CLIPES = ["Parado", "Andar", "Subindo", "Caindo", "Planar"]


def rel(*a):
    print("RESULTADO", *a)


# --- 1. modelo novo: malhas avaliadas (modificadores aplicados), no espaço do mundo -------------------
bpy.ops.wm.open_mainfile(filepath=BLEND_NOVO, load_ui=False)
sc = bpy.context.scene
FPS = sc.render.fps
novos = {o.name: o for o in bpy.data.objects if o.type == "MESH"}
esperados = {p for p, _ in GRUPOS.values()} | {a for _, ac in GRUPOS.values() for a, _ in ac}
assert set(novos) == esperados, ("peças diferentes do esperado", set(novos) ^ esperados)
NIVEL_DA_SUBDIVISAO = 1   # no Blender: 3 na viewport, 2 no render; 3 dava ~800 mil triângulos
for o in novos.values():
    for m in o.modifiers:
        if m.type == "SUBSURF":
            m.levels = min(m.levels, NIVEL_DA_SUBDIVISAO)
dg = bpy.context.evaluated_depsgraph_get()
malha_mundo = {}
negativas = []
for nome, o in novos.items():
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    m = o.matrix_world.copy()
    me.transform(m)
    if m.determinant() < 0:
        me.flip_normals()   # Mesh.transform inverte a ordem dos vértices com matriz negativa; volta
        negativas.append(nome)
    malha_mundo[nome] = me
corpo_novo_origem = novos["Corpo"].matrix_world.translation.copy()
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
rel("escala negativa aplicada em", len(negativas), sorted(negativas))

# --- 2. modelo antigo: repouso (do JSON) e malhas -------------------------------------------------------
d = open(GLB_ANTIGO, "rb").read()
n = struct.unpack("<I", d[12:16])[0]
j = json.loads(d[20:20 + n])


def trs_blender(nd):
    t = nd.get("translation", [0, 0, 0]); r = nd.get("rotation", [0, 0, 0, 1]); s = nd.get("scale", [1, 1, 1])
    return Vector((t[0], -t[2], t[1])), Quaternion((r[3], r[0], -r[2], r[1])), Vector((s[0], s[2], s[1]))


repouso = {nd["name"]: trs_blender(nd) for nd in j["nodes"]}
bpy.ops.import_scene.gltf(filepath=GLB_ANTIGO)
antigos = {o.name: o for o in bpy.data.objects}
for p in PECAS:
    assert p in antigos, p


def mat(trs):
    return Matrix.LocRotScale(trs[0], trs[1], trs[2])


R_corpo = mat(repouso["Corpo"])
mundo_antigo = {p: (R_corpo if p == "Corpo" else R_corpo @ mat(repouso[p])) for p in PECAS}


def caixa(pontos):
    xs = [v.x for v in pontos]; ys = [v.y for v in pontos]; zs = [v.z for v in pontos]
    return Vector((min(xs), min(ys), min(zs))), Vector((max(xs), max(ys), max(zs)))


caixa_antiga = {p: caixa([mundo_antigo[p] @ v.co for v in antigos[p].data.vertices]) for p in PECAS}

# quadros-chave antigos (já em Blender), por clipe e peça: lista de (quadro, T, Q, S)
chaves = {c: {} for c in CLIPES}
for p in PECAS:
    for faixa in antigos[p].animation_data.nla_tracks:
        for tira in faixa.strips:
            acao = tira.action
            cb = acao.layers[0].strips[0].channelbag(tira.action_slot)
            fc = {(f.data_path, f.array_index): f for f in cb.fcurves}
            quadros = sorted({round(k.co.x, 4) for f in cb.fcurves for k in f.keyframe_points})
            lista = []
            for q in quadros:
                T = Vector([fc[("location", i)].evaluate(q) for i in range(3)])
                Q = Quaternion([fc[("rotation_quaternion", i)].evaluate(q) for i in range(4)])
                S = Vector([fc[("scale", i)].evaluate(q) for i in range(3)])
                lista.append((q, T, Q, S))
            chaves[acao.name][p] = lista
for c in CLIPES:
    assert set(chaves[c]) == set(PECAS), (c, chaves[c].keys())
    rel("clipe", c, "quadros", len(chaves[c]["Corpo"]), "de", chaves[c]["Corpo"][0][0], "a", chaves[c]["Corpo"][-1][0])

# --- 3. referencial: o novo é o antigo deslocado; leva as malhas novas para o referencial antigo --------
s = corpo_novo_origem - repouso["Corpo"][0]
rel("deslocamento do modelo novo", tuple(round(x, 4) for x in s))
for me in malha_mundo.values():
    me.transform(Matrix.Translation(-s))

# pivô novo = mesma posição relativa na caixa da peça (Corpo: a própria origem)
caixa_nova = {p: caixa([v.co for v in malha_mundo[GRUPOS[p][0]].vertices]) for p in PECAS}
o_mundo = {}
for p in PECAS:
    piv = mundo_antigo[p].translation
    if p == "Corpo":
        o_mundo[p] = Vector((0, 0, 0))
        continue
    mn_a, mx_a = caixa_antiga[p]; mn_n, mx_n = caixa_nova[p]
    rel_ = Vector([(piv[i] - mn_a[i]) / (mx_a[i] - mn_a[i]) for i in range(3)])
    piv_novo = Vector([mn_n[i] + rel_[i] * (mx_n[i] - mn_n[i]) for i in range(3)])
    o_mundo[p] = piv_novo - piv
    rel("pivô", p, "antigo", tuple(round(x, 3) for x in piv), "novo", tuple(round(x, 3) for x in piv_novo),
        "posição relativa", tuple(round(x, 2) for x in rel_))
lin_corpo_inv = R_corpo.to_3x3().inverted()
o_local = {p: (o_mundo[p] if p == "Corpo" else lin_corpo_inv @ o_mundo[p]) for p in PECAS}

# limpa o antigo
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
for me in list(bpy.data.meshes):
    if me.users == 0 and me not in malha_mundo.values():
        bpy.data.meshes.remove(me)


# --- 4. normais para fora: confere (fração da área virada para fora do centro da peça) e corrige --------
def fora(me):
    centro = sum((v.co for v in me.vertices), Vector()) / max(1, len(me.vertices))
    a_fora = a_total = 0.0
    for f in me.polygons:
        a_total += f.area
        if f.normal.dot(f.center - centro) > 0:
            a_fora += f.area
    return a_fora / a_total if a_total else 1.0


for nome, me in sorted(malha_mundo.items()):
    antes = fora(me)
    bm = bmesh.new(); bm.from_mesh(me)
    bm.normal_update()
    velhas = [f.normal.copy() for f in bm.faces]
    abertas = sum(1 for e in bm.edges if len(e.link_faces) != 2)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    viradas = sum(1 for f, v in zip(bm.faces, velhas) if f.normal.dot(v) < 0)
    bm.to_mesh(me); bm.free()
    rel("normais", nome, "faces %d, bordas abertas %d, viradas para fora %d (%.0f%%), área para fora (centro) %.2f -> %.2f"
        % (len(me.polygons), abertas, viradas, 100.0 * viradas / max(1, len(me.polygons)), antes, fora(me)))

# --- 5. monta a hierarquia nova ---------------------------------------------------------------------
repouso_novo = {}
for p in PECAS:
    T, Q, S = repouso[p]
    repouso_novo[p] = (T + o_local[p], Q.copy(), Vector([abs(x) for x in S]))
mundo_novo = {p: (mat(repouso_novo["Corpo"]) if p == "Corpo" else mat(repouso_novo["Corpo"]) @ mat(repouso_novo[p]))
              for p in PECAS}
objs = {}
for p in ["Corpo"] + [x for x in PECAS if x != "Corpo"]:
    principal, acessorios = GRUPOS[p]
    me = malha_mundo[principal]
    me.transform(mundo_novo[p].inverted())
    me.name = p
    ob = bpy.data.objects.new(p, me)
    sc.collection.objects.link(ob)
    ob.rotation_mode = "QUATERNION"
    T, Q, S = repouso_novo[p]
    ob.location, ob.rotation_quaternion, ob.scale = T, Q, S
    if p != "Corpo":
        ob.parent = objs["Corpo"]
        ob.matrix_parent_inverse = Matrix.Identity(4)
    objs[p] = ob
    for nome_velho, nome_novo in acessorios:
        mea = malha_mundo[nome_velho]
        mea.transform(mundo_novo[p].inverted())
        mea.name = nome_novo
        oa = bpy.data.objects.new(nome_novo, mea)
        sc.collection.objects.link(oa)
        oa.parent = ob
        oa.matrix_parent_inverse = Matrix.Identity(4)
bpy.context.view_layer.update()
for p in PECAS:
    det = objs[p].matrix_world.determinant()
    erro = (objs[p].matrix_world - mundo_novo[p])
    rel("repouso", p, "det %.4f" % det, "erro %.2e" % max(abs(x) for linha in erro for x in linha))

# --- 6. clipes convertidos, um por faixa de NLA (como no .glb antigo) ---------------------------------
sinal = {p: Vector([1 if x >= 0 else -1 for x in repouso[p][2]]) for p in PECAS}
for c in CLIPES:
    acao = bpy.data.actions.new(c)
    for p in PECAS:
        ob = objs[p]
        ad = ob.animation_data or ob.animation_data_create()
        ad.action = acao
        lista = chaves[c][p]
        def canal(caminho, i, valores):
            f = acao.fcurve_ensure_for_datablock(ob, caminho, index=i)
            f.keyframe_points.add(len(valores))
            for k, (q, v) in zip(f.keyframe_points, valores):
                k.co = (q, v); k.interpolation = "LINEAR"
            f.update()
        for i in range(3):
            canal("location", i, [(q, T[i] + o_local[p][i]) for q, T, Q, S in lista])
            canal("scale", i, [(q, S[i] * sinal[p][i]) for q, T, Q, S in lista])
        for i in range(4):
            canal("rotation_quaternion", i, [(q, Q[i]) for q, T, Q, S in lista])
        faixa = ad.nla_tracks.new()
        faixa.name = c
        tira = faixa.strips.new(c, int(lista[0][0]), acao)
        tira.action_slot = ad.action_slot
        ad.action = None
    rel("clipe convertido", c)

# conferência: em cada quadro-chave, a peça nova anda igual à antiga (Delta igual), no espaço do pai
erro_max = 0.0
for c in CLIPES:
    for p in PECAS:
        for q, T, Q, S in chaves[c][p]:
            A = Matrix.LocRotScale(T, Q, S)
            delta_antigo = A @ mat(repouso[p]).inverted()
            An = Matrix.LocRotScale(T + o_local[p], Q, Vector([S[i] * sinal[p][i] for i in range(3)]))
            delta_novo = Matrix.Translation(-o_local[p]) @ An @ mat(repouso_novo[p]).inverted() @ Matrix.Translation(o_local[p])
            erro_max = max(erro_max, max(abs(x) for linha in (delta_novo - delta_antigo) for x in linha))
rel("diferença máxima entre o movimento antigo e o novo (matriz)", "%.2e" % erro_max)

caixa_total = caixa([ob.matrix_world @ v.co for ob in bpy.data.objects for v in ob.data.vertices])
rel("caixa do modelo novo em repouso", tuple(round(x, 4) for x in caixa_total[0]), tuple(round(x, 4) for x in caixa_total[1]))
rel("fps", FPS, "objetos", len(bpy.data.objects), "vértices", sum(len(o.data.vertices) for o in bpy.data.objects),
    "triângulos", sum(len(p.vertices) - 2 for o in bpy.data.objects for p in o.data.polygons))

bpy.ops.wm.save_as_mainfile(filepath=BLEND_SAIDA, compress=True)
bpy.ops.export_scene.gltf(filepath=GLB_SAIDA, export_format="GLB", export_yup=True, export_apply=False,
                          export_animations=True, export_animation_mode="NLA_TRACKS", export_force_sampling=True,
                          export_optimize_animation_size=False, export_optimize_animation_keep_anim_object=True,
                          export_cameras=False, export_lights=False)
rel("salvo", BLEND_SAIDA, GLB_SAIDA)
