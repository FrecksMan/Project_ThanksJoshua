extends CanvasLayer

@onready var command_input = $PanelContainer/VBoxContainer/CommandInput
@onready var output_log = $PanelContainer/VBoxContainer/OutputLog

var commands = {}
var is_open := false
var SceneManager = self.get_parent()
var limit_cmd = []

func _ready():
	hide()
	# load command list
	self.create_cmd_register()
	# connect command inputs with function
	command_input.connect("text_submitted", Callable(self, "_on_command_submitted"))

# open the window if F1 is pressed
func _unhandled_input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_F1:
			toggle_console()

# grabs user focus if visible
func toggle_console():
	is_open = !is_open
	visible = is_open
	if is_open:
		get_viewport().set_input_as_handled()
		command_input.grab_focus()

# parses the given command inputs
func _on_command_submitted(command_text: String):
	command_input.clear()
	output_log.text += "> " + command_text + "\n"
	_handle_command(command_text)

# executes commands if they exist in the cmd dict
func _handle_command(cmd: String):
	var args = cmd.strip_edges().split(" ")
	if args.is_empty(): return
	var command = args[0].to_lower()
	if not is_multiplayer_authority() and command in limit_cmd:
		_log("Insufficient authority to execute that command")
		return
	args.remove_at(0)

	if commands.has(command):
		_log("Executing " + command)
		commands[command].call(args)
	else:
		_log("Unknown command: " + command)

# logs commands in the output log
@rpc("any_peer", "reliable")
func _log(text: String):
	output_log.text += text + "\n"
	output_log.scroll_vertical = output_log.get_line_count()  # auto-scroll

# joins every item in an array
func join(args : Array) -> String:
	var string_ver = ""
	for i in args:
		string_ver += i
	return string_ver

func change_color(args : String):
	if args in DiceSet.dice_color_set:
		DiceSet.dice_color = DiceSet.dice_color_set[args]

# creates the list of valid commands
func create_cmd_register() -> void:
	commands = {
	"load": func(args): SceneManager.change_scene("res://scenes/%s.tscn" % args[0]),
	"echo": func(args): _log(join(args)),
	"spawn" : func(args): SceneManager.spawn(join(args)),
	"roll" : func(args): SceneManager.roll(args[0].to_lower().split("d"), false),
	"qroll" : func(args): SceneManager.roll(args[0].to_lower().split("d"), true),
	"setcolor" : func(args) : change_color(args[0].to_lower())
}
	limit_cmd = ["load", "echo"]


func _on_command_input_focus_entered() -> void:
	InputManager.input_locked = true


func _on_command_input_focus_exited() -> void:
	InputManager.input_locked = false
