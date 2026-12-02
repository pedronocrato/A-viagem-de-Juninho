extends RefCounted
## Modelo visual independente. Não altera cápsula, câmera ou movimento.
static func material(cor: String, tecido: bool = false) -> Material:
	if tecido:
		var m := ShaderMaterial.new()
		m.shader = preload("res://arte/tecido.gdshader")
		m.set_shader_parameter("cor", Color(cor))
		return m
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(cor)
	m.roughness = 0.68
	return m

static func esfera(p: Node3D, pos: Vector3, escala: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 16
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	n.scale = escala
	p.add_child(n)
	return n

static func tubo(p: Node3D, pontos: Array[Vector3], raio: float, mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vertices: Array[Vector3] = []
	for i in range(pontos.size()):
		var dir := (pontos[mini(i+1,pontos.size()-1)]-pontos[maxi(i-1,0)]).normalized()
		var eixo := Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT
		var u := dir.cross(eixo).normalized()
		var v := dir.cross(u).normalized()
		for j in range(8):
			var a := j*TAU/8.0
			vertices.append(pontos[i]+raio*(u*cos(a)+v*sin(a)))
	for i in range(pontos.size()-1):
		for j in range(8):
			var a := i*8+j
			var b := i*8+(j+1)%8
			for idx in [a,b,a+8,b,b+8,a+8]: st.add_vertex(vertices[idx])
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = mat
	p.add_child(n)

static func forma(p: Node3D, perfil: Array[Vector3], mat: Material) -> void:
	# Perfil: altura, largura e profundidade. Superfície contínua de roupa.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vertices: Array[Vector3] = []
	for r in perfil:
		for j in range(32):
			var a := j*TAU/32.0
			vertices.append(Vector3(cos(a)*r.y, r.x, sin(a)*r.z))
	for i in range(perfil.size()-1):
		for j in range(32):
			var a := i*32+j
			var b := i*32+(j+1)%32
			for idx in [a,b,a+32,b,b+32,a+32]: st.add_vertex(vertices[idx])
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = mat
	p.add_child(n)

static func criar() -> Node3D:
	var root := Node3D.new()
	root.name = "JuninhoDetalhado"
	var pele := material("#aa704c")
	var verde := material("#456c38",true)
	var jeans := material("#35516d",true)
	var mochila := material("#202e4c",true)
	var costura := material("#8190a2")
	var branco := material("#e7e4da")
	var sola := material("#aaa99f")
	var cabelo := material("#34231c")
	var luz_cacho := material("#493125")
	var escuro := material("#29221e")
	var metal := material("#b9b4a3")
	forma(root,[Vector3(0.88,0,0),Vector3(0.89,0.22,0.14),Vector3(0.94,0.235,0.15),Vector3(1.03,0.215,0.145),Vector3(1.18,0.245,0.16),Vector3(1.36,0.28,0.165),Vector3(1.43,0.255,0.15),Vector3(1.48,0.12,0.10),Vector3(1.48,0,0)],verde)
	esfera(root,Vector3(0,1.50,0),Vector3(0.18,0.22,0.18),pele)
	esfera(root,Vector3(0,1.73,-0.015),Vector3(0.40,0.46,0.365),pele)
	esfera(root,Vector3(0,1.61,-0.06),Vector3(0.29,0.23,0.27),pele)
	for i in range(2):
		var lado := -1.0 if i == 0 else 1.0
		var perna := Node3D.new()
		perna.name = "Perna%d" % i
		perna.position = Vector3(lado*0.115,0.91,0)
		root.add_child(perna)
		forma(perna,[Vector3(-0.76,0,0),Vector3(-0.75,0.078,0.085),Vector3(-0.70,0.09,0.10),Vector3(-0.57,0.083,0.09),Vector3(-0.43,0.085,0.10),Vector3(-0.38,0.10,0.11),Vector3(-0.18,0.115,0.125),Vector3(0,0.12,0.13),Vector3(0.03,0,0)],jeans)
		tubo(perna,[Vector3(lado*0.112,-0.04,0),Vector3(lado*0.105,-0.25,0),Vector3(lado*0.085,-0.50,0),Vector3(lado*0.08,-0.72,0)],0.003,costura)
		esfera(perna,Vector3(0,-0.82,-0.065),Vector3(0.195,0.13,0.32),branco)
		esfera(perna,Vector3(0,-0.87,-0.07),Vector3(0.20,0.045,0.33),sola)
		for j in range(4):
			tubo(perna,[Vector3(-0.055,-0.757,-0.04-j*0.022),Vector3(0,-0.748,-0.045-j*0.022),Vector3(0.055,-0.757,-0.04-j*0.022)],0.004,branco)
		var braco := Node3D.new()
		braco.name = "Braco%d" % i
		braco.position = Vector3(lado*0.285,1.40,0)
		root.add_child(braco)
		esfera(braco,Vector3(lado*0.025,-0.10,0),Vector3(0.205,0.27,0.23),verde)
		esfera(braco,Vector3(lado*0.04,-0.25,0),Vector3(0.125,0.25,0.14),pele)
		esfera(braco,Vector3(lado*0.05,-0.42,-0.01),Vector3(0.105,0.25,0.115),pele)
		esfera(braco,Vector3(lado*0.05,-0.56,-0.01),Vector3(0.105,0.135,0.07),pele)
		for j in range(4):
			var x := lado*0.05-0.034+j*0.022
			tubo(braco,[Vector3(x,-0.59,-0.012),Vector3(x,-0.65,-0.02),Vector3(x,-0.66,-0.035)],0.011,pele)
		tubo(braco,[Vector3(lado*0.005,-0.55,0),Vector3(-lado*0.025,-0.59,-0.01)],0.018,pele)
		esfera(root,Vector3(lado*0.195,1.73,0),Vector3(0.075,0.13,0.07),pele)
		esfera(root,Vector3(lado*0.081,1.76,-0.18),Vector3(0.105,0.075,0.035),branco)
		esfera(root,Vector3(lado*0.081,1.76,-0.200),Vector3(0.044,0.055,0.014),escuro)
		esfera(root,Vector3(lado*0.074,1.775,-0.210),Vector3(0.012,0.015,0.008),branco)
		tubo(root,[Vector3(lado*0.035,1.815,-0.184),Vector3(lado*0.08,1.832,-0.19),Vector3(lado*0.13,1.815,-0.171)],0.012,cabelo)
		# Alça acolchoada segue o ombro, sem atravessar a camiseta.
		tubo(root,[Vector3(lado*0.16,0.99,0.15),Vector3(lado*0.21,1.16,-0.15),Vector3(lado*0.20,1.40,-0.15),Vector3(lado*0.18,1.48,0),Vector3(lado*0.17,1.40,0.23)],0.032,mochila)
	esfera(root,Vector3(0,1.70,-0.20),Vector3(0.08,0.105,0.09),pele)
	tubo(root,[Vector3(-0.065,1.62,-0.17),Vector3(0,1.605,-0.185),Vector3(0.065,1.62,-0.17)],0.007,escuro)
	esfera(root,Vector3(0,1.89,0.015),Vector3(0.435,0.25,0.39),cabelo)
	esfera(root,Vector3(0,1.79,0.105),Vector3(0.39,0.30,0.22),cabelo)
	# Cachos helicoidais: volume com sulcos reais, em vez de bolas.
	for i in range(76):
		var a := i*2.399963
		var h := -0.38 + 1.38*float(i)/76.0
		var r := sqrt(1.0-h*h)
		if h < 0.15 and sin(a) < -0.25:
			continue
		var centro := Vector3(cos(a)*r*0.205,1.86+h*0.23,sin(a)*r*0.19)
		var pts: Array[Vector3] = []
		for j in range(22):
			var t := j/21.0
			var ang := t*TAU*1.6+a
			pts.append(centro+Vector3(cos(ang)*0.039, (t-0.5)*0.075, sin(ang)*0.039))
		tubo(root,pts,0.014,luz_cacho if i%3==0 else cabelo)
	# Mochila de painel achatado com bolso, vivo, zíper e puxadores.
	esfera(root,Vector3(0,1.19,0.225),Vector3(0.43,0.59,0.24),mochila)
	esfera(root,Vector3(0,1.07,0.337),Vector3(0.34,0.25,0.10),mochila)
	var contorno: Array[Vector3] = []
	for j in range(33):
		var a := TAU*j/32.0
		contorno.append(Vector3(sin(a)*0.18,1.20+cos(a)*0.255,0.31))
	tubo(root,contorno,0.006,costura)
	tubo(root,[Vector3(-0.14,1.13,0.383),Vector3(0,1.145,0.389),Vector3(0.14,1.13,0.383)],0.006,metal)
	for x in [-0.02,0.025]:
		tubo(root,[Vector3(x,1.44,0.31),Vector3(x,1.39,0.33)],0.007,metal)
	tubo(root,[Vector3(-0.06,1.45,0.22),Vector3(-0.05,1.51,0.22),Vector3(0.05,1.51,0.22),Vector3(0.06,1.45,0.22)],0.012,mochila)
	_agrupar(root)
	return root


static func _agrupar(pai: Node3D) -> void:
	# Une peças que usam o mesmo material, preservando pivôs de animação.
	var grupos := {}
	for filho in pai.get_children():
		if filho is MeshInstance3D:
			var mat = filho.material_override
			if not grupos.has(mat): grupos[mat] = []
			grupos[mat].append(filho)
		elif filho is Node3D:
			_agrupar(filho)
	for mat in grupos:
		if grupos[mat].size()<2: continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for parte in grupos[mat]:
			st.append_from(parte.mesh,0,parte.transform)
			pai.remove_child(parte)
			parte.free()
		var unido := MeshInstance3D.new()
		unido.mesh = st.commit()
		unido.material_override = mat
		pai.add_child(unido)
