extends CanvasLayer
## Ilustração entre blocos. Pausa a partida sem modificar seu progresso.
signal terminou

var pronta := false
var encerrando := false
var pausa_anterior := false
var mouse_anterior: int
var tela: Control

func mostrar(imagem: String, destino: String) -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	pausa_anterior = get_tree().paused
	mouse_anterior = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	tela = Control.new()
	tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tela)
	var fundo := ColorRect.new()
	fundo.color = Color(0.02, 0.03, 0.07)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tela.add_child(fundo)
	var arte := TextureRect.new()
	arte.texture = load(imagem)
	arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tela.add_child(arte)
	var rodape := PanelContainer.new()
	rodape.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	rodape.offset_top = -112
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.025, 0.045, 0.1, 0.92)
	estilo.border_color = Color(0.85, 0.67, 0.36)
	estilo.border_width_top = 2
	estilo.content_margin_left = 32
	estilo.content_margin_right = 32
	rodape.add_theme_stylebox_override("panel", estilo)
	tela.add_child(rodape)
	var linha := HBoxContainer.new()
	rodape.add_child(linha)
	var titulo := Label.new()
	titulo.text = "PRÓXIMA PARADA\n" + destino
	titulo.add_theme_font_size_override("font_size", 24)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(titulo)
	var continuar := Button.new()
	continuar.text = "Continuar  ›"
	continuar.custom_minimum_size = Vector2(160, 48)
	continuar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	continuar.pressed.connect(_continuar)
	linha.add_child(continuar)
	var dica := Label.new()
	dica.text = "  Espaço / Enter"
	linha.add_child(dica)
	tela.modulate.a = 0.0
	await create_tween().tween_property(tela, "modulate:a", 1.0, 0.3).finished
	pronta = true

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_continuar()

func _continuar() -> void:
	if not pronta or encerrando:
		return
	encerrando = true
	await create_tween().tween_property(tela, "modulate:a", 0.0, 0.25).finished
	get_tree().paused = pausa_anterior
	Input.mouse_mode = mouse_anterior
	terminou.emit()
	queue_free()
