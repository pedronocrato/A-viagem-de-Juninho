extends CanvasLayer
# HUD: contador de roupas (canto superior), avisos (topo) e caixa de diálogo.

signal dialogo_fechado

const AZUL := Color(0.05, 0.1, 0.28)

var ativo := false  # true enquanto há diálogo aberto

var _linhas: Array = []
var _indice := 0
var _toast_id := 0
var _lbl_roupas: Label
var _icone_contador: TextureRect
var _lbl_toast: Label
var _caixa: PanelContainer
var _lbl_nome: Label
var _lbl_texto: Label


func _ready() -> void:
	_montar_contador()
	_montar_toast()
	_montar_dialogo()


func _estilo(fundo: Color, borda: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(3)
	s.set_corner_radius_all(14)
	s.set_content_margin_all(14)
	return s


func _label(tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	return l


func _montar_contador() -> void:
	var painel := PanelContainer.new()
	painel.add_theme_stylebox_override("panel", _estilo(AZUL, Color(0.35, 0.55, 1.0)))
	painel.position = Vector2(20, 20)
	_lbl_roupas = _label(30, Color.WHITE)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	_icone_contador = TextureRect.new()
	_icone_contador.custom_minimum_size = Vector2(36, 36)
	_icone_contador.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icone_contador.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icone_contador.hide()
	linha.add_child(_icone_contador)
	linha.add_child(_lbl_roupas)
	painel.add_child(linha)
	add_child(painel)


func _montar_toast() -> void:
	_lbl_toast = _label(28, Color.WHITE)
	_lbl_toast.add_theme_color_override("font_outline_color", AZUL)
	_lbl_toast.add_theme_constant_override("outline_size", 8)
	_lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_lbl_toast.offset_left = -400
	_lbl_toast.offset_right = 400
	_lbl_toast.offset_top = 24
	_lbl_toast.offset_bottom = 70
	_lbl_toast.visible = false
	add_child(_lbl_toast)


func _montar_dialogo() -> void:
	_caixa = PanelContainer.new()
	_caixa.add_theme_stylebox_override("panel", _estilo(Color(0.98, 0.98, 1.0), AZUL))
	_caixa.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_caixa.offset_left = 80
	_caixa.offset_right = -80
	_caixa.offset_top = -190
	_caixa.offset_bottom = -30
	_caixa.visible = false

	var v := VBoxContainer.new()
	_lbl_nome = _label(26, Color(0.1, 0.3, 0.8))
	_lbl_texto = _label(30, AZUL)
	_lbl_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_texto.custom_minimum_size = Vector2(400, 0)
	var dica := _label(18, Color(0.4, 0.4, 0.5))
	dica.text = "Espaço para avançar"
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	v.add_child(_lbl_nome)
	v.add_child(_lbl_texto)
	v.add_child(dica)
	_caixa.add_child(v)
	add_child(_caixa)


func set_roupas(n: int, total: int) -> void:
	set_contagem("Roupas", n, total)


func set_contagem(icone: String, n: int, total: int) -> void:
	_lbl_roupas.text = "%s  %d/%d" % [icone, n, total]


func set_contagem_com_arte(icone: Texture2D, n: int, total: int) -> void:
	_icone_contador.texture = icone
	_icone_contador.show()
	_lbl_roupas.text = "%d/%d" % [n, total]


func toast(texto: String, segundos: float = 2.0) -> void:
	_toast_id += 1
	var meu := _toast_id
	_lbl_toast.text = texto
	_lbl_toast.visible = true
	await get_tree().create_timer(segundos).timeout
	if meu == _toast_id:
		_lbl_toast.visible = false


func abrir(nome: String, linhas: Array) -> void:
	ativo = true
	_linhas = linhas
	_indice = 0
	_lbl_nome.text = nome
	_lbl_texto.text = _linhas[0]
	_caixa.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if ativo and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_indice += 1
		if _indice >= _linhas.size():
			ativo = false
			_caixa.visible = false
			dialogo_fechado.emit()
		else:
			_lbl_texto.text = _linhas[_indice]


func comemorar_roupas() -> void:
	toast("Todas as roupas coletadas! 5/5", 5.0)
	var selo := Label.new()
	selo.text = "COLEÇÃO DE MODA COMPLETA"
	selo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	selo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	selo.position = Vector2(-300, 95)
	selo.size = Vector2(600, 50)
	selo.add_theme_font_size_override("font_size", 26)
	selo.add_theme_color_override("font_color", Color("#ffda88"))
	selo.add_theme_color_override("font_outline_color", Color("#14213b"))
	selo.add_theme_constant_override("outline_size", 7)
	add_child(selo)
	var tween := create_tween()
	tween.tween_interval(4.0)
	tween.tween_property(selo, "modulate:a", 0.0, 1.0)
	tween.tween_callback(selo.queue_free)
	var brilho := create_tween()
	brilho.tween_property(_icone_contador, "modulate", Color(1.6, 1.3, 0.7), 0.25)
	brilho.tween_property(_icone_contador, "modulate", Color.WHITE, 0.5)


func comemorar_plantas() -> void:
	comemorar_roupas()
	toast("Todas as plantas coletadas! 5/5", 5.0)
	for filho in get_children():
		if filho is Label and filho.text == "COLEÇÃO DE MODA COMPLETA":
			filho.text = "COLEÇÃO DE ARQUITETURA COMPLETA"


var contador_mortes: Label
func _process(_delta: float) -> void:
	if contador_mortes == null:
		contador_mortes = Label.new()
		contador_mortes.position = Vector2(20,100)
		contador_mortes.add_theme_font_size_override("font_size",20)
		contador_mortes.add_theme_constant_override("outline_size",5)
		contador_mortes.add_theme_color_override("font_outline_color",Color(0.03,0.05,0.1))
		add_child(contador_mortes)
	contador_mortes.text = "Mortes na viagem: %d/3" % get_node("/root/Viagem").mortes
