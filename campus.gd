extends Node3D

func _ambiente(anoitecer: bool = false) -> void:
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.25, 0.2, 0.5)
	psm.sky_horizon_color = Color(0.95, 0.55, 0.35)
	psm.ground_horizon_color = Color(0.95, 0.55, 0.35)
	psm.ground_bottom_color = Color(0.2, 0.15, 0.3)
	var ceu := Sky.new()
	ceu.sky_material = psm
	var amb := Environment.new()
	amb.background_mode = Environment.BG_SKY
	amb.sky = ceu
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	amb.ambient_light_energy = 0.8
	amb.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = amb
	add_child(we)

	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-35, 30, 0)
	sol.light_color = Color(1.0, 0.82, 0.62)
	if anoitecer:
		psm.sky_top_color = Color(0.075, 0.12, 0.34)
		psm.sky_horizon_color = Color(0.76, 0.43, 0.40)
		psm.ground_horizon_color = psm.sky_horizon_color
		amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		amb.ambient_light_color = Color(0.65, 0.70, 1.0)
		amb.ambient_light_energy = 0.75
		sol.rotation_degrees = Vector3(-27, -35, 0)
		sol.light_energy = 0.75
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 55.0
	add_child(sol)
	_decorar_entorno()


# --------------------------------------------------------------- utilitários
func _malha(pai: Node3D, tam: Vector3, pos: Vector3, cor: Color, brilho: bool = false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	if cor.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if brilho:
		mat.emission_enabled = true
		mat.emission = cor
		mat.emission_energy_multiplier = 0.35
	m.material_override = mat
	m.position = pos
	pai.add_child(m)
	return m


func _solido(pos: Vector3, tam: Vector3, cor: Color) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	corpo.position = pos
	var superficie := _malha(corpo, tam, Vector3.ZERO, cor)
	if tam.y <= 1.1 and tam.x >= 3.0 and tam.z >= 3.0:
		var material := ShaderMaterial.new()
		material.shader = preload("res://arte/piso.gdshader")
		material.set_shader_parameter("cor_base", cor)
		superficie.material_override = material
		for x in [-1.0, 1.0]:
			_malha(corpo, Vector3(0.08, 0.04, tam.z), Vector3(x * (tam.x / 2.0 - 0.07), tam.y / 2.0 + 0.01, 0), Color("#d6c6a2"))

	if tam.y > 8.0 and tam.z > 10.0:
		for altura in [-2.0, 1.0, 4.0, 7.0]:
			_malha(corpo, Vector3(tam.x + 0.12, 0.12, tam.z), Vector3(0, altura, 0), Color("#38495d"))
		for z in range(-int(tam.z / 2), int(tam.z / 2), 6):
			_malha(corpo, Vector3(tam.x + 0.18, tam.y, 0.20), Vector3(0, 0, z), Color("#87949f"))
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	corpo.add_child(col)
	add_child(corpo)
	return corpo


func _texto3d(pai: Node3D, texto: String, pos: Vector3, fonte: int, cor: Color,
		billboard: bool = true, pixel: float = 0.01, contorno: int = 10) -> Label3D:
	var t := Label3D.new()
	t.text = texto
	t.position = pos
	t.font_size = fonte
	t.pixel_size = pixel
	t.modulate = cor
	t.outline_size = contorno
	if billboard:
		t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	pai.add_child(t)
	return t


func _poste(pos: Vector3) -> void:
	var p := Node3D.new()
	p.position = pos
	add_child(p)
	_malha(p, Vector3(0.15, 3.4, 0.15), Vector3(0, 1.7, 0), Color(0.08, 0.08, 0.2))
	_malha(p, Vector3(0.65, 0.09, 0.65), Vector3(0, 3.9, 0), Color("#172637"))
	_malha(p, Vector3(0.65, 0.09, 0.65), Vector3(0, 3.3, 0), Color("#172637"))
	_malha(p, Vector3(0.5, 0.5, 0.5), Vector3(0, 3.6, 0), Color(1.0, 0.85, 0.4), true)
	var luz := OmniLight3D.new()
	luz.position = Vector3(0, 3.6, 0)
	luz.light_color = Color(1.0, 0.8, 0.5)
	luz.light_energy = 1.5
	luz.omni_range = 9.0
	luz.free() # Luminária emissiva; iluminação principal usa sol + ambiente.


func _arbusto(pos: Vector3, tamanho: float = 1.0, cor: Color = Color(0.2, 0.5, 0.22)) -> void:
	var m := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radial_segments = 16
	esfera.rings = 8
	esfera.radius = 0.8 * tamanho
	esfera.height = 1.2 * tamanho
	m.mesh = esfera
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	m.material_override = mat
	m.position = pos
	add_child(m)


func _portao(pos: Vector3) -> Dictionary:
	var corpo := StaticBody3D.new()
	corpo.position = pos
	add_child(corpo)
	var cerca := _malha(corpo, Vector3(12, 3, 0.2), Vector3(0, 1.5, 0), Color(0.25, 0.25, 0.3, 0.7))
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(12, 3, 0.2)
	col.shape = forma
	col.position = Vector3(0, 1.5, 0)
	corpo.add_child(col)
	_malha(corpo, Vector3(0.4, 3.2, 0.4), Vector3(-5.8, 1.6, 0), Color(0.95, 0.75, 0.1))
	_malha(corpo, Vector3(0.4, 3.2, 0.4), Vector3(5.8, 1.6, 0), Color(0.95, 0.75, 0.1))
	var placa := _malha(corpo, Vector3(4, 1.4, 0.15), Vector3(0, 3.4, 0.2), Color(0.8, 0.1, 0.1))
	var rotulo := _texto3d(corpo, "SAÍDA\nBLOQUEADA", Vector3(0, 3.4, 0.3), 64, Color.WHITE, false, 0.01, 0)
	var seta := _texto3d(corpo, ">>", Vector3(0, 1.6, 0.3), 160, Color(0.3, 0.5, 1.0), false, 0.01, 0)
	seta.visible = false
	return {"corpo": corpo, "cerca": cerca, "placa": placa, "rotulo": rotulo, "seta": seta}


func _decorar_entorno() -> void:
	# Somente malhas decorativas: nenhuma colisão ou mudança nas plataformas.
	var jardim := Node3D.new()
	jardim.name = "PaisagismoVisual"
	add_child(jardim)
	_malha(jardim, Vector3(110, 0.3, 160), Vector3(0, -12, -40), Color("#263e37"))
	for z in range(10, -80, -9):
		for lado in [-1, 1]:
			var x := float(lado) * 14.0
			_malha(jardim, Vector3(0.55, 7.5, 0.55), Vector3(x, -0.5, z), Color("#574d48"))
			for i in range(4):
				var copa := MeshInstance3D.new()
				var esfera := SphereMesh.new()
				esfera.radial_segments = 12
				esfera.rings = 6
				esfera.radius = 2.0
				esfera.height = 3.4
				copa.mesh = esfera
				copa.position = Vector3(x + cos(i * 2.0) * 1.2, 3.0 + sin(i) * 0.6, z + sin(i * 2.0))
				var material := StandardMaterial3D.new()
				material.albedo_color = Color("#315d4d").lightened(i * 0.035)
				material.roughness = 0.95
				copa.material_override = material
				jardim.add_child(copa)
