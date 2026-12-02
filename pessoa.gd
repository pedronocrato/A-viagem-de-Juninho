extends RefCounted
# ConstrÃ³i um personagem humanoide sÃ³ com caixas (sem arte externa).
# O personagem olha para -Z; a mochila fica nas costas (+Z).


static func _caixa(pai: Node3D, tamanho: Vector3, pos: Vector3, cor: Color) -> void:
	var malha := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = tamanho
	malha.mesh = caixa
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	malha.material_override = mat
	malha.position = pos
	pai.add_child(malha)


static func criar(camisa: Color, calca: Color, cabelo: Color, mochila: bool = false,
		capacete: bool = false, uniforme: bool = false) -> Node3D:
	if mochila:
		return preload("res://juninho_detalhado.gd").criar()
	var raiz := _juninho(camisa, calca, cabelo, false)
	if uniforme:
		_oval(raiz, Vector3(0, 2.04, 0), Vector3(0.58, 0.20, 0.54), cabelo)
		_caixa(raiz, Vector3(0.48, 0.055, 0.30), Vector3(0, 1.99, -0.22), cabelo)
		_caixa(raiz, Vector3(0.52, 0.07, 0.35), Vector3(0, 0.88, 0), Color("#172237"))
		_caixa(raiz, Vector3(0.12, 0.15, 0.03), Vector3(0.16, 1.30, -0.20), camisa.darkened(0.25))
	elif capacete:
		_oval(raiz, Vector3(0, 2.05, 0), Vector3(0.62, 0.31, 0.59), Color("#f4f1df"))
		_caixa(raiz, Vector3(0.62, 0.04, 0.60), Vector3(0, 1.98, 0), Color("#ddd9c9"))
		_caixa(raiz, Vector3(0.46, 0.42, 0.03), Vector3(0.26, 1.15, -0.30), Color("#d4e4f3"))
	elif camisa.r > 0.9:
		# Professora de Moda: cabelo atÃ© os ombros, saia e caderno.
		for x in [-0.24, 0.24]:
			_oval(raiz, Vector3(x, 1.67, 0.08), Vector3(0.23, 0.64, 0.35), cabelo)
		_oval(raiz, Vector3(0, 0.66, 0), Vector3(0.60, 0.66, 0.44), calca)
		_caixa(raiz, Vector3(0.32, 0.44, 0.065), Vector3(-0.30, 1.10, -0.27), Color("#244b78"))
	else:
		_oval(raiz, Vector3(0, 1.60, -0.19), Vector3(0.36, 0.19, 0.19), cabelo)
		for x in [-0.10, 0.10]:
			_caixa(raiz, Vector3(0.14, 0.09, 0.025), Vector3(x, 1.80, -0.28), Color("#253449"))
	return raiz


static func animar_passos(modelo: Node3D, angulo: float) -> void:
	modelo.get_node("Perna0").rotation.x = angulo
	modelo.get_node("Perna1").rotation.x = -angulo
	if modelo.has_node("Braco0"):
		modelo.get_node("Braco0").rotation.x = -angulo * 0.75
		modelo.get_node("Braco1").rotation.x = angulo * 0.75

static func _oval(pai: Node3D, pos: Vector3, tamanho: Vector3, cor: Color) -> void:
	var parte := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 24
	esfera.rings = 12
	parte.mesh = esfera
	parte.position = pos
	parte.scale = tamanho
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 0.85
	parte.material_override = mat
	pai.add_child(parte)


static func _juninho(camisa: Color, calca: Color, cabelo: Color, com_mochila: bool = true) -> Node3D:
	var raiz := Node3D.new()
	var pele := Color(0.66, 0.40, 0.26)
	var azul := Color(0.09, 0.22, 0.46)
	_oval(raiz, Vector3(0, 1.15, 0), Vector3(0.65, 0.79, 0.41), camisa)
	_oval(raiz, Vector3(0, 1.75, -0.02), Vector3(0.5, 0.55, 0.47), pele)
	for i in range(2):
		var lado := -1.0 if i == 0 else 1.0
		var perna := Node3D.new()
		perna.name = "Perna%d" % i
		perna.position = Vector3(lado * 0.14, 0.82, 0)
		raiz.add_child(perna)
		_oval(perna, Vector3(0, -0.30, 0), Vector3(0.25, 0.70, 0.28), calca)
		_oval(perna, Vector3(0, -0.70, -0.08), Vector3(0.28, 0.19, 0.43), Color("#edf0ed"))
		_caixa(perna, Vector3(0.25, 0.045, 0.35), Vector3(0, -0.78, -0.07), Color("#b4c6d3"))
		var braco := Node3D.new()
		braco.name = "Braco%d" % i
		braco.position = Vector3(lado * 0.36, 1.42, 0)
		raiz.add_child(braco)
		_oval(braco, Vector3(0, -0.11, 0), Vector3(0.24, 0.32, 0.25), camisa)
		_oval(braco, Vector3(0, -0.36, 0), Vector3(0.17, 0.36, 0.19), pele)
		_oval(braco, Vector3(0, -0.55, 0), Vector3(0.19, 0.20, 0.20), pele)
		_oval(raiz, Vector3(lado * 0.24, 1.75, -0.01), Vector3(0.12, 0.17, 0.12), pele)
		_oval(raiz, Vector3(lado * 0.10, 1.80, -0.235), Vector3(0.075, 0.10, 0.035), Color("#f6ecdd"))
		_oval(raiz, Vector3(lado * 0.10, 1.80, -0.255), Vector3(0.038, 0.062, 0.025), Color("#241d20"))
		if com_mochila:
			_caixa(raiz, Vector3(0.07, 0.54, 0.05), Vector3(lado * 0.20, 1.22, -0.18), azul)
	_oval(raiz, Vector3(0, 1.70, -0.255), Vector3(0.10, 0.12, 0.11), pele.lightened(0.04))
	_oval(raiz, Vector3(0, 1.61, -0.235), Vector3(0.13, 0.025, 0.025), Color("#523126"))
	_oval(raiz, Vector3(0, 1.96, 0.02), Vector3(0.55, 0.30, 0.51), cabelo)
	for i in range(10):
		var a := i * TAU / 10
		_oval(raiz, Vector3(cos(a) * 0.20, 2.01 + 0.04 * sin(a * 3), sin(a) * 0.18),
				Vector3(0.20, 0.20, 0.20), cabelo.lightened(0.035 * (i % 3)))
	if com_mochila:
		_oval(raiz, Vector3(0, 1.19, 0.30), Vector3(0.54, 0.65, 0.31), azul)
		_oval(raiz, Vector3(0, 1.07, 0.45), Vector3(0.37, 0.26, 0.13), azul.lightened(0.17))
		_caixa(raiz, Vector3(0.28, 0.02, 0.02), Vector3(0, 1.16, 0.51), Color("#d0b275"))
	return raiz
