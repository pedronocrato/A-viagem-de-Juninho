extends Control

var creditos := AcceptDialog.new()

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var fundo := ColorRect.new()
	fundo.color = Color("#101c30")
	add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var imagem := TextureRect.new()
	imagem.texture = load("res://arte/campus-menu.png")
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(imagem)
	imagem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sombra := TextureRect.new()
	var gradiente := Gradient.new()
	gradiente.set_color(0, Color("#101c30"))
	gradiente.set_color(1, Color(0.04, 0.08, 0.16, 0.12))
	gradiente.add_point(0.52, Color(0.04, 0.08, 0.16, 0.94))
	var textura := GradientTexture2D.new()
	textura.gradient = gradiente
	textura.fill_from = Vector2.ZERO
	textura.fill_to = Vector2.RIGHT
	sombra.texture = textura
	add_child(sombra)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margem := MarginContainer.new()
	add_child(margem)
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 48)
	var centro := VBoxContainer.new()
	centro.alignment = BoxContainer.ALIGNMENT_CENTER
	centro.add_theme_constant_override("separation", 18)
	margem.add_child(centro)
	_texto(centro, "UMA AVENTURA PELO CAMPUS", 14, Color("#efc477"))
	_texto(centro, "A viagem\nde Juninho", 60, Color("#fff5df"))
	_texto(centro, "Primeiro dia. Um campus inteiro para descobrir.", 18, Color("#b9c7d7"))
	var espaco := Control.new()
	espaco.custom_minimum_size.y = 12
	centro.add_child(espaco)
	_botao(centro, "Iniciar viagem  →", _iniciar, true).grab_focus()
	_botao(centro, "Créditos", _creditos)
	_botao(centro, "Sair", get_tree().quit)
	creditos.title = "Créditos"
	creditos.dialog_text = "Mateus Farias\nPedro Roberto\nDavi de Cerqueira\n\nComputação · Universidade de Fortaleza"
	add_child(creditos)

func _texto(pai: Node, texto: String, tamanho: int, cor: Color) -> void:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	pai.add_child(rotulo)

func _botao(pai: Node, texto: String, acao: Callable, principal: bool = false) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.custom_minimum_size = Vector2(280, 48)
	botao.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	botao.add_theme_font_size_override("font_size", 20)
	botao.add_theme_color_override("font_color", Color("#17283b") if principal else Color("#f3ead9"))
	for cor_estado in ["font_focus_color", "font_hover_color", "font_pressed_color"]:
		botao.add_theme_color_override(cor_estado, Color("#17283b") if principal else Color("#f3ead9"))
	for estado in ["normal", "hover", "pressed", "focus"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("#efc477") if principal else Color("#1b3048")
		if estado == "hover":
			estilo.bg_color = estilo.bg_color.lightened(0.12)
		estilo.set_corner_radius_all(8)
		estilo.set_content_margin_all(12)
		if estado == "focus":
			estilo.set_border_width_all(2)
			estilo.border_color = Color.WHITE
		botao.add_theme_stylebox_override(estado, estilo)
	botao.pressed.connect(acao)
	pai.add_child(botao)
	return botao

func _iniciar() -> void:
	get_node("/root/Viagem").nova_viagem()
	get_tree().change_scene_to_file("res://Etapa4.tscn")

func _creditos() -> void:
	creditos.popup_centered()

