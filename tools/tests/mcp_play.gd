extends Node
## The real game for the Godot MCP server on a computer without a graphics card (game_run scene=res://tools/tests/mcp_play.tscn).
## Set `start` to true to load the game. It runs at full speed but draws nothing.
## Set `draw` to true before game_screenshot and back to false after it.
@export var start := false:
	set(v):
		if v and not start:
			start = true
			load_game.call_deferred()
@export var draw := false:
	set(v):
		draw = v
		RenderingServer.render_loop_enabled = v
@export var loaded := 0.0 # seconds it took

## Any expression on the game, for example "player.place(Vector3(0, 0, -4), 0.0)" or "[g.cash, g.spins, busy]". The answer is in `got`.
@export var run := "":
	set(v):
		run = v
		var e := Expression.new()
		var bad := e.parse(v, ["Rules", "Goals", "RS"])
		var r = null if bad != OK else e.execute([Rules, Goals, RenderingServer], get_node("Main"))
		got = "ERROR " + e.get_error_text() if bad != OK or e.has_execute_failed() else var_to_str(r) if not r is Object else str(r)
@export var got := ""

func _ready() -> void:
	draw = false

func load_game() -> void:
	RenderingServer.render_loop_enabled = false
	var was := Time.get_ticks_msec()
	add_child(load("res://main.tscn").instantiate())
	loaded = (Time.get_ticks_msec() - was) / 1000.0
	print("loaded in ", loaded)
