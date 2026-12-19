extends Node

# Preferências de exibição independentes do save e da edição em inglês.
const ARQUIVO = "user://tela-pt-br.cfg"
const GRUPO = "botoes_modo_tela"
var _config = ConfigFile.new()
var _tamanho = Vector2.ZERO
var _posicao = Vector2.ZERO
var _tela = -1
var _maximizada = false
var _alternando = false

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	get_tree().connect("node_added", self, "_nova_cena")
	for item in get_tree().root.get_children():
		_nova_cena(item)
	if File.new().file_exists(ARQUIVO):
		_config.load(ARQUIVO)
	var tamanho = _config.get_value("janela", "tamanho", Vector2.ZERO)
	if typeof(tamanho) == TYPE_VECTOR2:
		_tamanho = tamanho
	_maximizada = _config.get_value("janela", "maximizada", false) == true
	var cheia = _config.get_value("video", "tela_cheia", true) == true
	if cheia:
		OS.window_fullscreen = true
	else:
		_janela(OS.current_screen)

func _nova_cena(cena):
	if cena.get_parent() == get_tree().root and cena is Control:
		if cena.filename in ["res://scenes/title.tscn", "res://scenes/level_select.tscn", "res://scenes/main.tscn"]:
			call_deferred("_inserir_botao", cena)

func _inserir_botao(cena):
	if not is_instance_valid(cena) or not cena.is_inside_tree() or cena.find_node("AlternarTela", true, false):
		return
	var botao = Button.new()
	botao.name = "AlternarTela"
	botao.hint_tooltip = "Alternar entre tela cheia e janela (F11 ou Alt+Enter)"
	botao.connect("pressed", self, "alternar")
	botao.add_to_group(GRUPO)
	_rotulo(botao)
	match cena.filename:
		"res://scenes/title.tscn":
			var coluna = cena.get_node("VBoxContainer")
			coluna.add_child(botao)
			coluna.move_child(botao, coluna.get_node("Button2").get_index())
		"res://scenes/level_select.tscn":
			botao.focus_mode = Control.FOCUS_NONE
			botao.rect_position = Vector2(424, 59)
			botao.rect_size = Vector2(164, 39)
			cena.add_child(botao)
		"res://scenes/main.tscn":
			var barra = cena.get_node("Menu")
			botao.focus_mode = Control.FOCUS_NONE
			botao.rect_min_size.x = 166
			barra.add_child(botao)
			barra.move_child(botao, barra.get_node("Button3").get_index()+1)

func _rotulo(botao):
	botao.text = "Janela (F11)" if OS.window_fullscreen else "Tela cheia (F11)"

func _input(evento):
	if not (evento is InputEventKey):
		return
	var atalho = evento.scancode == KEY_F11 or (evento.alt and evento.scancode in [KEY_ENTER, KEY_KP_ENTER])
	if atalho:
		get_tree().set_input_as_handled()
		if evento.pressed and not evento.echo:
			alternar()

func _lembrar_janela():
	if OS.window_fullscreen or OS.window_minimized:
		return
	_maximizada = OS.window_maximized
	if not _maximizada and OS.window_size.x > 0 and OS.window_size.y > 0:
		_tela = OS.current_screen
		_posicao = OS.window_position
		_tamanho = OS.window_size

func _janela(tela):
	OS.window_fullscreen = false
	OS.window_maximized = false
	OS.window_resizable = true
	var origem = OS.get_screen_position(tela)
	var resolucao = OS.get_screen_size(tela)
	var limite = resolucao - Vector2(40, 100)
	var tamanho = _tamanho
	if tamanho.x < 480 or tamanho.y < 270 or tamanho.x > limite.x or tamanho.y > limite.y:
		var escala = min(100, floor(min(resolucao.x / 16.0, resolucao.y / 9.0) * 0.84))
		tamanho = Vector2(16, 9) * escala
	var posicao = origem + ((resolucao - tamanho) * 0.5).floor()
	var local = _posicao - origem
	if tela == _tela and local.x >= 0 and local.y >= 0 and local.x + tamanho.x <= resolucao.x and local.y + tamanho.y <= resolucao.y:
		posicao = _posicao
	OS.window_size = tamanho
	OS.window_position = posicao
	if _maximizada:
		OS.window_maximized = true

func alternar():
	if _alternando:
		return
	_alternando = true
	if OS.window_fullscreen:
		_janela(OS.current_screen)
	else:
		_lembrar_janela()
		if _maximizada:
			OS.window_maximized = false
		OS.window_fullscreen = true
	for botao in get_tree().get_nodes_in_group(GRUPO):
		_rotulo(botao)
	_salvar()
	call_deferred("_liberar")

func _liberar():
	_alternando = false

func _salvar():
	_config.set_value("video", "tela_cheia", OS.window_fullscreen)
	_config.set_value("janela", "tamanho", _tamanho)
	_config.set_value("janela", "maximizada", _maximizada)
	if _config.save(ARQUIVO) != OK:
		push_warning("Não foi possível salvar a preferência de tela.")

func _exit_tree():
	_lembrar_janela()
	_salvar()
