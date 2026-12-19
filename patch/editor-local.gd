extends Node

# Oh My Git! 0.6.5. Keep the original editor UI, shortcuts and save logic.
# Use a private loopback port and never wait for incoming bytes on the UI thread.
var editor
var peer
var expires
var length
var reading_path

# The game's Bash splits "C:/..." at the colon in PATH. Resolve only the
# editor shortcut via the game's own temporary HOME, like Git already does.
class EditorShell:
	var original
	func cd(dir):
		original.cd(dir)
	func run_async(command, crash_on_fail=true):
		if command.begins_with("fake-editor "):
			command = "~/" + command
		return original.run_async(command, crash_on_fail)

func _ready():
	set_process(false)
	get_tree().connect("node_added", self, "_watch")

func _watch(node):
	if node is TextEdit and node.name == "TextEditor" and node.has_method("save") and node.has_method("open"):
		node.connect("ready", self, "_bind_editor", [node], CONNECT_ONESHOT)

func _bind_editor(node):
	if not (node.get("_server") is TCP_Server):
		return
	var helper = File.new()
	if helper.open("res://scripts/fake-editor", File.READ) != OK:
		return
	var original = helper.get_as_text()
	helper.close()
	if original.find("PeerPort => 1234,") < 0:
		return
	editor = node
	editor.set_process(false)
	editor._server.stop()
	_drop()
	for port in range(46274, 46294):
		if editor._server.listen(port, "127.0.0.1") != OK:
			continue
		if helper.open("user://tmp/fake-editor", File.WRITE) != OK:
			editor._server.stop()
			push_error("Oh My Git: could not write the temporary editor helper.")
			return
		helper.store_string(original.replace("PeerPort => 1234,", "PeerPort => %d," % port))
		helper.close()
		var terminal = editor.get_parent()
		if terminal.has_method("send_command") and terminal.get("shell") is Shell:
			var adapter = EditorShell.new()
			adapter.original = terminal.shell
			terminal.shell = adapter
		print("Oh My Git: local editor on 127.0.0.1:", port)
		set_process(true)
		return
	push_error("Oh My Git: no local editor port available.")

func _drop():
	if peer:
		peer.disconnect_from_host()
	peer = null

func _process(_delta):
	if not is_instance_valid(editor) or not editor.is_inside_tree():
		_drop()
		set_process(false)
		return
	if not peer and editor._server.is_connection_available():
		peer = editor._server.take_connection()
		expires = OS.get_ticks_msec() + 5000
		reading_path = true
		length = -1
	if not peer:
		return
	if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED or OS.get_ticks_msec() >= expires:
		_drop()
		return
	# The helper sends a filename followed by the document, both length-prefixed.
	if length < 0:
		if peer.get_available_bytes() < 4:
			return
		length = peer.get_u32()
		if length < 0 or length > (32768 if reading_path else 16777216) or (reading_path and length == 0):
			_drop()
			return
	if peer.get_available_bytes() < length:
		return
	if reading_path:
		peer.get_data(length)
		reading_path = false
		length = -1
		return
	var content = peer.get_utf8_string(length) if length > 0 else ""
	if editor.visible:
		_drop()
		return
	editor._client_connection = peer
	peer = null
	editor.open(content)
