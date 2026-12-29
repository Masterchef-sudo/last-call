extends Node3D
## Scene, input and night flow. Numbers live in rules.gd.

const VIEWS := {
	"title": [Vector3(-0.95, 1.70, 4.9), Vector3(0.40, 1.50, 0.0), 58.0],
	"machine": [Vector3(0.0, 1.60, 0.36 + DEEP), Vector3(0.0, 1.425, -0.88 + DEEP), 43.0],
	"roulette": [Vector3(0.0, 1.86, 0.87), Vector3(0.0, 0.84, 0.05), 56.0],
	"wheel": [Vector3(-0.53, 1.52, 0.47), Vector3(-0.54, 0.86, 0.01), 48.0],
	"blackjack": [Vector3(0.0, 1.56, 0.98), Vector3(0.0, 0.88, -0.47), 61.0],
	"payout": [Vector3(0.0, 1.30, 0.34 + DEEP), Vector3(0.0, 0.93, -0.74 + DEEP), 46.0], # the numbers and the tray
	"spin": [Vector3(0.0, 1.46, 0.20 + DEEP), Vector3(0.0, 1.315, -0.88 + DEEP), 38.0],
}
## Where things stand in the pub.
const UP := 0.6
## The machine stands at the end of the hall behind the pub, this much behind the back wall.
const DEEP := -5.0
## Places where you sit or lean over a table. Esc gets you up again.
const SEATS := ["machine", "roulette", "blackjack", "seer"]
## Top of the bar. Everything on it hangs on this one number.
const BAR_Y := 1.80
## The hand on the big lever: it lies on the knob from above and stays on it all the way down.
## All three are seen from the camera. The shoulder moves with the knob and stays under the picture,
## so the arm keeps one shape and the wrist never bends over.
const LEVER_ARM := Vector3(0.22, -0.34, 0.44) # shoulder, counted from the knob
const LEVER_FWD := Vector3(-0.45, 0.18, -0.87) # where the fingers point
const LEVER_PALM := Vector3(-0.45, -0.89, 0.0)
const TRAY_HOLD := Vector3(0.235, 0.185, 0.425) # by the edge of the tray, ready for the money
static var TRAY_HAND := Limb.hand(Vector3(-0.55, -0.42, -0.8), Vector3(-0.35, -0.75, -0.2))
const VINCE_AT := Vector3(5.12, 2.16, 0.03)
const BOARD_AT := Vector3(1.42, 0.0, -2.12)
const VINCE_YAW := -PI / 2
const BAR_SPOT := Vector3(3.62, 0.62, 0.0)
## The front of the bar, seen from the bar itself (bar_base).
## The signs are screwed to its edge, which is 8.5 cm high.
const SIGN_AT := Vector2(-1.560, 1.0175)
const TILL_AT := Vector3(4.64, 1.98, 1.18)
const TILL_SPOT := Vector3(3.60, 0.62, 0.92)
const STILL_AT := Vector3(4.55, 1.5, 5.15)
const FACE := Transform3D(Basis(Vector3.RIGHT, -0.1753), Vector3(0, 0.7235, 0.0243))
const CW := 0.1345
const WINDOW_Y := 0.054
const LINE_COL := [Color("ffd23a"), Color("4fd1ff"), Color("7dff6a"), Color("ff7ad0"), Color("ff8a3a"), Color("b48cff"), Color("ff5a4a"), Color("5affd0"), Color("d8ff4a"), Color("6a9bff"), Color("ffb0b0")]
const GOODS := {
	"beer": ["BEER", "+1 spin.  Glass +1"],
	"vodka": ["VODKA", "Next win +1x.  Glass +2"],
	"smokes": ["SMOKES", "+3 smokes.  1 smoke: 1 reel again, glass +1"],
	"lime": ["LIME", "Glass -4"],
}
const PROP := {
	"wedge": ["lemon", 1.7], "poison": ["drain_cleaner", 0.95], "bull": ["bull_head", 0.42], "nag": ["horse_head", 0.45],
	"goblet": ["brass_goblets:brass_goblet_01", 0.75], "ashtray": ["wooden_bowl_01", 0.6], "duck": ["jug_01", 0.5], "pot": ["brass_pot_01", 0.6],
	"lighter": ["vintage_lighter", 2.6], "bucket": ["wooden_bucket_01", 0.45], "trap": ["mousetrap", 1.9], "watch": ["pocket_watch", 2.4],
	"gnome": ["garden_gnome", 0.42], "alarm": ["alarm_clock_01", 1.3], "lens": ["magnifying_glass_01", 0.75], "bust": ["marble_bust_01", 0.42], "bulb": ["lightbulb_01", 1.8],
	"apple": ["food_apple_01", 1.6], "can": ["metal_jerrycan", 0.42], "boombox": ["boombox", 0.36], "chest": ["treasure_chest", 0.23], "elephant": ["carved_wooden_elephant", 1.7],
	"jug": ["metal_jug", 0.62], "cheese": ["CheeseBox_01", 1.0], "lion": ["lion_head", 0.42], "bread": ["croissant", 1.1], "cake": ["strawberry_chocolate_cake", 0.95], "glasses": ["round_spectacles", 1.3],
	"tape": ["cassette_player", 0.8], "cheat": ["gamepad", 0.5], "medkit": ["medical_box", 0.42], "book": ["book_encyclopedia_set_01", 0.75], "stallion": ["horse_statue_01", 0.9],
}

var g := Rules.new()
var hud := Hud.new()
var cam := Camera3D.new()
var post: ShaderMaterial
var view := "title"
var player := Player.new()
var walk_t := 1.0
var walk_from: Transform3D
var walk_fov := 62.0
var coming_in := false # the camera walks from the door to the bar at the start of a game
var picking := false
var panels := Panels.new()
var suitcase: Node3D
var suit_hot := {}
var vince_hot := {}
var fast := false
var last_told := false
var held := 0.0
var run_cheese := 0
var tv := TvShow.new()
var deed: Array = []
var level_l: Label
var cont_btn: Button
var locked_mat: StandardMaterial3D
var rou := Roulette.new()
var bj := Blackjack.new()
var hall := Casino.new()
var views := VIEWS.duplicate(true)
var me := Me.new()
var people := People.new()
var street := Street.new()
var stains := Dirt.new()
var tray := Tray.new()
var paying := false # the camera looks at the tray
var woke := false # you have already come round from tonight's full glass
var test := TestMode.new()
var last_page := false # the last page of a game is open: Space = play again
var run_over := false # after "you lost" nothing may write the run back
var pay_icons: Array = []
var new_sym := -1
var tv_on := false
var tv_i := 0
var tv_light: OmniLight3D
var tv_label: Label3D
var tv_screen: MeshInstance3D
var clock_node: Node3D
var knocks := 0
var nephew_hot := {}
var nephew_caught := false
var late_told := false
var xmas := false
var gfx_btn: Button
var full_btn: Button
var vince_btn: Button
var calm_btn: Button
var quit_btn: Button
var nod := 0.0
var drawer_z := 0.0
var drawer_tw: Tween
var tarp_moving := false
var still_jug: Node3D
var still_card: Node3D
const ROD := 0.76 # up to the pipe
var bub_t := 5.0
var tarp: Node3D
var tarp_home: Transform3D
var still_fx: Array = []
var till_label: Label3D
var niche_bulbs: Array = []
var juke_hot = null
var doubles_row := 0
var till_sign: Label3D
var till_light: OmniLight3D
var till_rang := false
var gift_root: Node3D
var gift_l: OmniLight3D
var bar_signs: Array = []
var slots_l: Label3D
var env: Environment
var cfg := { "master": 0.8, "sfx": 0.9, "music": 0.7, "mouse": 0.5, "gfx": 2, "full": true, "vince": 1, "calm": false }
var fps_t := 0.0
var fps_n := 0
var fps_f := 0
var fps_wait := 6.0
var said := {}
var chat_wait := 0.0
var win_seq := 0
var offer_hots: Array = []
signal picked(id: String)
var sit := {}
var mask_vp := SubViewport.new()
var mask_cam := Camera3D.new()
var rail_mask := MeshInstance3D.new()
var ghosts: Array = []
var ghost_of = null
var ghost_fade := 0.0
var cells: Array = []
var pops: Array = []
var pop_tw := {}
var line_lamps: Array = []
var deck := {}
var base := Transform3D.IDENTITY
var bar_base := Transform3D(Basis(Vector3.UP, PI), Vector3(2.68, BAR_Y - 1.06, 0.15))
var still_base := Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(4.6, UP, 3.0))
var tv_base := Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0.42, 0.74, 1.13))
var dart_base := Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0.02, 0.22, 0.30))
var face_n: Node3D
var top_n: Node3D
var top_mat: StandardMaterial3D
var candle: StandardMaterial3D
var candle_l: OmniLight3D
var lines_l: Label3D
var jack_l: Label3D
var skel: Skeleton3D
var head_i := -1
var head_rest: Basis
var juke_l: OmniLight3D
var head_yaw := 0.0
var head_pitch := 0.0
var fans: Array = []
var led_t := ""
var idle_t := 0.0
var carry: Node3D
var till_hot := {}
var board_l: Array[Label3D] = [] # both sides: you pass it on the way in and see it from the tables
var stock_nodes: Array = []
var stock_key := []
var own_key := []
var own_hots: Array = []
var stock_hots: Array = []
var radio_list: Array = []
var radio_now := ""
static var heard := false
var radio_gap := 0.6
var win_run := 0
var stuck_t := 0.0
var nephew: Node3D
var nephew_t := 6.0
var drawer: Node3D
var pot: Node3D
var machine_root: Node3D
var vince_yaw := 0.0
var busy := true
var in_run := false
var hots: Array = []
var hovered = null
var hover_reel := -1
var reels: Array[Reel] = []
var symmat: Array = []
var fast_mat: Array = [] # the same pictures smeared, for a drum that turns fast
var lever: Node3D
var led: Label3D
var pay_labels: Array = []
var panes: Array = [] # one for each reel, only for the orange frame
var bulb_mode := 0
var rat: Node3D
var rat_home: Transform3D
const CIGAR := [Vector3(0.022, 1.452, 0.205), Vector3(1.42, 0.50, 0)]
var cig_tip: Node3D
var cig_smoke: Node3D
var rat_talk := 0.0
var goods := {}
var goods_hots := {}
var price_tags := {}
var offer_nodes: Array = []
var trinket_nodes: Array = []
var bottle_nodes: Array = []
var bottle_key := []
var line_marks: Array = []
var fire_light: OmniLight3D
var neon_light: OmniLight3D
var neon: ShaderMaterial
var neon_glow: Array = []
var green_m: StandardMaterial3D
var coins: CPUParticles3D
var drops: CPUParticles3D
var sfx := {}
var players: Array[AudioStreamPlayer] = []
var pi := 0
var music := AudioStreamPlayer.new()
var crowd := AudioStreamPlayer.new()
var rain := AudioStreamPlayer.new()
var hall_bed := AudioStreamPlayer.new()
var spin_snd := AudioStreamPlayer.new()
var bub := AudioStreamPlayer3D.new()
var heart := AudioStreamPlayer.new()
var t := 0.0
var drunk_vis := 0.0
var shake := 0.0
var cam_tw: Tween
var title_ui := Control.new()
var pause_ui := Control.new()
var mouse_again := true
var title_keys: Array = []
var menu_col := VBoxContainer.new()
var best_l: Label
var new_plate: Button
var new_word: Button
var menu_btn: Button
var save := { "best": 0, "keep": "", "asc": 0, "cheese": 0, "perks": {}, "owner": false, "kit": "regular", "kits": ["regular"], "seen": [], "wins": 0, "goals": [] }
var tried_smoke_hint := false
var auto := false
var guard_until := 0.0
## How bad it looks for you, 0 to 1. Dims the lamps and closes in on the picture.
var gloom := 0.0
var doom := false
var lamps: Array = []
var lamp_dip := 1.0
var bell_rang := false
## The whole bar celebrates for this many seconds.
var party_t := 0.0
var counting := false
var count_skip := false
var shades: Array = []
var lean := 0.0

# ---------------------------------------------------------------- setup

func _ready() -> void:
	auto = OS.get_cmdline_user_args().size() > 0
	g.rng.randomize()
	load_save()
	setup_audio()
	build_room()
	build_machine()
	build_bar()
	build_still()
	build_extras()
	add_child(hall)
	hall.setup(self)
	build_outline()
	add_child(cam)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.near = 0.03
	add_child(player)
	player.place(BAR_SPOT, -PI / 2)
	player.stepped.connect(func(): play(("stepc%d" if hall_k() > 0.5 else "step%d") % randi_range(1, 5), -17, randf_range(0.9, 1.05)))
	add_child(me)
	me.setup(self)
	add_child(people)
	people.setup(self)
	set_view("title", 0.0)
	var pl := CanvasLayer.new()
	pl.layer = 5
	add_child(pl)
	var cr := ColorRect.new()
	cr.size = Vector2(3000, 2000)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post = ShaderMaterial.new()
	post.shader = load("res://scripts/post.gdshader")
	post.set_shader_parameter("mask", mask_vp.get_texture())
	cr.material = post
	pl.add_child(cr)
	add_child(hud)
	hud.g = g
	hud.blip = func(who): squeak() if who.begins_with("VINCE") else null
	hud.sfx = func(n: String, db: float, pitch: float): play(n, db, pitch, "Sfx")
	hud.stats.hide()
	build_title()
	hud.root.add_child(panels)
	panels.setup(self)
	build_pause()
	hud.root.add_child(test)
	test.setup(self)
	refresh()

func _notification(what: int) -> void:
	# after Alt+Tab or a new window size Windows sometimes keeps the mouse locked, so set it again
	if what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN, NOTIFICATION_WM_SIZE_CHANGED]:
		mouse_again = true
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		keep_run()

const SAVE_FILE := "user://save.json"

## A file is written next to the old one and then takes its place, so a crash or a full disk never eats it.
## The one before stays as .old.
func put_file(path: String, fill: Callable) -> bool:
	var f := FileAccess.open(path + ".new", FileAccess.WRITE)
	if f == null:
		return false
	fill.call(f)
	var bad := f.get_error() != OK
	f.close()
	if bad:
		return false
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".old"):
			DirAccess.remove_absolute(path + ".old")
		DirAccess.rename_absolute(path, path + ".old")
	return DirAccess.rename_absolute(path + ".new", path) == OK

func read_save():
	for p in [SAVE_FILE, SAVE_FILE + ".old"]:
		if FileAccess.file_exists(p):
			var d = JSON.parse_string(FileAccess.get_file_as_string(p))
			if d is Dictionary:
				return d
	return null

func load_save() -> void:
	var d = read_save()
	if d is Dictionary:
		for k in d: # a field of the wrong kind stays as it is in a new game
			if not save.has(k) or typeof(save[k]) == typeof(d[k]) or typeof(save[k]) == TYPE_INT and d[k] is float:
				save[k] = d[k]
		save.goals = save.goals.filter(func(x): return Goals.LIST.has(x)) # an old save may hold goals that are gone
		save.seen = save.seen.filter(func(x): return Rules.TRINKETS.has(x))
		if not Rules.TRINKETS.has(save.keep): save.keep = ""
		if not Rules.KITS.has(save.kit): save.kit = "regular"
		if save.get("cfg") is Dictionary:
			cfg.merge(save.cfg, true)
	for k in ["gfx", "vince"]:
		cfg[k] = clampi(int(cfg[k]), 0, 2)

func store_save() -> void:
	if auto:
		return
	if test.on: # only the settings go to the disk, nothing that you did in the test
		var real = read_save()
		if real is Dictionary:
			real["cfg"] = cfg
			put_file(SAVE_FILE, func(f): f.store_string(JSON.stringify(real)))
		return
	save["cfg"] = cfg
	put_file(SAVE_FILE, func(f): f.store_string(JSON.stringify(save)))

func setup_audio() -> void:
	for n in ["spin", "piano", "stop", "payout", "coins", "squeak1", "squeak2", "inhale", "sizzle", "register", "fall", "heart", "cough", "drop", "glass", "lighter", "swallow1", "swallow2", "swallow3", "pop", "slosh", "lever", "click", "coin1", "coin4", "coin9", "step1", "step2", "step3", "step4", "step5", "whoosh", "creak", "cards", "chips", "knock", "dart", "bell", "clap", "cheer", "stamp",
			"stop_last", "win_low", "stepc1", "stepc2", "stepc3", "stepc4", "stepc5"]:
		sfx[n] = load("res://assets/sfx/%s.ogg" % n)
		for i in range(2, int(TAKES.get(n, 1)) + 1):
			sfx["%s_%d" % [n, i]] = load("res://assets/sfx/%s_%d.ogg" % [n, i])
	while AudioServer.bus_count > 1:
		AudioServer.remove_bus(1)
	AudioServer.add_bus(1)
	AudioServer.set_bus_name(1, "Sfx")
	for i in 20:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	AudioServer.add_bus(2)
	AudioServer.set_bus_name(2, "Music")
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 9000
	AudioServer.add_bus_effect(2, lp)
	# the radio: old records, far away, with quiet between them
	AudioServer.add_bus(3)
	AudioServer.set_bus_name(3, "Radio")
	AudioServer.set_bus_send(3, "Music")
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.35
	rv.wet = 0.12
	rv.dry = 0.95
	AudioServer.add_bus_effect(3, rv)
	# what happens in the room sounds like the room you stand in, the quiet bed under it too (both hang on "Effects")
	AudioServer.add_bus(4)
	AudioServer.set_bus_name(4, "Room")
	AudioServer.set_bus_send(4, "Sfx")
	var rr := AudioEffectReverb.new()
	rr.dry = 1.0
	rr.hipass = 0.15
	rr.spread = 0.8
	AudioServer.add_bus_effect(4, rr)
	AudioServer.add_bus(5)
	AudioServer.set_bus_name(5, "Bed")
	AudioServer.set_bus_send(5, "Sfx")
	var bl := AudioEffectLowPassFilter.new()
	bl.cutoff_hz = 9000
	AudioServer.add_bus_effect(5, bl)
	while AudioServer.get_bus_effect_count(0) > 0: # the scene may start again, the master bus stays
		AudioServer.remove_bus_effect(0, 0)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	lim.release = 0.12
	AudioServer.add_bus_effect(0, lim)
	for a in [[crowd, "crowd"], [hall_bed, "bed_hall"], [rain, "rain"]]:
		var s: AudioStreamOggVorbis = load("res://assets/sfx/%s.ogg" % a[1])
		s.loop = true
		a[0].stream = s
		a[0].volume_db = -60.0
		a[0].bus = "Bed"
		add_child(a[0])
		a[0].play(randf() * 20.0)
	music.bus = "Radio"
	music.volume_db = MUSIC_DB
	add_child(music)
	music.finished.connect(func(): radio_gap = randf_range(GAP.x, GAP.y))
	sfx["spin"].loop = true
	spin_snd.stream = sfx["spin"]
	spin_snd.volume_db = -15
	spin_snd.bus = "Room"
	add_child(spin_snd)
	sfx["heart"].loop = true
	heart.stream = sfx["heart"]
	heart.volume_db = -5
	heart.bus = "Room"
	add_child(heart)
	bub.stream = sfx["drop"]
	bub.bus = "Sfx"
	bub.volume_db = -14
	bub.max_distance = 3.5
	bub.unit_size = 1.0
	bub.position = STILL_AT
	add_child(bub)

## How many recordings there are of the sounds you hear most: coin1, coin1_2, coin1_3...
const TAKES := { "dart": 3, "stop": 6, "payout": 3, "click": 4, "lever": 4, "cards": 4, "chips": 4, "coin1": 3, "coin4": 4, "coin9": 3, "squeak2": 4 }
var last_take := {}

## A different recording than the last time.
func take(n: String) -> String:
	if n.begins_with("step") or n.begins_with("swallow"): # five steps, three gulps: only never the same one twice
		var fam := n.left(-1)
		if n == last_take.get(fam, ""):
			n = fam + str(int(n.right(1)) % (3 if fam == "swallow" else 5) + 1)
		last_take[fam] = n
		return n
	var k: int = TAKES.get(n, 1)
	if k < 2:
		return n
	var i: int = (int(last_take.get(n, randi() % k)) + randi_range(1, k - 1)) % k
	last_take[n] = i
	return n if i == 0 else "%s_%d" % [n, i + 1]

## The recordings of one sound are not equally loud. This makes them so (measured, dB).
const TRIM := { "lever": 1.6, "lever_2": -1.6, "lever_3": 2.0, "lever_4": -1.9, "cards": 0.5, "cards_2": -0.8, "cards_3": 1.5, "cards_4": -1.2,
	"coin4": -0.7, "coin4_2": 1.0, "coin4_3": 1.3, "coin4_4": -1.6, "coin9": 2.9, "coin9_2": -0.8, "coin9_3": -2.1,
	"step1": 1.3, "step2": 1.7, "step3": 0.4, "step4": -2.5, "step5": -0.9 }

## `bus`: "Room" for everything that happens in the bar, "Sfx" (dry) for the menus.
func play(n: String, db := -6.0, pitch := 1.0, bus := "Room") -> void:
	# a free player first, so that a long sound is not cut
	for i in players.size():
		if not players[pi].playing:
			break
		pi = (pi + 1) % players.size()
	var p := players[pi]
	pi = (pi + 1) % players.size()
	var f := take(n)
	p.stream = sfx[f]
	p.bus = bus
	p.volume_db = db + TRIM.get(f, 0.0) + randf_range(-1.0, 0.5)
	p.pitch_scale = pitch * randf_range(0.97, 1.03)
	p.play()

func squeak() -> void:
	rat_talk = 0.25

# ---------------------------------------------------------------- building helpers

func mat(col: Color, rough := 0.8, metal := 0.0, tex := "", scale3 := 1.0, normal := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if tex != "":
		m.albedo_texture = load("res://assets/tex/%s_Diffuse.jpg" % tex)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * scale3
		if normal:
			m.normal_enabled = true
			m.normal_texture = load("res://assets/tex/%s_nor_gl.jpg" % tex)
			m.roughness_texture = load("res://assets/tex/%s_Rough.jpg" % tex)
	return m

func glow(col: Color, e := 2.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = e
	return m

func glass(col: Color, a := 0.45) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col, a)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08
	m.metallic = 0.3
	m.metallic_specular = 0.9
	m.rim_enabled = true
	m.rim = 0.7
	return m

const Signs := preload("res://scripts/signs.gd")

func box(pos: Vector3, size: Vector3, m: Material, parent: Node3D = self) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	n.mesh = b
	n.material_override = m
	n.transform = local(pos, parent)
	parent.add_child(n)
	return n

func local(pos: Vector3, parent: Node3D, yaw := 0.0) -> Transform3D:
	var tr := Transform3D(Basis(Vector3.UP, yaw), pos)
	return base * tr if parent == self else tr

func cyl(pos: Vector3, r: float, h: float, m: Material, parent: Node3D = self, r2 := -1.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if r2 < 0 else r2
	c.height = h
	c.radial_segments = 20
	n.mesh = c
	n.material_override = m
	n.transform = local(pos, parent)
	parent.add_child(n)
	return n

## "file" or "file:node" for packs with more than one object inside.
func prop(id: String, pos: Vector3, s := 1.0, yaw := 0.0, parent: Node3D = self) -> Node3D:
	var parts := id.split(":")
	var sc: Node3D = load("res://assets/models/%s.glb" % parts[0]).instantiate()
	var holder := Node3D.new()
	if parts.size() > 1:
		var n: Node3D = sc.find_child(parts[1], true, false)
		n.owner = null
		n.get_parent().remove_child(n)
		n.position = Vector3.ZERO
		holder.add_child(n)
		sc.free()
	else:
		holder.add_child(sc)
	if parts[0] == "horse_statue_01": # snow white burns out under the bar lamp
		for q in holder.find_children("*", "MeshInstance3D", true, false):
			for k in q.mesh.get_surface_count():
				var mt: BaseMaterial3D = q.mesh.surface_get_material(k).duplicate()
				mt.albedo_color = Color(0.72, 0.70, 0.66)
				q.set_surface_override_material(k, mt)
	holder.transform = local(pos, parent, deg_to_rad(yaw))
	holder.scale = Vector3.ONE * s
	parent.add_child(holder)
	return holder

## Puts a thing on a shelf or the bar: its lowest point touches the wood and its middle is on the spot.
## Many models have their zero point in the middle, so they sank in. Works for any size.
func stand(n: Node3D, wide := 9.0) -> Node3D:
	var box := AABB()
	var first := true
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var t: Transform3D = m.transform
		var p: Node = m.get_parent()
		while p != n:
			t = p.transform * t
			p = p.get_parent()
		box = t * m.get_aabb() if first else box.merge(t * m.get_aabb())
		first = false
	var c := box.get_center()
	for k in n.get_children():
		k.position -= Vector3(c.x, box.position.y, c.z)
	n.scale *= minf(1.0, wide / maxf(0.001, maxf(box.size.x, box.size.z) * n.scale.x))
	return n

func paint(n: Node, m: Material) -> void:
	for c in n.find_children("*", "MeshInstance3D", true, false):
		c.material_override = m

func text3(txt: String, pos: Vector3, yaw: float, size: int, col: Color, px := 0.001, font: Font = null, parent: Node3D = self) -> Label3D:
	var l := Label3D.new()
	l.text = txt
	l.font = font if font else hud.f20
	l.font_size = size
	l.pixel_size = px
	l.outline_size = 0
	l.modulate = col
	l.transform = local(pos, parent, deg_to_rad(yaw))
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(l)
	return l

## A dark worn card with light words on it, set into a wooden board. The board has an edge and a back: a bare
## sheet looked like paper hanging in the air. Children: 0 the board, 1 the words.
func note3(txt: String, pos: Vector3, yaw: float, w: float, h: float, size: int, font: Font = null, col := Hud.INK, parent: Node3D = self, deep := 0.009) -> Label3D:
	var b := Node3D.new()
	b.transform = local(pos, parent, deg_to_rad(yaw))
	parent.add_child(b)
	var rim := 0.004 if h < 0.5 else 0.022
	var s := MeshInstance3D.new()
	s.mesh = Signs.slab(w + rim * 2.0, h + rim * 2.0, deep, rim * 0.6)
	s.material_override = Signs.wood(Color(0.62, 0.45, 0.32))
	b.add_child(s)
	# only the outline camera sees this copy: no orange line through a card
	var hide := MeshInstance3D.new()
	hide.mesh = s.mesh
	hide.material_override = green()
	hide.layers = GHOST_LAYER
	hide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.add_child(hide)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	q.mesh = qm
	var pm := StandardMaterial3D.new()
	pm.albedo_texture = Hud.CARD
	pm.uv1_scale = Vector3(minf(1.0, w * 1.2), minf(1.0, h * 2.0), 1)
	pm.uv1_offset = Vector3(randf() * 0.4, randf() * 0.4, 0)
	pm.roughness = 1.0
	q.material_override = pm
	q.position.z = 0.0008
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.add_child(q)
	var l := Label3D.new()
	l.text = txt
	l.font = font if font else hud.f20
	l.font_size = size
	l.pixel_size = 0.0005
	l.outline_size = 0
	l.modulate = col
	l.position.z = 0.002
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.add_child(l)
	return l

func green() -> StandardMaterial3D:
	if green_m == null:
		green_m = StandardMaterial3D.new()
		green_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		green_m.albedo_color = Color(0, 1, 0)
		green_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return green_m

## Leans a card back and gives it a wooden foot, so it stands on the bar. The middle of the card is at the right height for that.
func on_foot(c: Node3D, h: float, lean: float) -> void:
	var half := h / 2.0 + 0.004
	c.position.y = BAR_Y + half * cos(lean) + 0.003
	c.rotate_object_local(Vector3.RIGHT, -lean)
	var s: MeshInstance3D = c.get_child(0)
	var w: float = s.mesh.get_aabb().size.x
	var f := MeshInstance3D.new()
	f.mesh = Signs.slab(w * 0.94, 0.030, 0.009, 0.002)
	f.material_override = Signs.wood(Color(0.42, 0.29, 0.20))
	# lies flat under the lower edge
	var up := Basis(Vector3.RIGHT, lean)
	f.transform = Transform3D(up * Basis(Vector3.RIGHT, -PI / 2), up * Vector3(0, -half * cos(lean) + 0.006, half * sin(lean) - 0.004))
	s.add_child(f)

func omni(pos: Vector3, col: Color, e: float, r: float, shadow := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = base * pos
	l.light_color = col
	l.light_energy = e
	l.omni_range = r
	l.shadow_enabled = shadow
	l.shadow_bias = 0.04
	add_child(l)
	return l

func hot(node: Node3D, center: Vector3, size: Vector3, v: String, title: Callable, desc: Callable, act: Callable) -> Dictionary:
	var a := Area3D.new()
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	a.add_child(c)
	a.transform = base * Transform3D(Basis.IDENTITY, center)
	add_child(a)
	var h := { "node": node, "area": a, "view": v, "title": title, "desc": desc, "act": act, "scale": node.scale if node else Vector3.ONE }
	a.set_meta("h", h)
	hots.append(h)
	return h

# ---------------------------------------------------------------- the orange line around things you can use

const GHOST_LAYER := 1 << 19

## A second small camera sees only flat white copies of the thing under the mouse. The screen shader draws a line around them.
func build_outline() -> void:
	mask_vp.own_world_3d = false
	mask_vp.msaa_3d = Viewport.MSAA_4X
	mask_vp.positional_shadow_atlas_size = 0
	mask_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	mask_vp.size = Vector2i(1280, 720)
	mask_vp.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mask_vp)
	mask_vp.add_child(mask_cam)
	mask_cam.cull_mask = GHOST_LAYER
	mask_cam.near = 0.03
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	mask_cam.environment = e
	cam.cull_mask = 0xFFFFF & ~GHOST_LAYER
	# the rail along the booths and the bar, black and only in the mask: they hide the line of whoever sits behind them
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	mask_wall(st, [Vector2(2.58, 0.0), Vector2(2.58, 5.55)], Vector2(0.16, 0.0), 1.745)
	mask_wall(st, [Vector2(2.74, 0.0), Vector2(2.74, 5.55)], Vector2.ZERO, 1.745)
	mask_wall(st, [Vector2(4.22, 0.6), Vector2(4.24, 1.03), Vector2(4.39, 1.44), Vector2(4.59, 1.85), Vector2(4.90, 2.25), Vector2(5.12, 2.45), Vector2(5.41, 2.66), Vector2(5.87, 2.87)], Vector2(0.42, -0.35), 1.795, 0.16)
	var black := StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color.BLACK
	black.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(black)
	rail_mask.mesh = st.commit()
	rail_mask.layers = GHOST_LAYER
	rail_mask.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rail_mask.visible = false
	add_child(rail_mask)

## A wall along `line` (x, z) from the floor to `top`, with a flat top that goes `deep` to the back. `under` = the top sticks out.
func mask_wall(st: SurfaceTool, line: Array, deep: Vector2, top: float, under := 0.0) -> void:
	var back := deep.normalized() * under
	for i in line.size() - 1:
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		for q in [[a + back, 0.6, b + back, 0.6, b + back, top, a + back, top], [a, top, b, top, b + deep, top, a + deep, top]]:
			var v := []
			for k in 4:
				v.append(Vector3(q[k * 2].x, q[k * 2 + 1], q[k * 2].y))
			for k in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(v[k])

## What gets the line: the thing itself, or a whole person in the booth.
func outline(n) -> void:
	if n == ghost_of and (n == null or is_instance_valid(n)):
		return
	ghost_of = n
	for q in ghosts:
		if is_instance_valid(q):
			q.queue_free()
	ghosts.clear()
	if n == null or not is_instance_valid(n):
		return
	rail_mask.visible = n is Patron
	var list: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		list.append(n)
	if n is Patron and n.bottle: # his bottle belongs to him
		list.append_array(n.bottle.find_children("*", "MeshInstance3D", true, false))
	for s in list:
		if s.mesh == null or not s.is_visible_in_tree() or s.has_meta("no_line"):
			continue
		var q := MeshInstance3D.new()
		q.mesh = s.mesh
		var gm: Material
		if n is Patron or n == vince_hot.node:
			gm = ShaderMaterial.new() # no line through the table
			gm.shader = load("res://scripts/ghost.gdshader")
			if n is Patron:
				gm.set_shader_parameter("area", n.spot.get("hide", Vector4.ONE))
				gm.set_shader_parameter("top", n.spot.get("hide_y", -100.0))
				gm.set_shader_parameter("disc", n.spot.has("disc"))
			else: # the whole bar is in front of Vince
				gm.set_shader_parameter("area", Vector4(-20.0, -4.0, 4.87, 1.45))
				gm.set_shader_parameter("top", BAR_Y)
		else:
			gm = StandardMaterial3D.new()
			gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			gm.cull_mode = BaseMaterial3D.CULL_DISABLED
		if s.has_meta("cut") and gm is StandardMaterial3D:
			gm.albedo_texture = s.get_meta("cut")
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			gm.alpha_scissor_threshold = 0.4
		if n is Patron:
			for k in s.mesh.get_surface_count():
				var own = s.get_active_material(k)
				var one: ShaderMaterial = gm.duplicate()
				if own is BaseMaterial3D and own.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					one.set_shader_parameter("cut", true)
					one.set_shader_parameter("tex", own.albedo_texture)
				q.set_surface_override_material(k, one)
		else:
			q.material_override = gm
		q.layers = GHOST_LAYER
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.add_child(q)
		if s.skin:
			q.skin = s.skin
			q.skeleton = q.get_path_to(s.get_node(s.skeleton))
		ghosts.append(q)

func outline_live(dt: float) -> void:
	var n = null
	if hovered != null and hovered.has("node"):
		n = hovered.node
	elif hover_reel >= 0:
		n = panes[hover_reel]
	if n == null and picking and gift_root:
		n = gift_root
	if n != null and not is_instance_valid(n):
		n = null
	if n != null:
		outline(n)
		ghost_fade = minf(1.0, ghost_fade + dt * 14.0)
	else:
		ghost_fade = maxf(0.0, ghost_fade - dt * 10.0)
		if ghost_fade <= 0.0:
			outline(null)
	var on := ghosts.size() > 0
	mask_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	post.set_shader_parameter("line", ghost_fade if on else 0.0)
	if on:
		var ws := get_window().size
		if mask_vp.size != ws and ws.x > 0:
			mask_vp.size = ws
		mask_cam.global_transform = cam.global_transform
		mask_cam.fov = cam.fov
		mask_cam.h_offset = cam.h_offset
		mask_cam.v_offset = cam.v_offset

func solid(pos: Vector3, size: Vector3, roll := 0.0) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	c.shape = sh
	b.add_child(c)
	b.transform = base * Transform3D(Basis(Vector3.BACK, roll), pos)
	add_child(b)

func smoke_fx(pos: Vector3, amount: int, size: float, alpha: float, rise := 0.18) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = 4.0
	p.preprocess = 4.0
	p.direction = Vector3.UP
	p.spread = 12
	p.gravity = Vector3(0.02, 0.02, 0)
	p.initial_velocity_min = rise * 0.7
	p.initial_velocity_max = rise
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size
	var cu := Curve.new()
	cu.add_point(Vector2(0, 0.15))
	cu.add_point(Vector2(1, 1))
	p.scale_amount_curve = cu
	var gr := Gradient.new()
	gr.set_color(0, Color(0.8, 0.75, 0.7, alpha))
	gr.set_color(1, Color(0.8, 0.75, 0.7, 0))
	p.color_ramp = gr
	var q := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	var g2 := Gradient.new()
	g2.set_color(0, Color.WHITE)
	g2.set_color(1, Color(1, 1, 1, 0))
	gt.gradient = g2
	m.albedo_texture = gt
	q.material = m
	p.mesh = q
	p.position = base * pos
	add_child(p)
	return p

# ---------------------------------------------------------------- the bar

## x0 to x1, z0 to z1 on the floor, from y0 to y1.
func wall_box(x0: float, x1: float, z0: float, z1: float, y0 := 0.0, y1 := 3.0) -> void:
	solid(Vector3((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3(x1 - x0, y1 - y0, z1 - z0))

## A lamp on a cable with a real cone of light under it.
func pendant(at: Vector3, e: float, r := 3.2, angle := 58.0, shadow := true) -> void:
	prop("pendant", at, 1.0, randf() * 90)
	var s := SpotLight3D.new()
	s.position = at - Vector3(0, 1.16, 0)
	s.rotation.x = -PI / 2
	s.light_color = Color(1.0, 0.72, 0.42)
	s.light_energy = e
	s.spot_range = r
	s.spot_angle = angle
	s.spot_angle_attenuation = 0.7
	s.shadow_enabled = shadow
	s.shadow_bias = 0.03
	add_child(s)
	lamps.append([s, e])
	var b := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.032
	sm.height = 0.064
	b.mesh = sm
	b.material_override = glow(Color(1.0, 0.75, 0.42), 3.0)
	b.position = at - Vector3(0, 1.15, 0)
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(b)
	omni(at - Vector3(0, 1.45, 0), Color(1.0, 0.7, 0.42), e * 0.10, 1.9)

func build_room() -> void:
	env = Environment.new()
	var pano := PanoramaSkyMaterial.new()
	pano.panorama = load("res://assets/tex/night.hdr")
	pano.energy_multiplier = 0.35
	var sky := Sky.new()
	sky.sky_material = pano
	env.sky = sky
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.006, 0.010)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.46, 0.50, 0.62)
	env.ambient_light_energy = 0.16
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.7 # was 1.3: lamps and the bar top burnt out on 0.33% of the picture, now 0.19%; the room gets only 6% darker
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 0.95
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	env.ssao_enabled = true
	env.ssao_radius = 0.7
	env.ssao_intensity = 2.6
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.030
	env.volumetric_fog_albedo = Color(0.85, 0.8, 0.75)
	env.volumetric_fog_length = 11.0
	env.volumetric_fog_ambient_inject = 0.0
	env.volumetric_fog_sky_affect = 0.0
	# the pub itself
	var pub: Node3D = load("res://assets/models/pub.glb").instantiate()
	add_child(pub)
	pub.find_child("P_Bottles", true, false).visible = false
	fans = [pub.find_child("Fan0", true, false), pub.find_child("Fan1", true, false)]
	# old grime in big soft patches, so that the same boards and stones do not repeat over the whole room
	var dirt := NoiseTexture2D.new()
	dirt.width = 256
	dirt.height = 256
	dirt.seamless = true
	dirt.generate_mipmaps = true
	dirt.noise = FastNoiseLite.new()
	dirt.noise.frequency = 0.012
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.02, 0.012, 0.005, 0.0))
	ramp.set_color(1, Color(0.02, 0.012, 0.005, 0.32))
	dirt.color_ramp = ramp
	for n in pub.find_children("*", "MeshInstance3D", true, false):
		for i in n.mesh.get_surface_count():
			var m: BaseMaterial3D = n.mesh.surface_get_material(i).duplicate()
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			match String(n.name):
				"P_Walls":
					# old green paint that comes off: the one cold colour in a room full of red wood
					m.albedo_texture = load("res://assets/tex/painted_wall_Diffuse.jpg")
					m.roughness_texture = load("res://assets/tex/painted_wall_Rough.jpg")
					m.albedo_color = Color(0.40, 0.44, 0.42)
					m.uv1_triplanar = true
					m.uv1_world_triplanar = true
					m.uv1_scale = Vector3.ONE * 0.42
				"P_Wood_tile": m.albedo_color = Color(0.80, 0.70, 0.62)
				"P_Floor": m.albedo_color = Color(0.66, 0.60, 0.56)
				"P_Sofas": m.albedo_color = Color(0.72, 0.60, 0.58)
				"Fan0", "Fan1":
					m.albedo_color = Color(0.45, 0.36, 0.30)
					m.metallic = 0.0
					m.metallic_specular = 0.1
				"P_DoorGlass":
					m = glass(Color(0.35, 0.4, 0.45), 0.35)
			var relief: Array = {"P_Walls": ["painted_wall_nor_gl.jpg", 1.0], "P_Wood_tile": ["pub_wood_nor.png", 0.5], "P_Floor": ["pub_floor_nor.png", 0.9]}.get(String(n.name), [])
			if relief:
				m.normal_enabled = true
				m.normal_texture = load("res://assets/tex/" + relief[0])
				m.normal_scale = relief[1]
				m.detail_enabled = true
				m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MIX
				m.detail_albedo = dirt
				m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
				m.uv2_triplanar = true
				m.uv2_world_triplanar = true
				m.uv2_scale = Vector3.ONE * 0.23
			m.emission_energy_multiplier = 0.06 if n.name == "P_Lamps" else 0.0
			n.set_surface_override_material(i, m)
	# wet dark glass in the windows
	for w in [[Vector3(-1.96, 2.0, 2.2), Vector2(8.6, 4.6), PI / 2, 0.0], [Vector3(2.4, 2.4, 6.12), Vector2(9.6, 4.8), PI, 7.0]]:
		var q := QuadMesh.new()
		q.size = w[1]
		var gl := MeshInstance3D.new()
		gl.mesh = q
		var gm := ShaderMaterial.new()
		gm.shader = load("res://scripts/rain.gdshader")
		gm.set_shader_parameter("size", w[1])
		gm.set_shader_parameter("seed", w[3])
		gl.material_override = gm
		gl.position = w[0]
		gl.rotation.y = w[2]
		gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(gl)
	# the night outside: a street lamp through the blinds
	for w in [[Vector3(-5.2, 3.7, 1.2), Vector3(0.3, 0.2, 1.7), Color(1.0, 0.62, 0.32), 26.0], [Vector3(2.2, 3.6, 9.6), Vector3(1.6, 0.3, 3.4), Color(0.45, 0.6, 1.0), 8.5]]:
		var s := SpotLight3D.new()
		add_child(s)
		s.look_at_from_position(w[0], w[1])
		s.light_color = w[2]
		s.light_energy = w[3]
		s.light_volumetric_fog_energy = 0.55
		s.spot_range = 11.0
		s.spot_angle = 34.0
		s.spot_attenuation = 0.6
		s.shadow_enabled = true
		s.shadow_bias = 0.02
	# lamps
	pendant(Vector3(0.0, 3.74, 0.05), 5.0, 3.4)
	pendant(Vector3(-0.86, 3.40, 2.3), 5.5, 3.0, 60.0)
	pendant(Vector3(0.96, 3.40, 1.54), 2.6, 2.8, 56.0, false)
	pendant(Vector3(1.05, 3.40, 4.45), 3.4, 2.8, 60.0)
	pendant(Vector3(3.25, 3.86, 3.35), 2.8, 3.0, 56.0, false)
	omni(Vector3(-1.45, 1.9, 4.5), Color(0.45, 0.9, 0.5), 0.2, 1.2)
	# floors, steps and walls you can bump into
	solid(Vector3(3, -0.1, 2), Vector3(12, 0.2, 9))
	wall_box(2.6, 7.2, -1.6, 5.9, 0.2, UP)
	solid(Vector3(1.80, 0.20, -0.75), Vector3(1.75, 0.2, 1.45), 0.375)
	wall_box(-2.2, -1.20, -1.62, -1.40, 0, 4)
	wall_box(0.98, 7.2, -1.62, -1.40, 0, 4)
	build_niche()
	add_child(stains)
	stains.setup(BAR_Y, UP)
	build_back_room()
	add_child(street)
	street.setup(self)
	wall_box(-2.2, -1.45, -2.0, 6.2, 0, 4)
	wall_box(-2.2, 7.2, 5.52, 6.4, 0, 4)
	wall_box(6.55, 7.2, -2.0, 6.2, 0, 4)
	wall_box(2.55, 2.80, 0.0, 5.7)
	wall_box(0.88, 2.6, -0.05, 0.12)
	wall_box(0.36, 2.6, 0.12, 3.08)
	wall_box(0.68, 2.6, 3.0, 3.88)
	wall_box(0.36, 2.6, 3.95, 4.95)
	wall_box(0.23, 1.8, 4.9, 5.6)
	wall_box(4.28, 6.6, -1.5, 1.25)
	wall_box(4.58, 6.6, 1.2, 1.9)
	wall_box(5.0, 6.6, 1.8, 2.4)
	wall_box(5.5, 6.6, 2.3, 2.75)
	wall_box(5.88, 6.6, 2.6, 4.38)
	wall_box(2.8, 3.70, 2.75, 4.05)
	for st in [Vector2(4.68, 2.50), Vector2(5.23, 2.80), Vector2(5.88, 3.26), Vector2(5.86, 4.07)]:
		solid(Vector3(st.x, 1.1, st.y), Vector3(0.36, 1.0, 0.36))
	# small things that belong to a bar
	prop("ashtray2", Vector3(1.12, 1.0, 1.35), 1.0, 40)
	prop("ashtray2", Vector3(0.95, 1.0, 4.62), 1.0, 200)
	prop("bottles:B9", Vector3(1.32, 1.0, 1.72), 1.0, 30)
	prop("bottles:B2", Vector3(3.2, 1.6, 3.1), 1.0, 200)
	prop("shot", Vector3(3.36, 1.6, 3.22), 1.0)
	prop("fancy_picture_frame_01", Vector3(1.92, 2.62, -1.40), 0.95)
	prop("trashbag", Vector3(-1.15, 0, 5.1), 0.8, 70)
	var piano := prop("piano", Vector3(-1.13, 0, 0.72), 0.9, 90)
	wall_box(-1.45, -0.85, 0.0, 1.42)
	prop("bottles:B7", Vector3(-1.2, 1.027, 1.15), 1.0, 60)
	prop("ashtray2", Vector3(-1.1, 1.027, 0.25), 1.0)
	hot(piano, Vector3(-1.1, 0.85, 0.72), Vector3(0.6, 0.7, 1.5), "walk", func(): return "PIANO", func(): return "Broken. Click it anyway.", func(): play("piano", -9, [0.375, 0.445, 0.5, 0.56, 0.667, 0.75][randi() % 6]))
	hot(pub.find_child("P_FrontDoor", true, false), Vector3(-1.72, 1.0, 4.5), Vector3(0.3, 2.0, 0.95), "walk", func(): return "THE DOOR", func(): return "Closed. You cannot leave.", knock)
	# dust in the light
	var dust := smoke_fx(Vector3(0.6, 1.5, 1.8), 46, 0.011, 0.45, 0.03)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(2.2, 1.0, 3.0)
	dust.spread = 180
	dust.lifetime = 9
	dust.gravity = Vector3.ZERO
	# the nephew
	nephew = Node3D.new()
	add_child(nephew)
	prop("street_rat", Vector3.ZERO, 3.2, 0, nephew)
	nephew.position = Vector3(-9, 0, 0)
	# metal needs something to mirror
	var rp := ReflectionProbe.new()
	rp.position = Vector3(1.0, 1.7, 1.2)
	rp.size = Vector3(5.2, 4.0, 5.6)
	rp.interior = true
	rp.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	add_child(rp)
	var rp2 := ReflectionProbe.new()
	rp2.position = Vector3(3.9, 2.2, 1.6)
	rp2.size = Vector3(6.0, 3.6, 7.2)
	rp2.interior = true
	rp2.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	add_child(rp2)

## Metal that was touched for forty years: scratches and dull spots from a real photo.
func old_metal(col: Color, rough := 0.9, scale3 := 2.6, world := false) -> StandardMaterial3D:
	var m := mat(col, rough, 1.0, "old_metal", scale3, true)
	m.uv1_world_triplanar = world
	m.normal_scale = 0.55
	m.metallic_specular = 0.6
	return m

func metal(col: Color, rough: float) -> StandardMaterial3D:
	var m := mat(col, rough, 1.0)
	m.metallic_specular = 0.6
	return m

## A sheet of printed glass with a lamp behind it.
func lit_glass(n: String, w: float, h: float, e: float, parent: Node3D) -> StandardMaterial3D:
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	q.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/tex/%s.png" % n)
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = e
	m.roughness = 0.6
	m.metallic_specular = 0.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	q.material_override = m
	parent.add_child(q)
	return m

## The frame of the niche: two posts, a beam with bulbs, a wooden ceiling.
## The way into the hall: two posts, a beam with bulbs, a brass strip on the floor.
func build_niche() -> void:
	var wood := mat(Color(0.50, 0.31, 0.21), 0.9, 0, "wood_table_worn", 1.4, true)
	for x in [-1.235, 1.015]:
		box(Vector3(x, 1.22, -1.475), Vector3(0.13, 2.44, 0.33), wood)
		box(Vector3(x, 0.10, -1.475), Vector3(0.16, 0.20, 0.36), wood)
		box(Vector3(x, 2.33, -1.475), Vector3(0.16, 0.05, 0.36), wood)
	box(Vector3(-0.11, 2.49, -1.475), Vector3(2.46, 0.13, 0.35), wood)
	box(Vector3(-0.11, 2.57, -1.475), Vector3(2.54, 0.035, 0.38), wood)
	box(Vector3(-0.11, -0.004, -1.50), Vector3(2.36, 0.016, 0.24), old_metal(Color(0.62, 0.42, 0.17), 1.0, 2.2, true))
	for i in 9:
		var b := prop("lightbulb_01", Vector3(-1.05 + i * 0.235, 2.475, -1.255), 0.62)
		b.rotation.x = PI / 2
		niche_bulbs.append(bulb_glow(b))
	for x in [-0.72, 0.5]:
		omni(Vector3(x, 2.30, -1.12), Color(1.0, 0.66, 0.34), 0.55, 1.9)

func bulb_glow(b: Node3D) -> StandardMaterial3D:
	var m := glow(Color(1.0, 0.68, 0.32), 1.6)
	var g_: MeshInstance3D = null
	for x in b.find_children("*", "MeshInstance3D", true, false):
		if g_ == null or x.mesh.get_surface_count() > 1:
			g_ = x
	for i in g_.mesh.get_surface_count():
		var o := g_.mesh.surface_get_material(i)
		if o and ("glass" in o.resource_name.to_lower() or "bulb" in o.resource_name.to_lower()):
			g_.set_surface_override_material(i, m)
	return m

## Real posters from the 1890s in thin black frames.
func poster(n: String, at: Vector3, yaw: float, h: float) -> void:
	var tex: Texture2D = load("res://assets/tex/poster_%s.jpg" % n)
	var w := h * tex.get_width() / tex.get_height()
	var p := Node3D.new()
	p.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), at)
	add_child(p)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	q.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = Color(0.80, 0.76, 0.70)
	m.roughness = 0.35
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	q.material_override = m
	q.position.z = 0.012
	p.add_child(q)
	var fr := mat(Color(0.10, 0.07, 0.05), 0.35)
	for s in [-1.0, 1.0]:
		box(Vector3(s * (w / 2 + 0.010), 0, 0.012), Vector3(0.022, h + 0.044, 0.026), fr, p)
		box(Vector3(0, s * (h / 2 + 0.010), 0.012), Vector3(w + 0.044, 0.022, 0.026), fr, p)

## The room behind the bar. You never go in, but you can look in.
func build_back_room() -> void:
	var wall := mat(Color(0.34, 0.30, 0.25), 0.95, 0, "plastered_wall_03", 0.4, true)
	var wood := mat(Color(0.40, 0.27, 0.19), 0.7, 0, "wood_table_worn", 1.4, true)
	# the same parquet as in the pub
	var parquet := mat(Color(0.62, 0.55, 0.50), 0.7)
	parquet.albedo_texture = load("res://assets/models/pub_Image_18.png")
	parquet.normal_enabled = true
	parquet.normal_texture = load("res://assets/tex/pub_floor_nor.png")
	parquet.uv1_triplanar = true
	parquet.uv1_world_triplanar = true
	parquet.uv1_scale = Vector3.ONE * 0.4
	box(Vector3(7.95, UP - 0.02, 0.0), Vector3(2.5, 0.04, 2.8), parquet)
	box(Vector3(7.95, 3.12, 0.0), Vector3(2.5, 0.04, 2.8), wall)
	box(Vector3(9.10, 1.85, 0.0), Vector3(0.04, 2.6, 2.8), wall)
	box(Vector3(7.95, 1.85, -1.22), Vector3(2.5, 2.6, 0.04), wall)
	box(Vector3(7.95, 1.85, 1.22), Vector3(2.5, 2.6, 0.04), wall)
	for s in [-1.0, 1.0]:
		box(Vector3(6.90, 1.85, 0.03 + s * 0.83), Vector3(0.06, 2.6, 0.80), wall)
	for k in [Vector3(8.75, UP, -0.75), Vector3(8.72, UP, -0.32), Vector3(8.74, UP + 0.58, -0.55)]:
		prop("keg", k, 1.0, randf() * 360)
	for y in [1.12, 1.62, 2.12]:
		box(Vector3(8.92, y, 0.55), Vector3(0.32, 0.03, 1.2), wood)
		for i in 7:
			if i != 3 or y > 2.0:
				prop("bottles:B%d" % [1, 2, 3, 5, 9, 10, 12][(i * 3 + int(y * 7)) % 7], Vector3(8.90, y + 0.015, 0.04 + i * 0.16), 0.92, i * 50)
	prop("crate_bottles", Vector3(8.55, UP, 0.55), 1.0, 100)
	prop("crate_bottles", Vector3(7.55, UP, -0.90), 1.0, 12)
	prop("crate_bottles", Vector3(7.52, UP + 0.30, -0.90), 1.0, -6)
	prop("wine_barrel_01", Vector3(7.6, UP, 0.92), 0.95, 0)
	var b := prop("lightbulb_01", Vector3(8.0, 2.42, 0.05), 1.0)
	b.rotation.x = PI
	bulb_glow(b)
	cyl(Vector3(8.0, 2.80, 0.05), 0.004, 0.62, mat(Color(0.02, 0.02, 0.02), 0.6))
	omni(Vector3(8.0, 2.30, 0.05), Color(1.0, 0.70, 0.40), 1.5, 3.0, true)
	poster("avril", Vector3(9.07, 2.52, -0.62), -90, 0.72)
	# posters on the wall by the bar
	poster("bruant", Vector3(6.535, 2.14, 1.02), -90, 0.66)
	poster("champ", Vector3(6.535, 2.14, 1.66), -90, 0.66)
	poster("moulin", Vector3(6.535, 2.14, 2.28), -90, 0.72)
	omni(Vector3(6.05, 2.75, 1.66), Color(1.0, 0.72, 0.45), 0.7, 1.7)

func build_machine() -> void:
	var root := Node3D.new()
	root.position = Vector3(0, 0.532, -0.90 + DEEP)
	add_child(root)
	machine_root = root
	wall_box(-0.5, 0.52, -1.5 + DEEP, -0.50 + DEEP, 0, 2)
	var st := prop("small_wooden_table_01", Vector3(0, 0, -1.0 + DEEP), 1.0)
	st.scale = Vector3(1.0, 1.0, 1.72)
	var mesh: Node3D = load("res://assets/models/slot5.glb").instantiate()
	root.add_child(mesh)
	var chrome := old_metal(Color(0.50, 0.35, 0.17), 0.55) # brass: smooth white metal looked like beige plastic
	chrome.albedo_texture = null
	chrome.normal_scale = 0.12
	var body := old_metal(Color(0.12, 0.10, 0.10), 0.8, 1.8)
	body.albedo_texture = null
	body.normal_scale = 0.12
	body.metallic = 0.6
	body.clearcoat_enabled = true
	body.clearcoat_roughness = 0.25
	var dark := mat(Color(0.03, 0.028, 0.03), 0.5)
	var ball := mat(Color(0.45, 0.02, 0.02), 0.12)
	ball.clearcoat_enabled = true
	candle = mat(Color(0.95, 0.75, 0.5), 0.3)
	candle.emission_enabled = true
	candle.emission = Color(1.0, 0.45, 0.12)
	for m in mesh.find_children("*", "MeshInstance3D", true, false):
		var nm := String(m.name)
		var mm: Material = chrome
		if nm == "Shell": mm = body
		elif nm == "LevBall": mm = ball
		elif nm == "TopLight": mm = candle
		elif nm.begins_with("Vent") or nm == "BillBox" or nm == "Tray": mm = dark
		elif nm in ["B_button1", "B_button2", "B_buton6", "B_button7"]: mm = dark
		if not nm in ["BillBox", "Tray"]:
			m.material_override = mm
	candle_l = omni(root.position + Vector3(0, 1.68, 0.1), Color(1.0, 0.5, 0.2), 0.4, 1.6)
	locked_mat = mat(Color(0.10, 0.03, 0.03), 0.9)
	lever = mesh.find_child("Lever", true, false)
	face_n = Node3D.new()
	face_n.transform = FACE
	root.add_child(face_n)
	top_n = Node3D.new()
	top_n.transform = Transform3D(Basis(Vector3.RIGHT, -0.0315), Vector3(0, 1.2107, -0.005))
	root.add_child(top_n)
	var low_n := Node3D.new()
	low_n.transform = Transform3D(Basis(Vector3.RIGHT, -1.339), Vector3(0, 0.3945, 0.2098))
	root.add_child(low_n)
	top_mat = lit_glass("glass_top", 0.686, 0.527, 0.55, top_n)
	lit_glass("glass_low", 0.755, 0.183, 0.35, low_n)
	var gm := lit_glass("glass_mid", 0.733, 0.439, 0.25, face_n)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	# reels
	var tex: Texture2D = load("res://assets/tex/symbols.png")
	for i in 10:
		var sm := StandardMaterial3D.new()
		sm.albedo_texture = tex
		sm.uv1_scale = Vector3(1 / 10.0, 1, 1)
		sm.uv1_offset = Vector3(i / 10.0, 0, 0)
		sm.albedo_color = Color(0.80, 0.77, 0.72)
		sm.emission_enabled = true
		sm.emission_texture = tex
		sm.emission = Color(0, 0, 0)
		sm.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
		sm.emission_energy_multiplier = 0.32
		sm.roughness = 0.7
		sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		symmat.append(sm)
		var fm: StandardMaterial3D = sm.duplicate()
		fm.albedo_texture = load("res://assets/tex/symbols_blur.png")
		fm.emission_texture = fm.albedo_texture
		fast_mat.append(fm)
	for c in Rules.COLS:
		var r := Reel.new()
		r.position = Vector3((c - 2) * CW, WINDOW_Y, -Reel.R - 0.014)
		face_n.add_child(r)
		r.setup(symmat, 0.128, fast_mat)
		reels.append(r)
		var pane := MeshInstance3D.new()
		var pq := QuadMesh.new()
		pq.size = Vector2(CW - 0.008, 0.285)
		pane.mesh = pq
		pane.layers = 0
		# not a child of the drum: a drum that has turned carries it away, and the orange frame hung beside its reel
		pane.position = Vector3((c - 2) * CW, WINDOW_Y, 0.004)
		face_n.add_child(pane)
		panes.append(pane)
		for row in 3:
			r.set_sym(row, g.grid[c][row])
	for c in 4:
		box(Vector3((c - 1.5) * CW, WINDOW_Y, -0.02), Vector3(0.0065, 0.31, 0.03), dark, face_n)
	var rl := omni(root.position + Vector3(0, 0.98, 0.30), Color(1.0, 0.86, 0.66), 0.35, 0.75)
	rl.omni_attenuation = 0.8
	led = text3("", Vector3(0, -0.140, 0.004), 0, 80, Color(1.9, 0.42, 0.16), 0.001, load("res://assets/fonts/Dseg.ttf"), face_n)
	led.shaded = false
	lines_l = text3("", Vector3(-0.277, -0.140, 0.004), 0, 34, Hud.CREAM, 0.0007, hud.f20, face_n)
	jack_l = text3("", Vector3(0.277, -0.140, 0.004), 0, 34, Hud.CREAM, 0.0007, hud.f20, face_n)
	for l in [lines_l, jack_l]:
		l.shaded = false
		l.modulate = Color(0.85, 0.74, 0.55)
	# the pay table on the top glass
	var order := [Rules.CUP, Rules.SEVEN, Rules.BULL, Rules.BOTTLE, Rules.SMOKES, Rules.LEMON]
	var side := [Rules.HAT, Rules.DUCK, Rules.WATCH, Rules.RAT]
	pay_icons.resize(10)
	pay_labels.resize(10)
	for i in 10:
		var k: int = order[i] if i < 6 else side[i - 6]
		var y := 0.006 - i * 0.0405 if i < 6 else -0.004 - (i - 6) * 0.058
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.037, 0.037) if i < 6 else Vector2(0.046, 0.046)
		q.mesh = qm
		q.position = Vector3(-0.275 if i < 6 else 0.075, y, 0.003)
		top_n.add_child(q)
		pay_icons[k] = q
		var ls := []
		for c in 3 if i < 6 else 1:
			var l := text3("", Vector3([-0.178, -0.0955, -0.013][c] if i < 6 else 0.112, y, 0.003), 0, 60, Hud.CREAM, 0.0005, hud.f20, top_n)
			l.shaded = false
			l.modulate = Color(0.92, 0.84, 0.68)
			if i >= 6:
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				l.line_spacing = -10
			ls.append(l)
		pay_labels[k] = ls
	coins = CPUParticles3D.new()
	coins.emitting = false
	coins.one_shot = true
	coins.amount = 24
	coins.explosiveness = 0.35
	coins.lifetime = 1.1
	coins.direction = Vector3(0, 0.55, 1)
	coins.spread = 26
	coins.initial_velocity_min = 0.6
	coins.initial_velocity_max = 1.4
	coins.gravity = Vector3(0, -4.5, 0)
	coins.angular_velocity_min = -500
	coins.angular_velocity_max = 500
	coins.particle_flag_rotate_y = true
	var cm := CylinderMesh.new()
	cm.top_radius = 0.014
	cm.bottom_radius = 0.014
	cm.height = 0.0035
	cm.radial_segments = 14
	cm.material = metal(Color(1.0, 0.72, 0.28), 0.25)
	coins.mesh = cm
	coins.position = root.position + Vector3(0, 0.24, 0.30)
	add_child(coins)
	root.add_child(tray)
	tray.setup(cm.material)
	# win lines, cell frames and price pops
	var fr := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for x in 64:
		for y in 64:
			var e: int = mini(mini(x, 63 - x), mini(y, 63 - y))
			fr.set_pixel(x, y, Color(1, 1, 1, 1.0 if e >= 2 and e < 6 else (0.03 if e >= 6 else 0.0)))
	var ft := ImageTexture.create_from_image(fr)
	for c in Rules.COLS:
		var col := []
		for row in 3:
			var q := MeshInstance3D.new()
			var qm := QuadMesh.new()
			qm.size = Vector2(0.130, 0.095)
			q.mesh = qm
			var m := glow(Color.WHITE, 1.6)
			m.albedo_texture = ft
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			q.material_override = m
			q.position = Vector3((c - 2) * CW, WINDOW_Y + (1 - row) * 0.095, 0.004)
			q.visible = false
			face_n.add_child(q)
			col.append(q)
		cells.append(col)
	var sm2 := StandardMaterial3D.new()
	sm2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm2.albedo_color = Color(0.03, 0.01, 0.0, 0.80)
	for c in Rules.COLS:
		var col2 := []
		for row in 3:
			var q := MeshInstance3D.new()
			var qm := QuadMesh.new()
			qm.size = Vector2(0.130, 0.095)
			q.mesh = qm
			q.material_override = sm2
			q.position = Vector3((c - 2) * CW, WINDOW_Y + (1 - row) * 0.095, 0.002)
			q.visible = false
			face_n.add_child(q)
			col2.append(q)
		shades.append(col2)
	for li in Rules.LINES.size():
		var l: Array = Rules.LINES[li]
		var parts := []
		var lm := glow(LINE_COL[li], 1.3)
		for c in 4:
			var a := Vector3((c - 2) * CW, WINDOW_Y + (1 - l[c]) * 0.095, 0.008)
			var b := Vector3((c - 1) * CW, WINDOW_Y + (1 - l[c + 1]) * 0.095, 0.008)
			var bar := box((a + b) / 2, Vector3(a.distance_to(b) + 0.006, 0.0075, 0.004), lm, face_n)
			bar.rotation.z = atan2(b.y - a.y, b.x - a.x)
			bar.visible = false
			bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parts.append(bar)
		line_marks.append(parts)
	for i in 6:
		var pl := text3("", Vector3.ZERO, 0, 90, Color.WHITE, 0.0008, hud.f40)
		pl.shaded = false
		pl.outline_size = 30
		pl.outline_modulate = Color(0.05, 0.02, 0.01)
		pl.render_priority = 5
		pl.outline_render_priority = 4
		pl.no_depth_test = true
		pops.append(pl)
	# three big lit buttons with the words printed on them
	for n in mesh.find_children("B_*", "MeshInstance3D", true, false):
		n.visible = false
	var dk := prop("deck", Vector3.ZERO, 1.0, 0, root)
	dk.transform = Transform3D(Basis(Vector3.RIGHT, 0.46), Vector3(0, 0.530, 0.104))
	(dk.find_child("plate", true, false) as MeshInstance3D).material_override = mat(Color(0.035, 0.03, 0.03), 0.35, 0.6)
	var bn := { "dbl": ["DOUBLE", Color(1.0, 0.10, 0.04)], "feed": ["UPGRADE", Color(1.0, 0.50, 0.05)], "spin": ["SPIN", Color(0.30, 0.95, 0.25)] }
	for k in bn:
		(dk.find_child("ring_" + k, true, false) as MeshInstance3D).material_override = mat(Color(0.72, 0.68, 0.62), 0.22, 1.0)
		var n: MeshInstance3D = dk.find_child("cap_" + k, true, false)
		var m := mat(bn[k][1].darkened(0.62), 0.18)
		m.clearcoat_enabled = true
		m.emission_enabled = true
		m.emission = bn[k][1]
		m.emission_energy_multiplier = 0.0
		n.material_override = m
		var l := text3(bn[k][0], Vector3(0, 0.0090, 0), 0, 64 if k == "spin" else 46, Color(0.98, 0.93, 0.82), 0.00046, hud.f40, n)
		l.rotation.x = -PI / 2
		l.shaded = false
		l.outline_size = 16
		l.outline_modulate = Color(0.04, 0.015, 0.01)
		deck[k] = { "node": n, "mat": m, "y": n.position.y, "label": l, "at": dk.position + dk.basis * n.position }
	hot(deck.dbl.node, root.position + deck.dbl.at, Vector3(0.150, 0.09, 0.09), "machine", func(): return "DOUBLE OR NOTHING" if g.can_double() else "DOUBLE", func(): return "50 / 50.  Win %s or lose %s." % [Hud.money(g.last_win), Hud.money(g.last_win)] if g.can_double() else "Win first.", double_up)
	hot(deck.feed.node, root.position + deck.feed.at, Vector3(0.215, 0.09, 0.09), "machine", func(): return "UPGRADE", func(): return Rules.FEED_TEXT[g.feed_id(g.fed)][1], feed)["price"] = func(): return [g.feed_cost(), g.cash >= g.feed_cost()]
	hot(deck.spin.node, root.position + deck.spin.at, Vector3(0.205, 0.09, 0.09), "machine", func(): return "SPIN", func(): return "Space.  %d left" % g.spins if g.spins > 0 else "No spins left", pull)
	# trinket shelves
	for sx in [-0.98, 0.82]:
		for y in [0.98, 1.36, 1.74]:
			var sh := prop("wallshelf", Vector3(sx, y - 0.03, -1.215 + DEEP), 1.25)
			sh.scale = Vector3(1.25, 1.1, 1.25)
	# how many things you may have, and that they can be sold: a board on the wall over the left shelves
	slots_l = note3("", Vector3(-0.98, 2.120, -1.346 + DEEP), 0, 0.46, 0.122, 76, hud.f20, Hud.INK, self, 0.014)
	slots_l.position.y = 0.026
	slots_l.shaded = false # to be read from the door of the hall
	var how := text3("Click an item to sell it", Vector3(0, -0.030, 0.002), 0, 70, Hud.GOLD, 0.0005, hud.f20, slots_l.get_parent())
	how.shaded = false
	how.name = "how"
	hot(lever, root.position + Vector3(0.45, 0.66, 0.05), Vector3(0.16, 0.62, 0.34), "machine", func(): return "SPIN", func(): return "Space.  %d left" % g.spins if g.spins > 0 else "No spins left", pull)
	omni(Vector3(-0.90, 2.0, -0.80 + DEEP), Color(1.0, 0.74, 0.5), 0.45, 1.3)
	omni(Vector3(0.78, 2.0, -0.80 + DEEP), Color(1.0, 0.74, 0.5), 0.45, 1.3)
	sit = hot(mesh, Vector3(0, 1.3, -0.95 + DEEP), Vector3(0.95, 1.7, 0.9), "walk", func(): return "PLAY", func(): return "%d spin%s left" % [g.spins, "" if g.spins == 1 else "s"], sit_down)
	sit.area.collision_layer = 8

func press_anim(key: String) -> void:
	var b: Dictionary = deck[key]
	play("click", -4, 0.8)
	me.tap(b.node.global_position)
	var tw := create_tween()
	tw.tween_property(b.node, "position:y", b.y - 0.007, 0.05)
	tw.tween_property(b.node, "position:y", b.y, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## A small black card on the edge of the bar: what it is and what it costs. Gives back the price text.
func price_card(title: String, z: float, tint := Hud.INK) -> Label3D:
	var p := note3("", Vector3(-1.612, 1.093, z), 90, 0.158, 0.078, 84, hud.f40)
	var c: Node3D = p.get_parent()
	on_foot(c, 0.078, 0.30)
	p.position.y = -0.011
	var n: Label3D = p.duplicate()
	n.font = hud.f20
	n.text = title
	n.font_size = mini(44, int(44.0 * 292.0 / n.font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x))
	n.position.y = 0.025
	n.modulate = tint
	c.add_child(n)
	return p

## A card that stands in front of a free item: its name and what it does, so nobody has to guess.
func gift_card(id: String, z: float, w: float) -> Node3D:
	w = minf(w, 0.40)
	var a := note3("", Vector3(-1.622, 1.118, z), 90, w, 0.130, 40, hud.f20)
	var c: Node3D = a.get_parent()
	on_foot(c, 0.130, 0.60)
	var room_w := (w - 0.02) / 0.0005
	a.text = Rules.TRINKETS[id][0]
	a.modulate = rare(id) if Rules.TRINKETS[id][2] > 0 else Hud.GOLD
	a.font = hud.f40
	a.font_size = mini(52, int(52.0 * room_w / a.font.get_string_size(a.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x))
	a.position.y = 0.043
	var d: Label3D = a.duplicate()
	d.font = hud.f20
	d.modulate = Hud.INK
	d.font_size = 46
	d.line_spacing = -6
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.width = room_w
	d.text = Rules.TRINKETS[id][1]
	if d.font.get_string_size(d.text, HORIZONTAL_ALIGNMENT_LEFT, -1, d.font_size).x > room_w: # two lines of the same length, no lonely last word
		var cut := d.text.rfind(" ", d.text.length() / 2 + 3)
		if cut > 0 and d.font.get_string_size(d.text.substr(cut + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, d.font_size).x < room_w:
			d.text = d.text.left(cut) + "\n" + d.text.substr(cut + 1)
	d.position.y = -0.018
	c.add_child(d)
	return c

## A long board, screwed to the front edge of the bar.
func bar_sign(txt: String, z: float, w: float, gift: bool) -> void:
	var l := note3(txt, Vector3(SIGN_AT.x, SIGN_AT.y, z), 90, w, 0.056 if not gift else 0.070, 72, hud.f20 if not gift else hud.f40, Hud.INK if not gift else Hud.GOLD, self, 0.026)
	l.font_size = mini(92 if gift else 62, int(62.0 * (w - 0.09) / 0.0005 / l.font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 62).x))
	l.set_meta("gift", gift)
	for sx in [-1.0, 1.0]:
		cyl(Vector3(sx * (w / 2 - 0.020), 0, 0.002), 0.0065, 0.004, mat(Color(0.62, 0.44, 0.18), 0.35, 0.9), l.get_parent(), 0.005).rotation.x = PI / 2
	l.get_parent().visible = not gift
	bar_signs.append(l)

## Long prices get smaller letters, so they stay on the card.
func fit_card(l: Label3D) -> void:
	# one letter size, only scaled: every new size makes a new 2 MB picture of all letters and keeps it
	l.font_size = 84
	l.pixel_size = 0.0005 * minf(1.0, 292.0 / maxf(1.0, l.font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 84).x))

## A pint from the tap and the soft dark spot under it.
func pint(n: Node3D) -> void:
	n.add_child(Pint.new())
	var sh := MeshInstance3D.new()
	sh.name = "shade"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.17, 0.17)
	sh.mesh = qm
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.40, 0.62, 1.0])
	gr.colors = PackedColorArray([Color(0, 0, 0, 0.72), Color(0, 0, 0, 0.62), Color(0, 0, 0, 0.22), Color(0, 0, 0, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_texture = gt
	sm.render_priority = -1
	sh.material_override = sm
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sh.rotation.x = -PI / 2
	sh.position.y = 0.002
	sh.set_meta("no_line", true)
	n.add_child(sh)

func thick_glass(col: Color, fill: float) -> ShaderMaterial:
	var g_ := ShaderMaterial.new()
	g_.shader = load("res://scripts/glass.gdshader")
	g_.set_shader_parameter("tint", col)
	g_.set_shader_parameter("fill", fill)
	return g_

## Clear glass with a paper label. The label is the only part of the picture that is not see-through.
func clear_bottle(n: Node3D) -> void:
	for m in n.find_children("*", "MeshInstance3D", true, false):
		if m.name == "bottle":
			var tex: Texture2D = m.mesh.surface_get_material(0).albedo_texture
			var gm := thick_glass(Color(0.80, 0.93, 1.0), 0.03)
			gm.set_shader_parameter("label", tex)
			gm.set_shader_parameter("has_label", true)
			m.set_surface_override_material(0, gm)

func build_bar() -> void:
	var rs := RandomNumberGenerator.new()
	rs.seed = 11
	var kinds := [1, 2, 3, 4, 5, 7, 9, 10, 11, 12, 13]
	# bottles on the round part of the bar and on the shelves behind it
	for p in [Vector2(4.76, 1.84), Vector2(4.90, 1.80), Vector2(4.90, 1.95), Vector2(5.03, 2.02), Vector2(5.05, 1.80), Vector2(5.18, 2.14)]:
		prop("bottles:B%d" % kinds[rs.randi() % kinds.size()], Vector3(p.x, BAR_Y, p.y), rs.randf_range(0.86, 1.0), rs.randf() * 360)
	for y in [1.65, 2.0, 2.35, 2.69]:
		var x := 5.40
		while x < 6.45:
			if rs.randf() < 0.86:
				prop("bottles:B%d" % kinds[rs.randi() % kinds.size()], Vector3(x, y, -1.24 + rs.randf_range(-0.04, 0.05)), rs.randf_range(0.80, 0.90), rs.randf() * 360)
			x += rs.randf_range(0.105, 0.15)
		var z := -1.0
		while z < -0.55:
			if rs.randf() < 0.86:
				prop("bottles:B%d" % kinds[rs.randi() % kinds.size()], Vector3(6.38 + rs.randf_range(-0.04, 0.04), y, z), rs.randf_range(0.80, 0.90), rs.randf() * 360)
			z += rs.randf_range(0.105, 0.15)
	omni(Vector3(5.75, 2.55, -0.75), Color(1.0, 0.62, 0.32), 0.9, 1.7)
	omni(Vector3(5.9, 2.9, 1.0), Color(1.0, 0.62, 0.35), 0.5, 2.2)
	prop("wine_barrel_01", Vector3(4.86, UP, -0.46), 1.02, 40)
	# lamps under the roof of the bar
	for z in [-0.95, 0.05, 1.0]:
		var s := SpotLight3D.new()
		s.position = Vector3(4.28, 3.05, z)
		add_child(s)
		s.look_at_from_position(s.position, Vector3(4.55, BAR_Y, z + 0.02), Vector3.FORWARD)
		s.light_color = Color(1.0, 0.74, 0.46)
		s.light_energy = 3.4
		s.spot_range = 3.0
		s.spot_angle = 46.0
		s.shadow_enabled = z == 0.05
		s.shadow_bias = 0.03
	var key := omni(Vector3(4.05, 2.35, -0.1), Color(1.0, 0.78, 0.56), 0.55, 1.7)
	key.light_specular = 0.4
	neon = neon_sign("LAST CALL", Vector3(1.80, 3.12, -1.394), 0.25, NEON_RED)
	neon_light = omni(Vector3(1.80, 2.95, -1.0), Color(1.0, 0.14, 0.12), 1.2, 3.0)
	for sx in [-0.55, 0.55]: # the tubes light their own box from left to right
		neon_glow.append(omni(Vector3(1.80 + sx, 3.12, -1.20), Color(1.0, 0.10, 0.06), 0.9, 0.7))
	# Vince
	rat = Node3D.new()
	add_child(rat)
	rat.position = Vector3(5.12, 0.70, VINCE_AT.z)
	rat.rotation.y = VINCE_YAW
	var v := Node3D.new()
	v.scale = Vector3.ONE * 1.04
	rat.add_child(v)
	prop("vince", Vector3.ZERO, 1.0, 0, v)
	for m in v.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var bm: BaseMaterial3D = m.mesh.surface_get_material(i).duplicate()
			bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			if "blinn1" in bm.resource_name:
				bm = mat(Color(0.012, 0.01, 0.01), 0.04)
				bm.clearcoat_enabled = true
			else:
				bm.metallic = 0.0
				bm.metallic_texture = null
				bm.metallic_specular = 0.25
			m.set_surface_override_material(i, bm)
	skel = v.find_children("*", "Skeleton3D", true, false)[0]
	for i in skel.get_bone_count():
		if skel.get_bone_name(i).begins_with("Head_M"):
			head_i = i
	head_rest = skel.get_bone_global_pose(head_i).basis.orthonormalized()
	var at := BoneAttachment3D.new()
	at.bone_name = skel.get_bone_name(head_i)
	skel.add_child(at)
	# a real cigar between his teeth
	var hg := skel.global_transform * skel.get_bone_global_pose(head_i)
	var cig := prop("cigar", Vector3.ZERO, 1.0, 0, at)
	cig.transform = hg.affine_inverse() * v.global_transform * Transform3D(Basis.from_euler(CIGAR[1]).scaled(Vector3.ONE * 0.82), CIGAR[0])
	cyl(Vector3(0, 0.1525, 0), 0.0092, 0.007, mat(Color(0.30, 0.27, 0.25), 1.0), cig, 0.0078)
	cyl(Vector3(0, 0.1492, 0), 0.0095, 0.003, glow(Color(1.0, 0.16, 0.02), 1.1), cig)
	var hat := prop("fedora", Vector3.ZERO, 1.0, 0, at)
	hat.transform = hg.affine_inverse() * v.global_transform * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-9.0)).scaled(Vector3.ONE * 0.215), Vector3(0, 1.598, -0.045))
	for m in hat.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var bm: BaseMaterial3D = m.mesh.surface_get_material(i).duplicate()
			bm.albedo_color = Color(0.55, 0.50, 0.47)
			bm.roughness = 0.95
			m.set_surface_override_material(i, bm)
	cig_smoke = smoke_fx(Vector3.ZERO, 8, 0.10, 0.10, 0.12)
	cig_tip = Node3D.new()
	cig_tip.position = Vector3(0, 0.155, 0)
	cig.add_child(cig_tip)
	rat_home = rat.transform
	vince_hot = hot(v, Vector3(5.12, 2.14, 0.03), Vector3(0.6, 0.8, 0.6), "walk", func(): return "VINCE" if not picking else "TAKE %s" % Hud.money(skip_cash()), func(): return "Talk" if not picking else "Money, not an item", talk)
	base = bar_base
	suitcase = prop("vintage_suitcase", Vector3(-1.86, 1.06, 1.03), 0.46, 90)
	suit_hot = hot(suitcase, Vector3(-1.86, 1.22, 1.03), Vector3(0.4, 0.36, 0.40), "walk", func(): return "RESTOCK", func(): return "3 new items", reroll)
	suit_hot["price"] = func(): return [g.reroll_price(), g.cash >= g.reroll_price()]
	# goods
	var zs := { "beer": 0.025, "vodka": -0.195, "smokes": -0.415, "lime": -0.635 }
	for k in zs:
		var n := Node3D.new()
		n.transform = base * Transform3D(Basis.IDENTITY, Vector3(-1.75, 1.06, zs[k]))
		add_child(n)
		match k:
			"beer":
				pint(n)
			"vodka":
				paint(prop("shot", Vector3(0.035, 0, -0.052), 0.92, 0, n), glass(Color(0.85, 0.92, 1.0), 0.22))
				clear_bottle(prop("vodka", Vector3(-0.055, 0, 0.01), 1.12, 90, n))
			"smokes":
				prop("cigarette_pack", Vector3.ZERO, 1.5, 70, n)
			"lime":
				prop("food_lime_01", Vector3(0, 0, 0.02), 1.15, 0, n)
				prop("food_lime_01", Vector3(0.02, 0, -0.06), 1.0, 80, n)
		goods[k] = n
		price_tags[k] = price_card(GOODS[k][0], zs[k])
		goods_hots[k] = hot(n, Vector3(-1.72, 1.15, zs[k]), Vector3(0.24, 0.24, 0.215), "walk", func(): return GOODS[k][0], func(): return good_desc(k), func(): buy(k))
		goods_hots[k]["price"] = func(): return [g.price(k), g.can_buy(k)]
	var reg := prop("CashRegister_01", Vector3(-2.028, 1.06, -0.991), 0.78, 68)
	for m in reg.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var bm = m.mesh.surface_get_material(i)
			if bm is BaseMaterial3D:
				bm = bm.duplicate()
				bm.albedo_color = Color(0.46, 0.43, 0.38, bm.albedo_color.a)
				m.set_surface_override_material(i, bm)
	# what is what: things that stay with you on the left, things you use up on the right
	bar_sign("YOUR ITEMS  10 / 10:  they work every night", 0.53, 0.64, false)
	bar_sign("EVERY DAY:  drinks and smokes, you use them up", -0.250, 0.74, false)
	bar_sign("FREE ITEM:  TAKE ONE", 0.12, 1.30, true)
	# the same card as for the goods, in front of the till
	till_label = price_card("GO HOME", -0.845)
	till_label.get_parent().position += base.basis * Vector3(-0.045, 0, 0)
	till_sign = till_label.get_parent().get_child(2)
	till_light = omni(Vector3(-1.55, 1.80, -1.00), Color(1.0, 0.75, 0.35), 0.6, 1.1)
	drawer = reg.find_child("*drawer*", true, false)
	if drawer:
		# the model comes with an open drawer
		drawer.position.z -= 0.175
		drawer_z = drawer.position.z
	till_hot = hot(reg, Vector3(-1.95, 1.34, -1.06), Vector3(0.58, 0.66, 0.50), "walk", func(): return ("PAY  %s" % Hud.money(g.debt)) if g.debt > 0 else "GO HOME", func(): return pay_desc(), pay)
	base = Transform3D.IDENTITY

func build_still() -> void:
	base = still_base
	var stove := prop("barrel_stove", Vector3(2.15, 0, 0.42), 1.0, -90)
	pot = prop("brass_pot_01", Vector3(2.15, 0.84, 0.42), 1.35, 0)
	solid(Vector3(2.2, 1, 0.05), Vector3(0.75, 2, 1.4))
	var cop := mat(Color(0.85, 0.42, 0.22), 0.3, 0.75)
	cyl(Vector3(2.15, 1.235, 0.42), 0.185, 0.19, cop, self, 0.04)
	var coil: Node3D = load("res://assets/models/coil.glb").instantiate()
	coil.transform = base * Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * Basis(Vector3.UP, PI / 2), Vector3(2.15, 0.62, -0.33))
	add_child(coil)
	paint(coil, cop)
	var tub := prop("wooden_bucket_01", Vector3(2.15, 0.36, -0.33), 1.25, 0)
	tub.position.y = UP + 0.3
	prop("wooden_crate_01", Vector3(2.15, 0, -0.33), 0.8, 8)
	var jug := prop("jug_01", Vector3(1.77, 0.0, -0.19), 1.25, 90)
	fire_light = omni(Vector3(1.72, 0.45, 0.42), Color(1.0, 0.42, 0.1), 1.6, 2.2)
	omni(Vector3(1.5, 1.9, -0.1), Color(1.0, 0.72, 0.45), 0.7, 2.6)
	var btab := prop("small_wooden_table_01", Vector3(2.2, 0, -1.02), 0.9, 90)
	solid(Vector3(2.2, 0.3, -1.02), Vector3(0.5, 0.6, 0.85))
	still_fx.append(smoke_fx(Vector3(2.15, 1.35, 0.42), 10, 0.35, 0.16, 0.22))
	# what moonshine is good for, for people who see it the first time
	var card := note3("", Vector3(2.42, 1.53, -0.98), -90, 0.96, 0.90, 60, hud.f20)
	still_card = card.get_parent()
	for sx in [-0.40, 0.40]: # it hangs from the pipe on two iron rods
		cyl(Vector3(sx, 0.47 + ROD / 2.0, -0.006), 0.006, ROD, mat(Color(0.05, 0.045, 0.04), 0.5, 0.6), still_card)
	card.queue_free()
	var y := 0.365
	for r in [["MOONSHINE", 104, Hud.GOLD, hud.f40, 0.115], ["Take a bottle, then click:", 60, Hud.CREAM, hud.f20, 0.110],
		["Drink it", 62, Hud.GOLD, hud.f40, 0.070], ["next win +3x, glass +4", 64, Hud.INK, hud.f20, 0.105],
		["Slot machine", 62, Hud.GOLD, hud.f40, 0.070], ["5 lucky spins: more wins", 64, Hud.INK, hud.f20, 0.105],
		["Vince", 62, Hud.GOLD, hud.f40, 0.070], ["he sleeps, his rats do not steal", 64, Hud.INK, hud.f20, 0.0]]:
		var l := text3(r[0], Vector3(0, y, 0.003), 0, r[1], r[2], 0.0008, r[3], still_card)
		l.name = "row"
		y -= r[4]
	drops = CPUParticles3D.new()
	drops.amount = 2
	drops.lifetime = 0.5
	drops.gravity = Vector3(0, -3, 0)
	drops.initial_velocity_max = 0.0
	var sp := SphereMesh.new()
	sp.radius = 0.009
	sp.height = 0.022
	sp.radial_segments = 6
	sp.rings = 3
	sp.material = glow(Color(0.75, 0.9, 1.0), 0.6)
	drops.mesh = sp
	drops.position = base * Vector3(1.77, 0.56, -0.18)
	add_child(drops)
	tarp = Node3D.new()
	add_child(tarp)
	var tm: Node3D = load("res://assets/models/tarp.glb").instantiate()
	tarp.add_child(tm)
	tm.scale = Vector3(1.0, 1.06, 1.0)
	var cloth := mat(Color(0.75, 0.68, 0.55), 1.0, 0, "hessian_230", 2.2, true)
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.uv1_world_triplanar = false
	paint(tm, cloth)
	tarp.position = Vector3(2.15, 0.0, 0.05)
	tarp.transform = base * tarp.transform
	tarp_home = tarp.transform
	var th := hot(tarp, Vector3(2.1, 0.7, 0.05), Vector3(1.0, 1.5, 1.6), "walk", func(): return "WHAT IS THIS?", func(): return "Pull it off" if g.night >= Rules.STILL_NIGHT else "Opens on night %d" % Rules.STILL_NIGHT, pull_still)
	th.area.collision_layer = 16
	var still_tx := func(): return "Next bottle: %d%%.  %d left tonight" % [int(g.drip * 100), g.mash] if g.mash > 0 else "Empty until tomorrow"
	hot(stove, Vector3(2.15, 0.7, 0.42), Vector3(0.6, 1.4, 0.6), "walk", func(): return "YOUR STILL", still_tx, func(): hud.note(still_tx.call()))["still"] = true
	still_jug = jug
	hot(jug, Vector3(2.0, 0.4, -0.33), Vector3(0.7, 0.9, 0.6), "walk", func(): return "YOUR STILL", still_tx, func(): hud.note(still_tx.call()))["still"] = true
	hot(btab, Vector3(2.2, 0.68, -1.02), Vector3(0.5, 0.45, 0.85), "walk", func(): return "TAKE A BOTTLE" if g.bottles.size() > 0 and carry == null else ("PUT IT BACK" if carry else "EMPTY SHELF"), func(): return "The card says what it can do." if g.bottles.size() > 0 else "Bottles from the still end up here.", take_bottle)["still"] = true
	base = Transform3D.IDENTITY

# ---------------------------------------------------------------- roulette and secrets

const RUN := "user://run.dat"
const TV := ["He has been spinning since 1987. We are all very proud.", "That is my cousin. Nine hours. He is winning.", "I put my nephew's college in this. He is not going to college.", "I feel attacked by my own TV.", "My law firm. We lost every case. We still got paid."]

func build_extras() -> void:
	add_child(rou)
	rou.position = Casino.WHEEL_AT
	rou.rotation.y = -PI / 2
	rou.setup(self)
	for k in ["roulette", "wheel"]:
		views[k] = [rou.transform * VIEWS[k][0], rou.transform * VIEWS[k][1], VIEWS[k][2]]
	var rh := hot(rou, Casino.WHEEL_AT + Vector3(0, 0.6, 0), Vector3(1.0, 1.2, 1.8), "walk", func(): return "PLAY ROULETTE" if g.roulette_open() else "ROULETTE", func(): return table_tip(true), func():
		if g.roulette_open():
			sit_roulette()
		else:
			pull_table())
	rh.area.collision_layer = 8
	solid(Casino.WHEEL_AT + Vector3(0, 0.6, 0), Vector3(1.02, 1.2, 1.86))
	add_child(bj)
	bj.position = Casino.TABLE_AT
	bj.setup(self)
	var eye: Array = VIEWS.blackjack
	views["blackjack"] = [Casino.TABLE_AT + eye[0], Casino.TABLE_AT + eye[1], eye[2]]
	var ch := hot(bj, Casino.TABLE_AT + Vector3(0, 0.62, 0), Vector3(1.8, 0.62, 1.8), "walk", func(): return "PLAY BLACKJACK" if g.cards_open() else "BLACKJACK", func(): return table_tip(false), func():
		if g.cards_open():
			sit_cards()
		else:
			pull_cards())
	ch.area.collision_layer = 8
	base = tv_base
	var tvn := prop("Television_01", Vector3(2.3, 1.75, 3.0), 0.8, -90)
	var tsh := prop("wallshelf", Vector3(2.44, 1.69, 3.0), 1.9, -90)
	tsh.scale = Vector3(1.9, 1.2, 2.2)
	# TV
	tv_light = omni(Vector3(1.95, 1.95, 3.0), Color(0.6, 0.8, 1.0), 0.0, 2.0)
	tv_label = text3("", Vector3(2.04, 2.26, 3.0), -90, 50, Color(0.7, 0.9, 1.4), 0.0011, hud.f40)
	tv_label.shaded = false
	hot(tvn, Vector3(2.25, 1.95, 3.0), Vector3(0.5, 0.45, 0.55), "walk", func(): return "OLD TV", func(): return "Next channel", func():
		tv_on = true
		tv.show_channel(tv_i)
		tv_screen.visible = true
		tv_label.text = "CH %d  %s" % [tv_i % TV.size() + 1, TvShow.NAMES[tv_i % TV.size()]]
		play("click", -6, 0.7)
		bark(TV[tv_i % TV.size()])
		tv_i += 1)
	add_child(tv)
	tv.setup(hud.f40)
	tv.play = play
	tv_screen = MeshInstance3D.new()
	var tq := QuadMesh.new()
	tq.size = Vector2(0.298, 0.226)
	tv_screen.mesh = tq
	var tmat := StandardMaterial3D.new()
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.albedo_texture = tv.get_texture()
	tv_screen.material_override = tmat
	tv_screen.transform = base * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(2.127, 1.959, 2.947))
	tv_screen.visible = false
	add_child(tv_screen)
	base = Transform3D.IDENTITY
	# the key board: one key for every game you win
	var kb := Vector3(-0.98, 2.80, -1.40)
	omni(kb + Vector3(0.0, 0.30, 0.42), Color(1.0, 0.76, 0.5), 0.75, 1.1)
	var kbn := box(kb, Vector3(0.80, 0.40, 0.022), mat(Color(0.62, 0.42, 0.30), 0.6, 0, "wood_table_worn", 1.5))
	text3("5 KEYS = YOUR BAR", kb + Vector3(0, 0.145, 0.013), 0, 60, Hud.CREAM, 0.0009, hud.f40).shaded = true
	for i in 5:
		var at := kb + Vector3(-0.29 + i * 0.145, 0.085, 0.0)
		cyl(at + Vector3(0, 0, 0.024), 0.004, 0.04, mat(Color(0.55, 0.5, 0.42), 0.4, 0.8)).rotation.x = PI / 2
		var k := prop("oldkey", at + Vector3(0, -0.078, 0.026), 1.0)
		k.rotation.z = [0.03, -0.04, 0.02, -0.02, 0.05][i]
		for m in k.find_children("*", "MeshInstance3D", true, false):
			for j in m.mesh.get_surface_count():
				var bm: BaseMaterial3D = m.mesh.surface_get_material(j).duplicate()
				bm.albedo_color = Color(1.0, 0.78, 0.42)
				m.set_surface_override_material(j, bm)
		deed.append(k)
	hot(kbn, kb, Vector3(0.80, 0.42, 0.08), "walk", func(): return "KEYS  %d / 5" % mini(int(save.asc), 5), func(): return "Pay 5 nights = 1 key.\n5 keys = your bar.", func(): bark("Do not touch the keys."))
	base = Transform3D.IDENTITY
	# clock shows the real time
	clock_node = prop("vintage_grandfather_clock_01", Vector3(6.32, UP, 5.3), 0.95, -125)
	hot(clock_node, Vector3(6.3, 1.7, 5.3), Vector3(0.6, 2.1, 0.6), "walk", func(): return "GRANDFATHER CLOCK", func(): return "The real time", func():
		var n := Time.get_time_dict_from_system()
		play("lever", -10, 0.5)
		var c := "Go to sleep." if n.hour < 6 else ("It is early for a drink." if n.hour < 12 else ("You should be at work." if n.hour < 18 else "A good time to play."))
		bark("%02d:%02d. %s" % [n.hour, n.minute, c], "CLOCK"))
	# the blackboard stands where you come into the casino: what the tables take tonight
	base = Transform3D(Basis(Vector3.UP, deg_to_rad(-34.0)), BOARD_AT)
	var chalk := prop("standing_chalkboard_01", Vector3.ZERO, 0.72, 0)
	board_l.clear()
	for side in [1, -1]:
		var chalk_l := text3("", Vector3(0.0, 0.72, 0.153 * side), 0 if side == 1 else 180, 60, Color(1.0, 0.95, 0.78), 0.0009, hud.hand)
		chalk_l.rotation.x = -0.2
		chalk_l.shaded = false
		chalk_l.line_spacing = -8
		board_l.append(chalk_l)
	omni(Vector3(0.1, 1.25, 0.55), Color(1.0, 0.82, 0.55), 0.7, 1.3)
	hot(chalk, Vector3(0, 0.6, 0.05), Vector3(0.6, 1.0, 0.35), "walk", func(): return "THE HOUSE", func(): return "What the tables take tonight", func(): pass)
	base = Transform3D.IDENTITY
	solid(BOARD_AT + Vector3(0, 0.5, 0), Vector3(0.5, 1.0, 0.5))
	# a tin sign on the front door
	base = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-1.70, 1.62, 4.5))
	var sm := QuadMesh.new()
	sm.size = Vector2(0.44, 0.275)
	var smt := StandardMaterial3D.new()
	smt.albedo_texture = load("res://assets/tex/sign.png")
	smt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	smt.roughness = 0.55
	smt.metallic = 0.15
	smt.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sg := MeshInstance3D.new()
	sg.mesh = sm
	sg.material_override = smt
	sg.transform = base * Transform3D(Basis(Vector3(0, 0, 1), 0.035), Vector3(0, 0, 0.012))
	add_child(sg)
	for sx in [-1.0, 1.0]:
		var cs := cyl(Vector3(sx * 0.088, 0.185, 0.012), 0.0022, 0.215, mat(Color(0.25, 0.2, 0.14), 0.9))
		cs.rotation.z += sx * 0.98
	cyl(Vector3(0, 0.245, 0.0), 0.007, 0.03, mat(Color(0.6, 0.5, 0.3), 0.35, 0.9)).rotation.x += PI / 2
	base = Transform3D.IDENTITY
	# the jukebox
	var jb := prop("jukebox", Vector3(3.42, UP, 5.12), 1.0, 180)
	wall_box(2.86, 3.98, 4.70, 5.6)
	juke_l = omni(Vector3(3.42, 1.75, 4.45), Color(1.0, 0.5, 0.22), 0.8, 1.5)
	juke_hot = hot(jb, Vector3(3.42, 1.35, 5.0), Vector3(1.0, 1.5, 0.8), "walk", func(): return "JUKEBOX", func(): return "%s\nNext song: click or M" % (SONGS[radio_now] if SONGS.has(radio_now) else "..."), use_radio)
	base = dart_base
	dart_hot = hot(prop("dartboard", DARTBOARD, 1.0), DARTBOARD + Vector3(0, 0, 0.02), Vector3(0.62, 0.62, 0.08), "walk", func(): return "DARTS", func():
		return "No darts left tonight" if g.darts >= Rules.DARTS else "%d left.  %s" % [Rules.DARTS - g.darts, "Click when the dot is on the middle.\nBullseye: +1 spin" if not g.dart_won else "You have the spin already"], throw_dart)
	base = Transform3D.IDENTITY
	# nephew
	nephew_hot = hot(nephew, Vector3(-9, 0.1, 0), Vector3(0.5, 0.35, 0.5), "walk", func(): return "VINCE'S NEPHEW", func(): return "Catch him!" if not nephew_caught else "He has no more money", catch_nephew)

const DARTBOARD := Vector3(-1.45, 1.55, -1.44)
const BULL := 0.024 # the red middle and its ring, with a little kindness
var dart_hot := {}
var darts: Array = [] # they stay in the board until the next night
var dart_fly := false

## Where the dot is on the board, from its middle. Your hand is never still, and drinks do not help.
func dart_aim() -> Vector2:
	var fr := dart_base * Transform3D(Basis.IDENTITY, DARTBOARD + Vector3(0, 0, 0.04))
	var o := fr.affine_inverse() * cam.global_position
	var d := fr.basis.inverse() * -cam.global_basis.z
	var p := Vector2(o.x, o.y) + Vector2(d.x, d.y) * (o.z / maxf(0.05, -d.z))
	var a := 0.055 + 0.004 * g.drunk
	return p + Vector2(sin(t * 1.6), sin(t * 2.3 + 0.8)) * a

func throw_dart() -> void:
	if dart_fly or g.darts >= Rules.DARTS:
		if not dart_fly:
			await_guard("No darts left tonight.")
		return
	dart_fly = true
	var at := dart_aim()
	var bull := at.length() < BULL
	var spin := g.throw_dart(bull)
	var now := g
	save_run() # before it lands: quitting does not bring a dart back
	var d := prop("dart", Vector3.ZERO, 1.0, 0)
	darts.append(d)
	var fr := dart_base * Transform3D(Basis.IDENTITY, DARTBOARD)
	var on := at.length() < 0.235
	var to := fr * Vector3(at.x, at.y, 0.022 if on else -0.012)
	var from := cam.global_position - cam.global_basis.z * 0.25 - cam.global_basis.y * 0.10 + cam.global_basis.x * 0.08
	var turn := fr.basis * Basis.from_euler(Vector3(randf_range(-0.16, -0.04), randf_range(-0.08, 0.08), randf() * TAU))
	d.global_transform = Transform3D(turn, from)
	play("whoosh", -16, 1.6)
	var tw := create_tween()
	tw.tween_property(d, "global_position", to, 0.2)
	await tw.finished
	dart_fly = false
	if g != now or not in_run:
		return
	play("dart", -9)
	refresh()
	if spin:
		play("bell", -10)
		hud.bump()
		hud.stamp("+1 SPIN", Color("a9c777"))
		bark("Bullseye. Fine. One more spin.")
	elif bull:
		bark("Again? Show-off.")
	elif not on:
		bark("That is the wall.")
	elif g.darts >= Rules.DARTS and not g.dart_won:
		chat(["My nephew throws better.", "Not bad. Not good.", "Tomorrow, maybe."].pick_random())

## The dot on the screen shows where the dart goes.
func dart_dot() -> void:
	var on: bool = hovered != null and not dart_hot.is_empty() and hovered == dart_hot and g.darts < Rules.DARTS and view == "walk"
	var off := Vector2.ZERO
	if on:
		var a := dart_aim()
		var vp := get_viewport().get_visible_rect().size
		off = (cam.unproject_position(dart_base * (DARTBOARD + Vector3(a.x, a.y, 0.04))) - vp / 2.0) * 360.0 / vp.y
	hud.cross.position = off

func knock() -> void:
	knocks += 1
	play("knock", -4)
	if knocks == 7:
		g.cigs += 1
		bark("...take this and go away.  (+1 smoke)", "THE DOOR")
	elif knocks > 7:
		bark("GO AWAY.", "THE DOOR")
	elif knocks == 4:
		bark("...", "THE DOOR")

func catch_nephew() -> void:
	if nephew_caught:
		return
	nephew_caught = true
	goal("nephew")
	play("squeak2", -8, 1.5)
	g.cash += roundf(4 * g.night_scale())
	play("coin1", -6)
	hud.bump()
	bark("Hey! He dropped %s." % Hud.money(4 * g.night_scale()))

# ---------------------------------------------------------------- achievements

func goal(id: String) -> void:
	if save.goals.has(id):
		return
	save.goals.append(id)
	save.cheese = int(save.cheese) + int(Goals.LIST[id][3])
	run_cheese += int(Goals.LIST[id][3])
	store_save()
	hud.toast(id)

## Everything that can be read from the state of the game.
func check_goals() -> void:
	if not in_run:
		return
	if g.stats.best >= 1.0: goal("win")
	if g.stats.best >= 1e3: goal("spin1k")
	if g.stats.best >= 1e6: goal("spin1m")
	if g.stats.best >= 1e9: goal("spin1b")
	if g.stats.stolen > 0: goal("robbed")
	if g.stats.smokes >= 10: goal("smoke")
	if g.fed >= 8: goal("feed")
	if g.combos().size() >= 3: goal("combo3")
	if save.seen.size() >= 25: goal("things")

# ---------------------------------------------------------------- menus

func build_title() -> void:
	title_ui.size = Vector2(640, 360)
	title_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(title_ui)
	hud.paper(Rect2(6, -30, 268, 420), title_ui)
	for w in [["LAST", 14], ["CALL", 48]]:
		var a := hud.label(42, Hud.INK, hud.title_font)
		a.text = w[0]
		hud.put(a, Rect2(40, w[1], 214, 44), title_ui)
	# five keys: the whole goal of the game in one row. Point at them and they tell you what they are for.
	for i in 5:
		title_keys.append(hud.menu_icon(10, Rect2(39 + i * 42, 96, 40, 40), title_ui))
	level_l = hud.label(11, Hud.FADED)
	hud.put(level_l, Rect2(41, 138, 270, 16), title_ui)
	var over := Control.new()
	hud.put(over, Rect2(39, 98, 210, 36), title_ui)
	over.mouse_entered.connect(func(): level_l.show())
	over.mouse_exited.connect(func(): level_l.visible = int(save.asc) == 0)
	menu_col.position = Vector2(34, 164)
	menu_col.size = Vector2(212, 160)
	menu_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_col.add_theme_constant_override("separation", 1)
	title_ui.add_child(menu_col)
	var fresh := func(): panels.open_board("who")
	cont_btn = hud.plate_button("Continue", continue_run)
	new_plate = hud.plate_button("New game", fresh)
	new_word = hud.word_button("New game", fresh)
	for x in [cont_btn, new_plate, new_word, hud.word_button("Upgrades", func(): panels.open_board("up")), hud.word_button("Settings", toggle_pause), hud.word_button("Test mode", start_test), hud.word_button("Quit", func(): get_tree().quit())]:
		menu_col.add_child(x)
		x.pressed.connect(func(): play("click", -10))
	best_l = hud.label(13, Hud.FADED)
	hud.put(best_l, Rect2(420, 332, 204, 18), title_ui, HORIZONTAL_ALIGNMENT_RIGHT)
	title_refresh()

func title_refresh() -> void:
	cont_btn.visible = read_run() is Dictionary
	new_plate.visible = not cont_btn.visible
	new_word.visible = cont_btn.visible
	show_deed()
	var n := mini(int(save.asc), 5)
	for i in 5:
		title_keys[i].modulate = Color.WHITE if i < n else Color(0.55, 0.52, 0.48, 0.9)
	level_l.text = "The bar is yours. You can still play." if save.owner else "Pay 5 nights = 1 key.  5 keys = your bar."
	level_l.visible = n == 0
	best_l.text = "Best: night %d" % int(save.best) if int(save.best) > 0 else ""

func build_pause() -> void:
	pause_ui.size = Vector2(640, 360)
	hud.root.add_child(pause_ui)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.018, 0.86) # 0.72 let the price tags on the bar shine through the words
	hud.put(bg, Rect2(-900, -600, 2440, 1560), pause_ui)
	hud.paper(Rect2(150, 14, 340, 332), pause_ui)
	var a := hud.label(26, Hud.INK, hud.title_font)
	a.text = "Settings"
	hud.put(a, Rect2(0, 34, 640, 36), pause_ui, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 84
	for o in [["master", "All sound"], ["sfx", "Effects"], ["music", "Music"], ["mouse", "Mouse speed"]]:
		var key: String = o[0]
		var l := hud.label(20, Hud.INK)
		l.text = o[1]
		hud.put(l, Rect2(170, y, 110, 22), pause_ui)
		var v := hud.label(20, Hud.INK)
		v.text = "%d%%" % int(round(cfg[key] * 100))
		hud.put(v, Rect2(444, y, 50, 22), pause_ui)
		var s := HSlider.new()
		s.max_value = 1.0
		s.step = 0.05
		s.focus_mode = Control.FOCUS_NONE
		s.value = cfg[key]
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color("4a3d33")
		bar.content_margin_top = 5
		bar.content_margin_bottom = 5
		bar.set_corner_radius_all(3)
		var fill: StyleBoxFlat = bar.duplicate()
		fill.bg_color = Hud.INK
		s.add_theme_stylebox_override("slider", bar)
		s.add_theme_stylebox_override("grabber_area", fill)
		s.add_theme_stylebox_override("grabber_area_highlight", fill)
		hud.put(s, Rect2(284, y - 3, 150, 22), pause_ui)
		s.value_changed.connect(func(x):
			cfg[key] = x
			v.text = "%d%%" % int(round(x * 100))
			apply_cfg())
		s.drag_ended.connect(func(_c):
			play("coin1", -8)
			store_save())
		y += 28
	gfx_btn = hud.button("", func():
		cfg.gfx = (int(cfg.gfx) + 1) % 3
		cfg["gfx_own"] = true # your choice, watch_fps() leaves it alone from now on
		apply_cfg()
		store_save())
	hud.put(gfx_btn, Rect2(170, 206, 145, 24), pause_ui)
	full_btn = hud.button("", func():
		cfg.full = not cfg.full
		apply_cfg(true)
		store_save())
	hud.put(full_btn, Rect2(325, 206, 145, 24), pause_ui)
	vince_btn = hud.button("", func():
		cfg.vince = (int(cfg.vince) + 1) % 3
		apply_cfg()
		store_save())
	hud.put(vince_btn, Rect2(170, 234, 145, 24), pause_ui)
	calm_btn = hud.button("", func():
		cfg.calm = not cfg.calm
		apply_cfg()
		store_save())
	hud.put(calm_btn, Rect2(325, 234, 145, 24), pause_ui)
	hud.put(hud.button("Back", toggle_pause), Rect2(170, 262, 300, 24), pause_ui)
	menu_btn = hud.button("Main menu", func():
		await spin_end(menu_btn)
		keep_run()
		get_tree().reload_current_scene.call_deferred())
	hud.put(menu_btn, Rect2(170, 290, 300, 24), pause_ui)
	quit_btn = hud.button("Quit game", func():
		await spin_end(quit_btn)
		keep_run()
		get_tree().quit())
	hud.put(quit_btn, Rect2(170, 318, 300, 24), pause_ui)
	# the keys, so nobody has to look for a manual
	var ky := 88
	for o in [["WASD", "walk"], ["Mouse", "look"], ["Click", "use"], ["Space", "spin"], ["F", "upgrade"], ["Q", "pay Vince"], ["M", "next song"], ["Right click", "stand up"], ["Esc", "back"]]:
		var kl := hud.label(11, Hud.GOLD)
		kl.text = o[0]
		hud.put(kl, Rect2(512, ky, 56, 16), pause_ui)
		var kt := hud.label(11, Hud.FADED)
		kt.text = o[1]
		hud.put(kt, Rect2(572, ky, 66, 16), pause_ui)
		ky += 17
	var ver := hud.label(10, Hud.FADED)
	ver.text = "Last Call %s" % ProjectSettings.get_setting("application/config/version", "")
	hud.put(ver, Rect2(512, 326, 126, 14), pause_ui)
	pause_ui.hide()
	apply_cfg(true)

func apply_cfg(window := false) -> void:
	for i in 3:
		var v: float = cfg[["master", "sfx", "music"][i]]
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v * v, 0.00001)))
		AudioServer.set_bus_mute(i, v <= 0.0)
	player.sens = lerpf(0.0006, 0.0042, cfg.mouse)
	var q := int(cfg.gfx)
	env.ssao_enabled = q >= 1
	env.volumetric_fog_enabled = q >= 1
	env.glow_enabled = true
	get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	get_viewport().scaling_3d_scale = [0.75, 1.0, 1.0][q]
	RenderingServer.positional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][q])
	stains.quality(q)
	gfx_btn.text = "Graphics: " + ["low", "medium", "high"][q]
	vince_btn.text = "Vince talks: " + ["if you ask", "a little", "a lot"][int(cfg.vince)]
	calm_btn.text = "Shake, flash: " + ("off" if cfg.calm else "on")
	full_btn.text = "Full screen: " + ("on" if cfg.full else "off")
	if window and not auto:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if cfg.full else DisplayServer.WINDOW_MODE_MAXIMIZED)

## If the game runs badly at the start, it lowers the graphics by itself.
func watch_fps(dt: float) -> void:
	if fps_n >= 2 or auto or cfg.get("gfx_own", false) or pause_ui.visible or not DisplayServer.window_is_focused():
		return
	fps_wait -= dt
	if fps_wait > 0:
		return
	fps_t += dt
	fps_f += 1
	if fps_t > 5.0:
		var mean := fps_f / fps_t # the mean of 5 seconds, not one number from one bad moment
		var goal_ := minf(60.0, DisplayServer.screen_get_refresh_rate() if DisplayServer.screen_get_refresh_rate() > 0.0 else 60.0)
		fps_t = 0.0
		fps_f = 0
		fps_n += 1
		if mean < goal_ * 0.8 and int(cfg.gfx) > 0:
			cfg.gfx = int(cfg.gfx) - 1
			apply_cfg()
			store_save()
			fps_wait = 2.0
			hud.note("Graphics: %s, so the game runs well." % ["low", "medium", "high"][int(cfg.gfx)], 4.0)

## A spin that turns counts, also when you leave. So the button waits for it (never longer than 20 seconds).
func spin_end(b: Button) -> void:
	var was := b.text
	var stop := t + 20.0
	while in_run and busy and not picking and (view == "spin" or rou.spinning) and t < stop:
		b.text = "After this spin..."
		await get_tree().process_frame
	b.text = was

func toggle_pause() -> void:
	pause_ui.visible = not pause_ui.visible
	menu_col.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED if pause_ui.visible else Control.FOCUS_BEHAVIOR_INHERITED
	if pause_ui.visible:
		pause_ui.move_to_front()
		hud.fade_in(pause_ui)
	menu_btn.visible = in_run
	quit_btn.position.y = 318 if in_run else 290
	if not in_run and not panels.visible and view == "title":
		title_ui.visible = not pause_ui.visible

# ---------------------------------------------------------------- flow

func set_view(v: String, time := 0.55) -> void:
	view = v
	if cam_tw:
		cam_tw.kill()
	if v == "walk":
		walk_from = cam.global_transform
		walk_fov = cam.fov
		walk_t = 0.0 if time > 0 else 1.0
		cam_tw = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		cam_tw.tween_property(self, "walk_t", 1.0, maxf(time, 0.01))
		return
	var d: Array = views[v]
	var tr := Transform3D(Basis.IDENTITY, d[0]).looking_at(d[1])
	if time <= 0:
		cam.transform = tr
		cam.fov = d[2]
		return
	cam_tw = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	cam_tw.tween_property(cam, "position", d[0], time)
	cam_tw.tween_property(cam, "quaternion", tr.basis.get_rotation_quaternion(), time)
	cam_tw.tween_property(cam, "fov", d[2], time)

## Only the camera goes there, everything else stays as it is.
func glance(v: String, time: float) -> void:
	var d: Array = views[v]
	var q := Transform3D(Basis.IDENTITY, d[0]).looking_at(d[1]).basis.get_rotation_quaternion()
	if cam_tw:
		cam_tw.kill()
	cam_tw = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam_tw.tween_property(cam, "position", d[0], time)
	cam_tw.tween_property(cam, "quaternion", q, time)
	cam_tw.tween_property(cam, "fov", d[2], time)

func sit_down() -> void:
	if busy or picking or not in_run or view != "walk":
		return
	play("creak", -12)
	hud.bark_t = 0.0 # how to walk and tonight's news: read before you sit down
	hud.card_t = minf(hud.card_t, 0.6)
	set_view("machine")

func sit_roulette() -> void:
	if busy or picking or not in_run or view != "walk":
		return
	play("creak", -12)
	set_view("roulette", 0.8)
	rou.sit()

func sit_cards() -> void:
	if busy or picking or not in_run or view != "walk":
		return
	play("creak", -12)
	set_view("blackjack", 0.8)
	bj.sit()

## A run that never touches the real save. The panel gives you money, nights, cards and so on.
func start_test() -> void:
	test.on = true
	await start_run()
	hud.note("Test mode. Nothing is saved.  F1: panel", 5.0)

func stand_up() -> void:
	if busy or g.reading or not view in SEATS: # her card comes first
		return
	leave_seat()
	play("creak", -14, 1.1)

func leave_seat() -> void:
	fast = false
	if view == "roulette":
		rou.leave()
		player.place(Casino.WHEEL_AT + Vector3(-0.86, 0.02, 0), -PI / 2)
	elif view == "blackjack":
		bj.leave()
		player.place(Casino.TABLE_AT + Vector3(0.1, 0.02, 1.40), 0.05)
	elif view == "seer":
		player.place(Casino.SEER_AT + Vector3(1.38, 0.02, 0), PI / 2)
	else:
		player.place(Vector3(0, 0.02, 0.35 + DEEP), 0.0)
	set_view("walk")

func to_vince() -> void:
	if view == "roulette":
		rou.leave()
	elif view == "blackjack":
		bj.leave()
	player.place(BAR_SPOT, -PI / 2)
	player.face(VINCE_AT, 0.01)
	set_view("walk", 0.7)

func vince(text: String) -> void:
	await hud.say("VINCE", text)

func bark(text: String, who := "VINCE") -> void:
	hud.bark(text, who)
	if who == "VINCE":
		squeak()

## Small talk nobody asked for. Rare on purpose, and off if the player wants.
func chat(text: String, chance := 1.0) -> void:
	if int(cfg.vince) == 0 or g.asleep or hud.bark_t > 0.0 or randf() > chance * (1.0 if int(cfg.vince) == 2 else 0.5) or t < chat_wait:
		return
	chat_wait = t + (12.0 if int(cfg.vince) == 2 else 40.0)
	bark(text)

func save_run() -> void:
	if auto or test.on or run_over:
		return
	var chips := rou.total() if not busy else 0.0 # chips that wait on the table are still your money
	g.cash += chips
	put_file(RUN, func(f): f.store_var({ "v": 23, "g": g.dump(), "cheese": run_cheese, "night": { "nephew": nephew_caught, "knocks": knocks } }))
	g.cash -= chips
	unsaved = false

## Before the game closes, and after every spin.
func keep_run() -> void:
	if in_run and g.bj_live(): # cards on the table when the game closes: you stand
		g.bj_finish()
	if in_run and not picking and (not busy or end_now()):
		save_run()

var rolling := -2 # drums that turn and are not counted yet: -1 = all, 0..4 = one, -2 = none
var true_cash := -1.0 # your real money while the display still counts up
var unsaved := false # a spin, a ball or a double is decided, but the file does not know it yet

## The window closes in the middle of a spin: the spin still counts, good or bad.
func end_now() -> bool:
	if rolling > -2:
		g.settle(rolling)
		rolling = -2
	elif true_cash >= 0.0:
		g.cash = true_cash
	elif not rou.owed.is_empty():
		g.ball_pay(rou.owed)
		rou.owed = {}
	elif g.bj_live():
		g.bj_finish()
	elif not unsaved:
		return false
	return true

func drop_run() -> void:
	if auto or test.on:
		return
	for p in [RUN, RUN + ".old", RUN + ".new"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

## The saved run, or null. Half a file, a strange file: the one before it.
func read_run():
	for p in [RUN, RUN + ".old"]:
		if FileAccess.file_exists(p):
			var f := FileAccess.open(p, FileAccess.READ)
			var d = f.get_var() if f else null
			if d is Dictionary and d.get("g") is Dictionary and d.g.get("night", 0) > 0:
				return d
	return null

func continue_run() -> void:
	var d = read_run()
	if not d is Dictionary:
		drop_run()
		title_refresh()
		return
	title_ui.hide()
	run_over = false
	hud.held = 0.0
	g = Rules.new()
	g.rng.randomize()
	g.restore(d.g)
	run_cheese = int(d.get("cheese", 0))
	hud.g = g
	hud.shown_cash = g.cash
	in_run = true
	reset_night_things()
	var done: Dictionary = d.get("night", {}) # what you did in the bar tonight stays done
	nephew_caught = done.get("nephew", false)
	knocks = int(done.get("knocks", 0))
	for c in Rules.COLS: # the pictures of your last spin, one smoke may still save them
		for row in 3:
			reels[c].set_sym(row, g.grid[c][row])
	refresh()
	hud.stats.show()
	player.place(BAR_SPOT, -PI / 2)
	set_view("walk", 1.2)
	await wait(1.2)
	if g.gift:
		await pick_trinket()
		next_night(g.ledger[-1] if g.ledger.size() > 0 else {})
		return
	if g.reading:
		await fade(1.0, 0.3)
		await read_fate()
		return
	hud.night_card("Night %d" % g.night, [["Debt: %s" % Hud.money(g.debt), Hud.CREAM]])
	busy = false

func reset_night_things() -> void:
	bell_rang = g.spins <= 2
	doom = false
	for d in darts:
		d.queue_free()
	darts.clear()
	nephew_caught = false
	till_rang = false
	hall.teller.reset()
	clear_lines() # yesterday's win does not shine today
	tray.empty()

## Piano with drums, bass, cello, accordion or guitar. Dark, not sleepy. One song at a time, never two.
const SONGS := {
	"p_tango": "Tango de Manzana", "p_spy": "Spy Groove", "p_cards": "Five Card Shuffle",
	"p_danse": "Danse of Questionable Tuning", "p_cumbia": "No Frills Cumbia", "p_unity": "Unity",
}
## These come first when it looks bad for you.
const TENSE := ["p_unity", "p_danse", "p_spy", "p_cumbia"]
const MUSIC_DB := -9.0
const GAP := Vector2(30.0, 70.0) # seconds of quiet between two songs. The room gets a little louder meanwhile
var radio_tw: Tween

## 0 = you are in the pub, 1 = in the casino hall.
func hall_k() -> float:
	return clampf(-1.1 - cam.global_position.z, 0.0, 1.0)

func radio(dt: float) -> void:
	rain.volume_db = lerpf(rain.volume_db, rain_db(cam.global_position), minf(1.0, dt * 2.5))
	var hk := hall_k()
	var up := 0.0 if music.playing else 5.0
	var k := minf(1.0, dt * 1.5)
	crowd.volume_db = lerpf(crowd.volume_db, lerpf(-20.0, -36.0, hk) + up, k)
	hall_bed.volume_db = lerpf(hall_bed.volume_db, lerpf(-40.0, -21.0, hk) + up, k)
	var rr: AudioEffectReverb = AudioServer.get_bus_effect(4, 0)
	rr.room_size = lerpf(0.30, 0.55, hk)
	rr.damping = lerpf(0.70, 0.55, hk)
	rr.wet = lerpf(0.05, 0.10, hk)
	if music.playing:
		return
	radio_gap -= dt
	if radio_gap <= 0.0:
		next_song()

## The rain is loud at the two big windows, weak at the bar and almost gone in the casino hall.
func rain_db(at: Vector3) -> float:
	if at.z < -1.6:
		return lerpf(-28.0, -34.0, clampf((-1.6 - at.z) / 5.0, 0.0, 1.0))
	var d := minf(absf(at.x + 1.96), absf(6.12 - at.z))
	return lerpf(-14.0, -22.0, clampf(d / 5.0, 0.0, 1.0))

func in_trouble() -> bool:
	return in_run and (g.night >= 6 or g.debt > 0 and g.spins <= 3 and g.cash < g.debt * 0.5)

## The tango opens the evening, then all songs come in a random order and none comes back before the others are done.
func next_song() -> void:
	if radio_list.is_empty():
		radio_list = SONGS.keys()
		radio_list.shuffle()
		if radio_now == "" and not heard:
			heard = true
			radio_list.erase("p_tango")
			radio_list.push_front("p_tango")
	var i := 0
	if radio_list[0] == radio_now and radio_list.size() > 1:
		i = 1
	if radio_now != "" and in_trouble():
		for k in radio_list.size():
			if radio_list[k] in TENSE and radio_list[k] != radio_now:
				i = k
				break
	radio_now = radio_list.pop_at(i)
	radio_gap = randf_range(GAP.x, GAP.y)
	if radio_tw:
		radio_tw.kill()
	radio_tw = create_tween()
	if music.playing:
		radio_tw.tween_property(music, "volume_db", -60.0, 0.35)
	radio_tw.tween_callback(func():
		music.stop()
		music.stream = load("res://assets/sfx/%s.ogg" % radio_now)
		music.volume_db = -40.0
		music.play())
	radio_tw.tween_property(music, "volume_db", MUSIC_DB, 1.8).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

func use_radio() -> void:
	play("click", -6, 0.8)
	next_song()
	if hovered != juke_hot:
		hud.note("Song: %s" % SONGS[radio_now], 3.0)

func start_run() -> void:
	drop_run()
	run_over = false
	hud.held = 0.0
	drop_bottle()
	win_run = 0
	title_ui.hide()
	g = Rules.new()
	g.rng.randomize()
	g.setup(mini(int(save.asc), 4), save.perks, save.kit)
	hud.g = g
	hud.shown_cash = g.cash
	run_cheese = 0
	tried_smoke_hint = false
	if save.keep != "":
		g.trinkets.append(save.keep if not g.has(save.keep) else g.best_of(1))
		save.keep = ""
		if g.has("can") or g.has("pot"): # an item for the still that you kept from the last game is of use at once
			g.uncovered.append("still")
		store_save()
	in_run = true
	knocks = 0
	nephew_caught = false
	new_sym = -1
	late_told = false
	for ic in pay_icons:
		ic.scale = Vector3.ONE
	rou.hist.clear()
	rou.info.text = ""
	rou.last.clear()
	g.start_night()
	reset_night_things()
	save_run()
	refresh()
	hud.stats.show()
	player.place(BAR_SPOT, -PI / 2)
	player.face(VINCE_AT, 0.01)
	coming_in = true # the mouse must not turn the head on the way, or you end up looking past Vince
	set_view("walk", 1.3 if auto else 2.6)
	while walk_t < 1.0:
		await get_tree().process_frame
	coming_in = false
	save["best_start"] = int(save.best)
	var lv := mini(int(save.asc), 4)
	if lv == 0 and int(save.best) == 0 and not save.owner:
		await vince("You owe me %s. The machine is in the back. Win. Then pay me." % Hud.money(g.debt))
	else:
		# never the same hello two times in a row
		var hi := (int(save.get("hello", randi() % 8)) + 1 + randi() % (Lines.HELLO.size() - 1)) % Lines.HELLO.size()
		save["hello"] = hi
		store_save()
		await vince(Lines.HELLO[hi] if not save.owner or randf() < 0.5 else "Hello, boss. You still owe me %s." % Hud.money(g.debt))
	if xmas:
		g.cigs += 1
	if int(save.best) == 0: # the way to the casino, so nobody looks for it
		player.face(Vector3(-0.1, 1.5, -1.5), 1.1)
	night_news()
	led_t = "PULL ME"
	hud.bark_hint("WASD: walk     Mouse: look     Click: use")
	busy = false

## Everything new tonight on one card. Nobody has to click through it.
func night_news() -> void:
	new_sym = Rules.FROM.find(g.night) if g.night > 1 else -1
	for ic in pay_icons:
		ic.scale = Vector3.ONE
	var rows := [["Debt: %s" % Hud.money(g.debt), Hud.CREAM]]
	if g.night == 1 and int(save.asc) == 0 and not save.owner:
		rows.append(["3 in a row from the left = win", Hud.CREAM])
		rows.append(["3 rats steal your money", Hud.CREAM])
	if xmas and g.night == 1:
		rows.append(["Merry Christmas. +1 smoke", Hud.CREAM])
	if g.night == 1 and g.asc > 0:
		rows.append(["%d / 5 keys. Harder now:" % mini(int(save.asc), 5), Hud.GOLD])
		for j in range(1, g.asc + 1):
			rows.append([Rules.LEVELS[j], Hud.CREAM])
	if g.event != "":
		rows.append(["Your card: %s" % Rules.FATES[g.event][0].capitalize(), Hud.GOLD])
		rows.append([Rules.FATES[g.event][1], Hud.CREAM])
	var shut: bool = g.event == "justice"
	var new_ := { 2: [["New: ROULETTE", shut], ["THE SMUGGLER is in the pub", false]], 3: [["New: BLACKJACK", shut], ["THE LENDER is in the hall", false]],
		4: [["New: MOONSHINE", false], ["The tables take double", shut], ["THE GAMBLER is in the hall", false]], 6: [["New: bet all you have at roulette", shut]] }
	for x in new_.get(g.night, []):
		if not x[1]:
			rows.append([x[0], Hud.GOLD])
	if new_sym >= 0:
		rows.append([{ Rules.HAT: "New: WILD fits every line", Rules.DUCK: "New: 3 DUCKS = free spin", Rules.WATCH: "New: WATCH = bigger win", Rules.CUP: "New: CROWN pays the most" }[new_sym], Color("8fd0ff")])
	hud.night_card("Night %d" % g.night, rows)

## The lights go out, the book of the night is read, then the fortune teller lays three cards.
func next_night(book := {}) -> void:
	busy = true
	var left := g.cash
	g.start_night()
	tarp_moving = false
	save_run()
	if not book.is_empty():
		hud.stats.hide()
		await fade(1.0, 0.45)
		await read_book(book, left)
	reset_night_things()
	refresh()
	hud.shown_cash = g.cash
	if g.reading:
		if book.is_empty():
			await fade(1.0, 0.2)
		await read_fate()
		return
	hud.stats.show()
	if not book.is_empty():
		player.place(BAR_SPOT, -PI / 2)
		player.face(VINCE_AT, 0.01)
		fade(0.0, 0.7)
	night_news()
	busy = false

## You stand in front of her. One of three open cards is the rule of the night, and the night begins right there, in the casino.
func read_fate() -> void:
	busy = true
	hud.stats.show()
	set_view("seer", 0.0)
	fade(0.0, 0.7)
	hall.teller.show_deal(g.fates)
	var id: String = await hall.teller.chosen
	refresh()
	hud.bump()
	player.place(Casino.SEER_AT + Vector3(1.38, 0.02, 0), PI / 2)
	set_view("walk", 0.8)
	player.face(Vector3(0.0, 1.45, -0.88 + DEEP), 1.0)
	goal("fortune")
	night_news()
	busy = false

func fade(to: float, secs: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(v): post.set_shader_parameter("dark", v), 1.0 - to, to, secs * (0.3 if auto else 1.0))
	await tw.finished

## What the night was worth, line by line, and what comes next.
func read_book(b: Dictionary, left: float) -> void:
	var rows := [["You won", "+" + Hud.money(b.won), Hud.CREAM]]
	if b.stolen > 0:
		rows.append(["Rats took", "-" + Hud.money(b.stolen), Hud.RED])
	if b.paid:
		rows.append(["Paid to Vince", "-" + Hud.money(b.owed), Hud.CREAM])
	else:
		rows.append(["Vince took", "everything", Hud.RED])
		if b.get("took", "") != "":
			rows.append(["and your", Rules.TRINKETS[b.took][0].to_lower(), Hud.RED])
	if b.get("bet", 0) != 0:
		rows.append(["Vince's bet", "won, +%d spins" % Rules.PLEDGE_SPINS if b.bet > 0 else "lost, half is gone", Hud.CREAM if b.bet > 0 else Hud.RED])
	rows.append(["In your pocket", Hud.money(left), Hud.CREAM])
	rows.append(["Tonight you owe", Hud.money(g.debt), Hud.GOLD])
	await hud.read_book("Night %d" % b.night, rows, "PAID" if b.paid else "ONE TIME", auto)

func pull_sheet(sheet: Node3D, look: Vector3, off: Vector3) -> void:
	sheet.visible = true
	player.face(look, 0.8)
	await wait(0.9)
	play("whoosh", -6)
	var home := sheet.transform
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(sheet, "position", home.origin + off, 1.1)
	tw.tween_property(sheet, "rotation", Vector3(-0.9, 0.3, 0.4), 1.1)
	tw.tween_property(sheet, "scale", Vector3(0.7, 0.25, 0.5), 1.1)
	await tw.finished
	sheet.visible = false
	sheet.transform = home

func pull_still() -> void:
	if busy or tarp_moving:
		return
	if g.night < Rules.STILL_NIGHT:
		await_guard("Opens on night %d." % Rules.STILL_NIGHT)
		return
	busy = true
	tarp_moving = true
	await pull_sheet(tarp, STILL_AT, Vector3(0.6, 1.7, -0.5))
	tarp_moving = false
	g.uncovered.append("still")
	save_run()
	refresh()
	hud.note("It makes moonshine. Read the card over the small table.", 8.0)
	busy = false

## What a table says before you sit down.
func table_tip(wheel: bool) -> String:
	if g.event == "justice":
		return "Closed tonight. You took JUSTICE."
	if wheel and g.roulette_open() or not wheel and g.cards_open():
		var n: int = g.balls if wheel else g.hands
		var s := "%d %s left.  Up to %s" % [n, "spins" if wheel else "hands", Hud.money(g.table_max() if wheel else g.bj_max())]
		return s + ("\nFirst win with %s: +%d spins" % [Hud.money(g.chip(1) if wheel else g.bj_chip(1)), Rules.TABLE_SPINS] if not g.first_win.has("roulette" if wheel else "cards") else "")
	var from := 2 if wheel else 3
	return "Click: pull the sheet off" if g.night >= from else "Opens on night %d" % from

func pull_table() -> void:
	if busy or tarp_moving or g.event == "justice":
		return
	if g.night < 2:
		await_guard("Opens on night 2.")
		return
	busy = true
	tarp_moving = true
	await pull_sheet(rou.cover, Casino.WHEEL_AT + Vector3(0, 0.8, 0), Vector3(0.0, 1.5, 0.3))
	tarp_moving = false
	g.uncovered.append("table")
	save_run()
	refresh()
	hud.note("Roulette: %d spins a night. The first win with %s brings +%d spins on the machine." % [g.balls, Hud.money(g.chip(1)), Rules.TABLE_SPINS], 7.0)
	busy = false

## The bottle, the chips and the deck are not there to poke through the sheet.
func set_table(on: bool) -> void:
	for n in hall.on_table + bj.deck:
		n.visible = on

func pull_cards() -> void:
	if busy or tarp_moving or g.event == "justice":
		return
	if g.night < 3:
		await_guard("Opens on night 3.")
		return
	busy = true
	tarp_moving = true
	set_table(true)
	await pull_sheet(bj.cover, Casino.TABLE_AT + Vector3(0, 0.8, 0), Vector3(1.3, 1.0, 0.3))
	tarp_moving = false
	g.uncovered.append("cards")
	save_run()
	refresh()
	hud.note("Blackjack: %d hands a night. The dealer stops at 17." % g.hands, 7.0)
	busy = false

func wait(s: float) -> void:
	await get_tree().create_timer(s * (0.5 if auto else (0.45 if fast else 1.0))).timeout

func pull() -> void:
	if busy or not in_run:
		return
	if view != "machine":
		if hovered == sit:
			sit_down()
		return
	if g.spins <= 0:
		play("click", -4, 0.7)
		led_t = "NO SPINS"
		return
	busy = true
	stuck_t = 0.0
	clear_lines()
	play("lever", -7)
	var tw := create_tween()
	fast = Input.is_physical_key_pressed(KEY_SPACE) and held > 0.35
	var down := 0.06 if fast else 0.17
	tw.tween_property(lever, "rotation:x", 1.35, down).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): shake = 0.35)
	tw.tween_property(lever, "rotation:x", 0.0, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	set_view("spin", 0.9)
	last_told = false
	g.spin()
	rolling = -1
	unsaved = true
	led_t = "..."
	bulb_mode = 1
	# the drums let go when the lever hits the bottom, one after another
	await wait(down)
	drums_on()
	# The pictures are known before the drums turn. A drum that decides something big gets a longer way
	# and brakes slowly, so you can follow the last pictures. All drums after it wait for it.
	var more := 0
	var hot_reel := 9
	for c in Rules.COLS:
		var hot_ := g.tease(c)
		if hot_:
			more += 4 if fast else 13
			hot_reel = mini(hot_reel, c)
		reels[c].start(g.grid[c], ((7 + c * 3) if fast else (9 + c * 5)) + more, 40.0 if fast else 36.0, c * (0.0 if fast else 0.03), (4.5 if fast else 2.8) if hot_ else Reel.BRAKE)
	for c in Rules.COLS:
		if c == hot_reel:
			heart.play()
			bulb_mode = 2
		if reels[c].spinning:
			await reels[c].landed
			stop_fx(c)
	heart.stop()
	spin_snd.stop()
	await wait(0.04 if fast else 0.10)
	await resolve(-1)
	keep_run()

## The noise of the drums starts at another place every time, or you hear the same second again and again.
func drums_on() -> void:
	spin_snd.pitch_scale = randf_range(0.95, 1.05)
	spin_snd.play(randf() * 3.0)

## Every reel stops a little higher than the one before, the last one is the heaviest.
func stop_fx(c := 2) -> void:
	if c == 4:
		play("stop_last", -6)
	else:
		play("stop", -8, 0.94 + c * 0.04)
	shake = maxf(shake, 0.25)

func clear_lines() -> void:
	win_seq += 1
	for l in line_marks:
		for b in l:
			b.visible = false
	for c in cells:
		for q in c:
			q.visible = false
	for c in shades:
		for q in c:
			q.visible = false
	for p in pops:
		p.text = ""

## Everything that did not win goes dark, so you see at once what did.
func shade_losers(lines: Array) -> void:
	var hit := {}
	for l in lines:
		for c in l[0]:
			hit[Vector2i(c[0], c[1])] = true
	for c in Rules.COLS:
		for row in 3:
			shades[c][row].visible = not hit.has(Vector2i(c, row))

## One picture was in the way. It blinks if you have a smoke to change it.
func near_flash() -> void:
	var c := g.near_cell()
	if c.is_empty() or g.cigs <= 0 or cfg.calm:
		return
	var q: MeshInstance3D = cells[c[0]][c[1]]
	var seq := win_seq
	q.material_override.albedo_color = Color("ff9a3a")
	for i in 3:
		q.visible = true
		await get_tree().create_timer(0.28).timeout
		if seq != win_seq:
			return
		q.visible = false
		await get_tree().create_timer(0.16).timeout
		if seq != win_seq:
			return

## Lamps, signs and people join in.
func party(secs: float, crowd := "") -> void:
	party_t = maxf(party_t, secs)
	if crowd != "":
		play(crowd, -7 if crowd == "cheer" else -9)
	people.cheer(cam.global_position - Vector3(0, 0.1, 0), crowd != "")
	duck(-9.0, secs)

## The music steps back for a moment.
var duck_tw: Tween
func duck(db: float, secs: float) -> void:
	if duck_tw:
		duck_tw.kill()
	duck_tw = create_tween()
	duck_tw.tween_method(func(v): AudioServer.set_bus_volume_db(3, v), AudioServer.get_bus_volume_db(3), db, 0.15)
	duck_tw.tween_interval(secs)
	duck_tw.tween_method(func(v): AudioServer.set_bus_volume_db(3, v), db, 0.0, 1.4)

## Two spins to go. The bell rings and the lamps blink, like in any pub.
func last_call() -> void:
	bell_rang = true
	play("bell", -12)
	led_t = "LAST CALL"
	idle_t = t + 3.0
	duck(-12.0, 1.6)
	var n := "%d spin%s left" % [g.spins, "" if g.spins == 1 else "s"]
	hud.note("Last call!  %s." % n if g.cash >= g.debt else "Last call!  %s. You need %s more." % [n, Hud.money(g.debt - g.cash)], 5.0)
	if cfg.calm:
		return
	var tw := create_tween()
	for i in 2:
		tw.tween_property(self, "lamp_dip", 0.25, 0.12)
		tw.tween_property(self, "lamp_dip", 1.0, 0.45)
		tw.tween_interval(0.25)

## A click or Space while the game shows what you got: everything goes on faster.
var showing := false
func hurry() -> bool:
	if not showing:
		return false
	fast = true
	count_skip = true
	return true

func resolve(col: int) -> void:
	var was_fast := fast
	showing = true
	await show_result(col)
	showing = false
	fast = was_fast

func show_result(col: int) -> void:
	var before := g.cash
	var best0: float = g.stats.best
	tray.tidy()
	var res := g.settle(col)
	var after := g.cash
	rolling = -2
	true_cash = after
	if res.total > 0:
		g.cash = before
		var n := 0
		shade_losers(res.lines)
		for l in res.lines:
			await show_line(l, n)
			n += 1
		g.cash = after
		# combos roll over the display, one after another, faster and higher
		var cn := 0
		for c in res.combos:
			led_t = c[0]
			play("coin9", -12 + minf(cn, 4) * 1.5, 0.9 + cn * 0.14)
			shake = minf(0.8, 0.2 + 0.12 * cn)
			await wait(0.34)
			led_t = Hud.times(c[1]).to_upper()
			play("coin4", -6, 1.0 + cn * 0.14)
			await wait(0.34)
			cn += 1
		win_run += 1
		var size: float = res.total / maxf(1.0, g.debt_for(g.night))
		# later the debts are so big that only your own record counts
		var record: bool = g.night > 1 and best0 > 0.0 and res.total > best0 and (size >= 0.15 or g.night > 5)
		# the first debt is tiny, half of it is not a big win yet
		var big: bool = size >= (1.0 if g.night == 1 else 0.5) or res.jackpot > 0.0 or record
		var huge: bool = size >= (3.0 if g.night == 1 else 1.5) or res.jackpot > 0.0
		if res.jackpot > 0.0:
			await jackpot_show(res.jackpot)
		if big:
			pop(5, "HUGE WIN" if huge else ("NEW BEST" if record else "BIG WIN"), Vector3(0, WINDOW_Y + 0.185, 0.09), Color("ffd24a") if huge else Color("ffe9b0"), 1.5 if huge else 1.15)
			play("win_low", 3 if res.jackpot > 0.0 else (1 if huge else -3))
			party(4.0 if huge else 1.8, "cheer" if huge else ("clap" if size >= 1.0 or record else ""))
		g.cash = before
		if big: # first the pictures, then the money: look down where the coins come out
			await wait(0.70)
			paying = true
			glance("payout", 0.45)
			await wait(0.15)
			play("payout", 4 if res.jackpot > 0.0 else (2 if huge else 0)) # the coins are heard while they fall, not after
			if huge:
				play("coins", 0, 1.05)
				get_tree().create_timer(0.9).timeout.connect(func(): play("payout", 0 if res.jackpot > 0.0 else -3, 0.94))
		await count_up(res.total, clampf(0.35 + size * 1.6, 0.35, 2.6 if huge else 1.9))
		g.cash = after
		hud.bump()
		if g.limited:
			hud.note("Max win tonight: %s." % Hud.money(g.limit()))
		if big:
			play("coin9", -9, 1.35)
			chat(Lines.BIG[randi() % Lines.BIG.size()].replace("%d", str(g.night)))
			shake = 0.8
			flash(0.8)
			await wait(0.6 if not count_skip else 0.2)
		else:
			await wait(0.12)
		if res.stolen > 0:
			await show_thieves(res)
	elif res.stolen > 0:
		win_run = 0
		await show_thieves(res)
	elif res.has("rats_held"):
		win_run = 0
		await show_line([res.rat_line, Rules.RAT, 0.0], 0)
		led_t = "+%s" % Hud.money(res.extra) if res.extra > 0 else "NO THEFT"
		hud.note(res.rats_held, 3.5)
		await wait(0.4)
	elif res.extra > 0:
		led_t = "+%s" % Hud.money(res.extra)
		play("coin1", -9)
		await wait(0.2)
	else:
		win_run = 0
		led_t = "SO CLOSE" if g.near_big() else ["NOTHING", "AGAIN", "NOPE"][randi() % 3]
		if g.limited:
			led_t = "MAX"
			hud.note("Max win tonight: %s." % Hud.money(g.limit()))
		elif res.get("old", false):
			led_t = "PAID"
			hud.note("This line is already paid. Only a better line pays more.", 4.0)
		else:
			near_flash() # shows which drum a smoke would help, that is a hint and not a drama
		await wait(0.1)
	true_cash = -1.0
	if res.bet:
		bet_win()
	if res.has("idea"):
		play("click", -4, 1.4)
		hud.note("Light Bulb: free spin.")
	if res.get("duck_stop", false):
		hud.note("The ducks are tired. No more free spins tonight.", 3.5)
	if res.spins > 0:
		if res.bet:
			await wait(0.25)
		play("coin9", -10, 1.2)
		pop(4, "+%d SPIN%s" % [res.spins, "" if res.spins == 1 else "S"], Vector3(0, 0.0, 0.09), Color("8fd0ff"), 0.8)
		await wait(0.7)
	if res.has("again"):
		var c2: int = res.again
		hud.note("Old Glasses: reel %d again." % (c2 + 1))
		await wait(0.8)
		clear_lines()
		g.free_reel(c2)
		rolling = c2
		reels[c2].start(g.grid[c2], 24, 30.0)
		await reels[c2].landed
		stop_fx()
		await wait(0.15)
		await show_result(c2)
		return
	bulb_mode = 0
	idle_t = t + 2.2
	refresh()
	paying = false
	set_view("machine", 0.6)
	if res.stolen > 0:
		hud.note("Rats took %s." % Hud.money(res.stolen))
		chat(Lines.CUT[randi() % Lines.CUT.size()], 0.6)
	elif res.total == 0 and g.near_miss() >= 0 and not tried_smoke_hint and not auto:
		tried_smoke_hint = true
		hud.note("So close! Click a reel: 1 smoke, spin it again.", 7.0)
	if g.spins in [1, 2] and g.debt > 0 and not bell_rang and not g.passed:
		last_call()
	if g.spins == 0 and not last_told and not g.passed:
		last_told = true
		led_t = "CLOSED"
		if g.debt <= 0:
			hud.note("No spins left.  Q: go home", 6.0)
		elif g.cash >= g.debt:
			hud.note("No spins left.  Q: pay", 6.0)
		else:
			hud.note("No spins left. " + short_text(), 9.0)
	busy = false

## The money ticks up on the display and coins fall. Bigger wins tick longer and higher.
## Space or a click jumps to the end.
func count_up(total: float, secs: float) -> void:
	bulb_mode = 3
	counting = true
	count_skip = false
	tray.pour(int(lerpf(85.0, 210.0, clampf((secs - 0.8) / 1.8, 0.0, 1.0))) if paying else 2 + int(16.0 * secs), secs * (0.45 if fast else 1.0))
	var start := g.cash
	var dur := secs * (0.45 if fast else 1.0) * (0.3 if auto else 1.0)
	var e := 0.0
	var tick := 0.0
	var loud := clampf((secs - 0.35) / 1.5, 0.0, 1.0) # a small win ticks slowly and quietly
	while e < dur and not count_skip:
		var dt := get_process_delta_time()
		e += dt
		tick -= dt
		var k := minf(1.0, e / dur)
		k = 1.0 - pow(1.0 - k, 2.0)
		led_t = Hud.money(total * k)
		g.cash = start + total * k
		if tick <= 0.0:
			tick = lerpf(0.11, 0.062, loud)
			play("coin1", lerpf(-15.0, -11.0, loud), 0.9 + k * 0.7 + minf(0.4, win_run * 0.05))
		await get_tree().process_frame
	counting = false
	led_t = Hud.money(total)

func flash(v: float) -> void:
	if cfg.calm:
		return
	create_tween().tween_method(func(x): post.set_shader_parameter("flash", x), v, 0.0, 0.7)

func jackpot_show(v: float) -> void:
	for i in 6:
		led_t = "JACKPOT" if i % 2 == 0 else Hud.money(v)
		play("register", -9 + i * 1.2, 0.9 + i * 0.08)
		bulb_mode = 2 + i % 2
		shake = 0.6
		await wait(0.24)

## The red button. The last win goes on a coin flip.
func double_up() -> void:
	if busy or view != "machine":
		return
	if not g.can_double():
		await_guard("Win something first." if g.last_win <= 0.0 else "Not this one.")
		return
	busy = true
	clear_lines()
	press_anim("dbl")
	bulb_mode = 2
	var gap := 0.06
	for i in 11:
		led_t = ["DOUBLE", "NOTHING"][i % 2]
		play("stop", -14, 1.0 + (i % 2) * 0.25)
		await wait(gap)
		gap *= 1.17
	var had := g.last_win
	var won := g.double_up()
	unsaved = true
	led_t = "DOUBLE" if won else "NOTHING"
	doubles_row = doubles_row + 1 if won else 0
	if doubles_row >= 3: goal("double")
	if won:
		var after := g.cash
		true_cash = after
		g.cash -= had
		play("coins", -8)
		await count_up(had * 2.0, 0.6)
		g.cash = after
		true_cash = -1.0
		shake = 0.5
	else:
		play("squeak2", -10, 0.6)
		win_run = 0
		await wait(0.5)
	hud.bump()
	bulb_mode = 0
	idle_t = t + 2.5
	refresh()
	busy = false
	keep_run()

## Lights one winning line: lamps, line, frames and its price.
## The rats take their share. Their line turns red.
func show_thieves(res: Dictionary) -> void:
	await show_line([res.rat_line, Rules.RAT, -res.stolen], 0)
	led_t = "-%s" % Hud.money(res.stolen)
	play("squeak2", -9, 0.8)
	for i in 4: # your coins roll away
		get_tree().create_timer(0.12 + i * 0.09).timeout.connect(func(): play("coin1", -15 - i * 2, 1.25 - i * 0.15))
	shake = 0.8
	await wait(0.9)

func show_line(l: Array, n: int) -> void:
	var cs: Array = l[0]
	var li := 0
	for i in g.line_count():
		if cs.all(func(c): return Rules.LINES[i][c[0]] == c[1]) and not line_marks[i][0].visible:
			li = i
			break
	var col: Color = LINE_COL[li] if l[2] > 0 else (Color("ff3a2a") if l[2] < 0 else Color("cfc09f"))
	var secs := 0.26 if cs.size() < 4 else (0.42 if cs.size() == 4 else 0.75)
	var tw := create_tween().set_parallel()
	for c in cs.size() - 1:
		var b: MeshInstance3D = line_marks[li][cs[c][0]]
		b.material_override.albedo_color = col
		b.material_override.emission = col
		get_tree().create_timer(c * 0.04).timeout.connect(func(): b.visible = true)
	play("coin4" if l[2] > 0 else "knock", -7, 1.0 + minf(n, 8) * 0.10)
	for i in cs.size():
		var q: MeshInstance3D = cells[cs[i][0]][cs[i][1]]
		q.material_override.albedo_color = col
		q.visible = true
		q.scale = Vector3.ONE * 1.25
		tw.tween_property(q, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(i * 0.05)
		if cs.size() >= 4:
			get_tree().create_timer(i * 0.07).timeout.connect(func(): play("coin9", -17, 0.9 + i * 0.14))
	var last: Array = cs[-1]
	if l[2] != 0:
		pop(n % 5, ("+%s" if l[2] > 0 else "-%s") % Hud.money(absf(l[2])), Vector3((last[0] - 2) * CW, WINDOW_Y + (1 - last[1]) * 0.095, 0.05), col.lightened(0.35), 0.62 if cs.size() < 5 else 0.95)
	led_t = "%d X %s" % [cs.size(), Rules.NAMES[l[1]]]
	if cs.size() == 5 and l[2] > 0: goal("five")
	if cs.size() == 5:
		shake = maxf(shake, 0.5)
	await wait(secs if n < 6 else 0.14)

func pop(i: int, txt: String, at: Vector3, col: Color, size: float) -> void:
	var p: Label3D = pops[i]
	var seq := win_seq
	p.text = txt
	p.modulate = col
	p.position = machine_root.position + FACE * at
	p.scale = Vector3.ONE * 0.2
	if pop_tw.has(i):
		pop_tw[i].kill()
	var tw := create_tween()
	pop_tw[i] = tw
	tw.tween_property(p, "scale", Vector3.ONE * size, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "position:y", p.position.y + 0.03, 1.4)
	tw.tween_callback(func(): if seq == win_seq: p.text = "")

## The table gives you spins: the reason to come here.
func spins_show(n: int) -> void:
	play("coin9", -6, 1.1)
	hud.stamp("+%d SPINS" % n, Hud.GOLD)
	last_told = false

## The Gambler pays. He never thought you could do it.
func bet_win() -> void:
	save.cheese = int(save.cheese) + 2
	run_cheese += 2
	store_save()
	hud.bump()
	play("coin9", -9, 1.3)
	hud.note("You won the bet!  +%s, +2 cheese" % Hud.money(g.wager.n * 3), 5.0)

## You are short and the machine is empty: say what still helps, the tables first.
func short_text() -> String:
	var need := g.debt - g.cash
	var s := "You need %s more. " % Hud.money(need)
	if g.passed:
		return s + "You are too drunk to play."
	if not g.tables_left():
		return s + "A beer is one more spin."
	if g.roulette_open() and g.balls > 0 and need <= g.cash and need <= g.table_max():
		return s + "One red pays it."
	return s + "The tables are still open."

func smoke(c: int) -> void:
	if busy or not g.spun_once or g.cigs <= 0:
		return
	if g.passed or (g.drunk + 1 >= g.blackout_at() and g.free_smokes <= 0):
		if await_guard("You would pass out."):
			return
	busy = true
	clear_lines()
	play("lighter", -2)
	# a real one out of the pack: the filter is towards you, the fire is far
	var c3 := Node3D.new()
	cam.add_child(c3)
	var pack: Node3D = load("res://assets/models/cigarette_pack.glb").instantiate()
	var one: MeshInstance3D = pack.find_child("cigarette_pack_cigarette", true, false)
	one.get_parent().remove_child(one)
	one.owner = null
	pack.free()
	c3.add_child(one)
	one.transform = Transform3D(Basis.IDENTITY, -one.get_aabb().get_center())
	one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var em := cyl(Vector3(0, -0.0388, 0), 0.0036, 0.0025, glow(Color(1, 0.30, 0.06), 1.6), c3)
	em.name = "ember"
	c3.rotation = Vector3(1.15, 0.35, 0)
	c3.position = Vector3(0.18, -0.30, -0.26)
	me.carry(c3, Vector3(0, 0.004, 0), Vector3(-0.72, 0.66, -0.20), Vector3(-0.10, -0.25, 0.95), "pinch", 0.112)
	await wait(0.35)
	play("sizzle", -10)
	play("inhale", -10)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(c3, "position", Vector3(0.035, -0.052, -0.215), 0.55)
	await wait(0.7)
	var puff := smoke_fx(Vector3.ZERO, 14, 0.12, 0.3, 0.15)
	puff.one_shot = true
	puff.preprocess = 0
	puff.lifetime = 2.0
	puff.explosiveness = 0.7
	puff.reparent(cam)
	puff.position = Vector3(0, -0.08, -0.3)
	var tw2 := create_tween()
	tw2.tween_property(c3, "position", Vector3(0.18, -0.30, -0.26), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw2.tween_callback(func():
		me.let_go()
		c3.queue_free())
	get_tree().create_timer(3.0).timeout.connect(puff.queue_free)
	g.smoke_reel(c)
	rolling = c
	unsaved = true
	if g.drunk >= g.blackout_at() - 3:
		play("cough", -6)
	drums_on()
	bulb_mode = 1
	reels[c].start(g.grid[c], 24, 26.0)
	await reels[c].landed
	spin_snd.stop()
	stop_fx()
	await wait(0.15)
	await resolve(c)
	keep_run()

func await_guard(msg: String) -> bool:
	hud.tip("NO", msg)
	guard_until = t + 1.6
	play("click", -4, 0.6)
	return true

func feed() -> void:
	if busy or picking or not in_run:
		return
	if g.cash < g.feed_cost():
		await_guard("You need %s." % Hud.money(g.feed_cost()))
		return
	busy = true
	var id := g.feed_id(g.fed)
	g.feed()
	for i in 5:
		play("coin1", -8, 1.0 + i * 0.12)
		await wait(0.07)
	play("swallow1", -6, 0.6)
	shake = 0.35
	bulb_mode = 3
	led_t = "MMM"
	await wait(0.45)
	led_t = Rules.FEED_TEXT[id][0]
	hud.note(Rules.FEED_TEXT[id][1], 4.0)
	play("payout", -12, 1.3)
	await wait(0.8)
	bulb_mode = 0
	idle_t = t + 2.0
	save_run()
	refresh()
	busy = false

func good_desc(k: String) -> String:
	if k == "lime" and g.lime_used:
		return "Only one a night."
	var d: String = GOODS[k][1]
	if k == "beer" and g.has("goblet"):
		d = "+2 spins.  Glass +1"
	if k in ["beer", "vodka"] and g.drunk + (1 if k == "beer" else 2) >= g.blackout_at():
		d += "   YOU WILL PASS OUT"
	return d

func buy(k: String) -> void:
	if busy:
		return
	if not g.can_buy(k):
		await_guard("You passed out. Pay Vince." if g.passed else ("Your next win is full: x%d. Use it first." % int(Rules.MAX_MULT) if k == "vodka" and g.next_full() else ("Not enough money." if g.cash < g.price(k) else "Only one a night.")))
		return
	busy = true
	play("register", -12)
	hud.spent(g.price(k))
	hud.note("+ %s" % GOODS[k][0].to_lower(), 2.2)
	g.buy(k)
	save_run()
	if k in ["beer", "vodka", "lime"]:
		await gulp(goods[k], k != "lime")
	else:
		play("cards", -4)
	refresh()
	respawn(goods[k])
	chat(Lines.BUY[k][randi() % Lines.BUY[k].size()], 0.35)
	busy = false

func respawn(n: Node3D) -> void:
	var y := BAR_Y
	n.visible = true
	n.position.y = y + 0.14
	n.scale = Vector3.ONE * 0.6
	var tw := create_tween().set_parallel()
	tw.tween_property(n, "position:y", y, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func gulp(node: Node3D, liquid := true) -> void:
	outline(null)
	var c: Node3D = node.duplicate()
	if c.has_node("shade"):
		c.get_node("shade").free()
	cam.add_child(c)
	if goods.values().has(node):
		node.visible = false # it is in your hand now
	c.rotation = Vector3.ZERO
	c.scale = Vector3.ONE * 0.8
	c.position = Vector3(0.12, -0.42, -0.42)
	c.rotation = Vector3(-0.25, 0, -0.2)
	if liquid:
		play("glass", -8)
	me.carry(c, Vector3(0, 0.055 if liquid else 0.02, 0), Vector3(-0.62, 0.12, -0.78), Vector3(-0.80, 0.0, 0.60), "glass" if liquid else "pinch", 0.115 if liquid else 0.15)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(c, "position", Vector3(0, -0.17, -0.27), 0.45)
	tw.parallel().tween_property(c, "rotation", Vector3(0.25, 0, 0), 0.45)
	tw.tween_property(c, "rotation:x", 1.25, 0.75)
	tw.parallel().tween_property(c, "position", Vector3(0, -0.12, -0.23), 0.75)
	tw.parallel().tween_callback(func(): play("swallow%d" % (randi() % 3 + 1), -5)).set_delay(0.2)
	tw.parallel().tween_callback(func(): play("swallow%d" % (randi() % 3 + 1), -5)).set_delay(0.5)
	tw.tween_property(c, "position", Vector3(0.12, -0.55, -0.35), 0.4)
	tw.parallel().tween_property(c, "rotation", Vector3(0, 0, -0.3), 0.4)
	await tw.finished
	me.let_go()
	c.queue_free()

func wake() -> void:
	woke = true
	busy = true
	to_vince()
	await blackout()
	busy = false
	pay()

## The glass is full: the night is over. You go down, come round at the bar and settle with Vince.
func blackout() -> void:
	goal("drunk")
	play("fall", -2)
	var tw := create_tween()
	tw.tween_method(func(v): post.set_shader_parameter("dark", v), 0.0, 1.0, 0.5)
	await tw.finished
	await wait(0.7)
	await hud.say("...", Lines.BLACKOUT[randi() % Lines.BLACKOUT.size()])
	var tw2 := create_tween()
	tw2.tween_method(func(v): post.set_shader_parameter("dark", v), 1.0, 0.0, 0.8)
	refresh()

## You carry one bottle in your hand and use it on things in the bar.
func take_bottle() -> void:
	if busy or picking:
		return
	if carry:
		drop_bottle()
		play("glass", -10)
		refresh()
		return
	if g.bottles.is_empty():
		return
	play("glass", -8)
	carry = prop("bottles:B13", Vector3(0.17, -0.34, -0.42), 0.9, 20, cam)
	carry.rotation = Vector3(0.1, 0.4, -0.12)
	refresh()

func drop_bottle() -> void:
	if carry:
		carry.queue_free()
		carry = null

## What the bottle does to the thing you look at. Empty = nothing.
func bottle_on(h) -> String:
	if h == null:
		return ""
	if h == sit: return "pour"
	if h == vince_hot and not g.asleep: return "vince"
	return ""

func bottle_tip(what: String) -> Array:
	match what:
		"pour": return ["POUR IT IN", "5 lucky spins: more wins"]
		"vince": return ["GIVE IT TO VINCE", "He sleeps. His rats do not steal"]
	return ["", ""]

func use_bottle(what: String) -> void:
	if busy or carry == null or g.bottles.is_empty():
		return
	if what == "drink" and g.passed:
		await_guard("You passed out. Pay Vince.")
		return
	if what == "drink" and g.next_full():
		await_guard("Your next win is full: x%d. Use it first." % int(Rules.MAX_MULT))
		return
	if what == "drink" and g.drunk + 4 >= g.blackout_at() and not g.has("medkit"):
		await_guard("You would pass out.")
		return
	busy = true
	goal("shine")
	var b := carry
	carry = null
	match what:
		"drink":
			var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			play("pop", -4)
			tw.tween_property(b, "position", Vector3(0.0, -0.16, -0.26), 0.4)
			tw.parallel().tween_property(b, "rotation", Vector3(1.9, 0, 0), 0.6)
			for i in 3:
				tw.tween_callback(func(): play("swallow%d" % (i + 1), -5))
				tw.tween_interval(0.28)
			tw.tween_property(b, "position", Vector3(0.2, -0.6, -0.3), 0.35)
			await tw.finished
			b.queue_free()
			var out := g.drink_bottle()
			refresh()
			if not out:
				hud.note("Next win +3x. It works on the machine and at the tables.")
		"pour", "vince":
			var tw2 := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			play("pop", -4)
			tw2.tween_property(b, "position", Vector3(0.05, -0.05, -0.5), 0.35)
			tw2.parallel().tween_property(b, "rotation", Vector3(-1.9, 0, 0.3), 0.45)
			tw2.tween_callback(func(): play("slosh", -5))
			tw2.tween_interval(0.7)
			await tw2.finished
			b.queue_free()
			if what == "pour":
				g.pour_bottle()
				shake = 0.5
				hud.note("5 lucky spins: the same pictures come more often.", 5.0)
			else:
				g.serve_vince()
				play("swallow1", -5, 1.3)
				hud.note("Good night, Vince. No stealing tonight.", 5.0)
	save_run()
	refresh()
	busy = false

func skip_cash() -> float:
	return maxf(4, floorf(g.debt_for(g.night) * 0.1))

func reroll() -> void:
	if busy or picking:
		return
	if not g.reroll():
		await_guard("You need %s." % Hud.money(g.reroll_price()))
		return
	play("cards", -4)
	play("lever", -12, 1.4)
	save_run()
	refresh()

func buy_stock(id: String) -> void:
	if busy or picking:
		return
	if g.trinkets.size() >= g.slots():
		await_guard(no_room())
		return
	var cost := g.item_price(id)
	var had := g.combos()
	if not g.buy_item(id):
		await_guard("You need %s." % Hud.money(g.item_price(id)))
		return
	found(id)
	hud.spent(cost)
	play("register", -8)
	play("chips", -6)
	hud.bump()
	hud.note("+ %s.  Items %s.  It is by the machine." % [Rules.TRINKETS[id][0].to_lower(), room()])
	save_run()
	refresh()
	new_combo(had)

## Two items found each other. Say what they do together.
func new_combo(had: Array) -> void:
	for c in g.combos():
		if had.has(c):
			continue
		var d: Array = Rules.COMBOS[c]
		play("coin9", -5, 1.1)
		play("payout", -12, 1.2)
		party(1.6)
		flash(0.35)
		hud.stamp("COMBO", Hud.GOLD)
		hud.note("%s:  %s" % [d[0].capitalize(), d[3]], 6.0)

## How many items you have and may have. "3 / 5"
func room() -> String:
	return "%d / %d" % [g.trinkets.size(), g.slots()]

func no_room() -> String:
	return "You have %s items. Sell one first:\nthey are by the machine, click one there." % room()

func sell_own(id: String) -> void:
	if busy or picking and g.trinkets.size() < g.slots():
		return
	busy = true
	var r := await hud.ask(Rules.TRINKETS[id][0], "%s\nSell for %s?" % [Rules.TRINKETS[id][1], Hud.money(g.sell_price(id))], ["KEEP", "SELL"])
	if r == 1:
		g.sell_item(id)
		play("register", -10, 1.1)
		hud.bump()
		save_run()
	refresh()
	busy = false

func thing_text(id: String, with_combo := true) -> String:
	var s := two_lines(Rules.TRINKETS[id][1])
	var fin := g.finishes(id)
	if with_combo and fin.size() > 0:
		s += "\n" + two_lines("With %s:  %s" % [Rules.TRINKETS[Rules.COMBOS[fin[0]][2] if Rules.COMBOS[fin[0]][1] == id else Rules.COMBOS[fin[0]][1]][0].to_lower(), Rules.COMBOS[fin[0]][3]])
	if with_combo:
		s += "\nYou have %s items%s" % [room(), "" if g.trinkets.size() < g.slots() else ". Sell one first"]
	return s

## In chalk: the limits of the house.
func board_text() -> String:
	if not in_run:
		return "\nCASINO\nin the back"
	if g.event == "justice":
		return "\nThe tables\nare closed\ntonight"
	var a := []
	a.append("Roulette  %s" % Hud.money(g.table_max()) if g.night >= 2 or g.kit == "gambler" else "Roulette: night 2")
	a.append("Cards  %s" % Hud.money(g.bj_max()) if g.night >= 3 else "Cards: night 3")
	a.append("")
	a.append("First win:\n+%d spins" % Rules.TABLE_SPINS)
	return "\n".join(a)

func talk() -> void:
	if picking:
		picked.emit("")
		return
	if busy:
		return
	busy = true
	to_vince()
	if g.asleep:
		hud.note("Vince sleeps.")
		busy = false
		return
	var now := Time.get_time_dict_from_system()
	if not late_told and now.hour < 6:
		late_told = true
		await vince("It is %02d:%02d. Go to sleep. But pay first." % [now.hour, now.minute])
		busy = false
		return
	# first something about you, then the old stories
	for s in Lines.about(g):
		var key: String = s.left(18)
		if not said.has(key):
			said[key] = true
			await vince(s)
			busy = false
			return
	# he remembers what he told you, even when you start the game again tomorrow
	var told: Array = save.get("told", [])
	var fresh := range(Lines.TALK.size()).filter(func(i): return not told.has(float(i)) and not told.has(i))
	if fresh.is_empty():
		told = told.slice(-5)
		fresh = range(Lines.TALK.size()).filter(func(i): return not told.has(float(i)) and not told.has(i))
	var pick: int = fresh[randi() % fresh.size()]
	told.append(pick)
	save["told"] = told
	store_save()
	await vince(Lines.TALK[pick])
	busy = false

func pay_desc() -> String:
	if g.debt <= 0:
		return "Paid." + ("  +%s for %d spins left" % [Hud.money(g.tip()), g.spins] if g.spins > 0 else "")
	if g.cash >= g.debt:
		return "You have enough"
	return "You can pay a part now. Rats cannot steal it from here."

## Your last chance: straight to a table that is still open.
func quick_table() -> void:
	busy = true
	var wheel: bool = g.roulette_open() and g.balls > 0
	if wheel:
		player.place(Casino.WHEEL_AT + Vector3(-0.95, 0.02, 0), -PI / 2)
	else:
		player.place(Casino.TABLE_AT + Vector3(0.1, 0.02, 1.4), 0.05)
	set_view("walk", 0.9)
	await wait(0.9)
	busy = false
	if wheel:
		sit_roulette()
	else:
		sit_cards()

## [Q] walks you to the till from anywhere.
func quick_till() -> void:
	if busy or picking or g.reading or not in_run or view == "title":
		return
	busy = true
	if view == "roulette":
		rou.leave()
	elif view == "blackjack":
		bj.leave()
	player.place(TILL_SPOT, -PI / 2)
	player.face(TILL_AT, 0.01)
	set_view("walk", 0.7)
	await wait(0.7)
	busy = false
	pay()

func pay() -> void:
	if busy or picking:
		return
	busy = true
	hud.held = 0.0 # you walked away from the slot, so the money is counted now
	var last := ""
	if view == "walk":
		player.face(TILL_AT, 0.35)
	if g.debt > 0 and g.spins <= 0 and g.cash < g.debt and g.perk("mercy") > 0 and not g.mercy_used and not g.passed:
		g.mercy_used = true
		g.spins += 3
		await vince("No money? 3 more spins. Tell nobody.")
		busy = false
		return
	if g.debt > 0:
		var broke := g.spins <= 0 and g.cash < g.debt
		var opts := ["NOT NOW"]
		if broke:
			if g.tables_left():
				opts.append("TO THE TABLE")
			if g.can_beg():
				opts.append("ASK FOR A DEAL")
			opts.append("GIVE UP")
		elif g.cash >= g.debt:
			opts.append("PAY %s" % Hud.money(g.debt))
		elif g.cash > 1:
			opts.append("PAY HALF")
			opts.append("PAY ALL YOU HAVE")
		var txt := "Pay %s?" % Hud.money(g.debt)
		if broke:
			txt = short_text() + " Or sell an item."
			if g.deals == 0 and g.night < Rules.LAST_NIGHT and g.cash < floorf(g.debt * 0.5):
				txt += " With %s Vince would make a deal." % Hud.money(floorf(g.debt * 0.5))
		elif g.cash < g.debt:
			txt = "You can pay a part now. Rats cannot steal it from here." if g.cash > 1 else "You have nothing to pay with yet."
		var r := await hud.ask("PAY", txt, opts)
		if r <= 0 or r >= opts.size():
			busy = false
			return
		if broke:
			if opts[r] == "TO THE TABLE":
				busy = false
				quick_table()
			elif opts[r] == "ASK FOR A DEAL":
				await deal()
			else:
				await lose()
			return
		await pay_show(g.debt if g.cash >= g.debt else (g.cash if r == 2 else floorf(g.cash / 2.0)))
		refresh()
		if g.debt > 0:
			hud.note("%s left to pay." % Hud.money(g.debt))
			busy = false
			return
		last = paid_line()
	if g.spins > 0:
		var o2 := ["PLAY", "GO HOME"]
		if g.can_pledge():
			o2.insert(1, "VINCE'S BET")
		var ask_ := "Play on, or go home for +%s?"
		if g.pledge > 0: # his bet is on: say what happens at the door
			ask_ = "You can show him the money. Go home for +%s?" if g.cash >= g.pledge else "For Vince's bet you still need " + Hud.money(g.pledge - g.cash) + ". Go home for +%s?"
		var r2 := await hud.ask("PAY", ("%s%d spin%s left. Tomorrow you owe %s. " + ask_) % ["\"%s\"\n" % last if last != "" else "Paid. ", g.spins, "" if g.spins == 1 else "s", Hud.money(g.debt_for(g.night + 1)), Hud.money(g.tip())], o2)
		if o2[r2] == "VINCE'S BET":
			var goal_ := g.pledge_target()
			if await hud.ask("VINCE", "Show me %s when you go home. Then you get +%d spins tomorrow. If not, I take half of your money." % [Hud.money(goal_), Rules.PLEDGE_SPINS], ["NO", "BET"]) == 1:
				g.pledge = goal_
				play("stamp", -6)
				hud.stamp("DEAL", Hud.GOLD)
				save_run()
			busy = false
			return
		if o2[r2] == "PLAY":
			busy = false
			return
	elif last != "":
		bark(last)
		await wait(1.5)
	await night_over()

## Your money goes over the bar coin by coin, and the debt melts while you watch.
func pay_show(amount: float) -> void:
	var cash0 := g.cash
	var debt0 := g.debt
	g.pay(amount)
	var cash1 := g.cash
	var debt1 := g.debt
	open_drawer()
	me.grab(func(): return cam.global_transform * Vector3(0.13, -0.27, -0.24), func(): return Limb.hand(cam.global_basis * Vector3(-0.12, 0.25, -1.0), cam.global_basis * Vector3(-0.25, 1.0, 0.25)), "rest", 1.3, "R", 12.0)
	var n := clampi(int(10.0 * (debt0 - debt1) / maxf(1.0, debt0)) + 3, 4, 13)
	for i in n:
		throw_coin(i)
		var k := (i + 1.0) / n
		g.cash = lerpf(cash0, cash1, k)
		g.debt = lerpf(debt0, debt1, k)
		await wait(lerpf(0.13, 0.06, k))
	g.cash = cash1
	g.debt = debt1
	await wait(0.32)
	play("register", -7)
	hud.bump()
	if g.debt <= 0:
		await wait(0.12)
		play("stamp", -4)
		shake = maxf(shake, 0.4)
		hud.stamp("PAID", Color("a9c777"))
		rat_talk = 0.5
		await wait(0.9)
	else:
		await wait(0.3)

func throw_coin(i: int) -> void:
	var c := MeshInstance3D.new()
	c.mesh = coins.mesh
	add_child(c)
	var a := cam.global_transform * Vector3(0.10, -0.19, -0.40) # out of your palm
	var b := TILL_AT + Vector3(-0.22 + randf() * 0.1, -0.15, randf_range(-0.06, 0.10))
	var spin := Vector3(randf_range(6, 14), randf_range(-8, 8), 0)
	var tw := create_tween()
	tw.tween_method(func(k: float):
		c.position = a.lerp(b, k) + Vector3.UP * sin(k * PI) * 0.22
		c.rotation = spin * k, 0.0, 1.0, 0.34)
	tw.tween_callback(func():
		play("coin1", -11, 0.9 + i * 0.05)
		c.queue_free())

## He looks at how you paid.
func paid_line() -> String:
	if g.asleep or int(cfg.vince) == 0:
		return ""
	var owed: float = maxf(1.0, g.opened.get("owed", g.debt_for(g.night)))
	var pool: Array = Lines.PAID
	if g.cash < owed * 0.1:
		pool = Lines.PAID_CLOSE
	elif g.spins >= 5:
		pool = Lines.PAID_EARLY
	elif g.cash > owed * 2.0:
		pool = Lines.PAID_RICH
	return pool[randi() % pool.size()]

## Once a game: no money, but you leave with your legs.
func deal() -> void:
	to_vince()
	var best := g.dearest()
	var r := await hud.ask("VINCE", "One time. I take your money%s, and I hit you a little. Glass +%d. Tomorrow you owe %d%% more. No free item." % ["" if best == "" else ", your %s" % Rules.TRINKETS[best][0].to_lower(), Rules.DEAL_GLASS, int(Rules.DEAL_HIKE * 100)], ["NO", "DEAL"])
	if r == 0:
		busy = false
		return
	var took := g.beg()
	play("chips", -4, 0.8)
	await wait(0.5)
	play("knock", -1, 0.7)
	shake = 1.0
	flash(0.5)
	hud.bump()
	refresh()
	await wait(0.6)
	await vince(Lines.DEAL[randi() % Lines.DEAL.size()])
	var book := g.close_book(false)
	book["took"] = took
	drop_bottle()
	g.end_night()
	save_run()
	next_night(book)

func open_drawer() -> void:
	if drawer == null:
		return
	if drawer_tw:
		drawer_tw.kill()
	drawer_tw = create_tween().set_trans(Tween.TRANS_SINE)
	drawer_tw.tween_property(drawer, "position:z", drawer_z + 0.2, 0.35).set_ease(Tween.EASE_OUT)
	drawer_tw.tween_interval(0.7)
	drawer_tw.tween_property(drawer, "position:z", drawer_z, 0.45).set_ease(Tween.EASE_IN_OUT)

func night_over() -> void:
	to_vince()
	if g.paid_night != g.night:
		g.paid_night = g.night
		var show := g.pledge_end()
		g.cash += g.tip()
		g.spins = 0 # they are paid, so nobody plays them again after Continue
		g.close_book(true)["bet"] = show
		if show != 0:
			await pledge_scene(show > 0)
		run_cheese += g.night
		save.cheese = int(save.cheese) + g.night
		save.best = maxi(int(save.best), g.night)
		store_save()
		save_run()
	goal("night1")
	if g.night >= 8: goal("night8")
	if g.night >= 12: goal("night12")
	if g.night >= Rules.LAST_NIGHT:
		await wait(0.6)
		if not g.deed_done:
			g.deed_done = true
			await win_deed()
			save_run()
			var r := await hud.ask("YOU WON A KEY", "The key is yours. Leave for good, or stay? The debt gets much bigger.", ["LEAVE FOR GOOD", "STAY"], -1)
			if r == 0:
				await walk_out()
				return
		else:
			var r3 := await hud.ask("NIGHT %d DONE" % g.night, "Paid. Tomorrow: %s." % Hud.money(g.debt_for(g.night + 1)), ["LEAVE FOR GOOD", "STAY"], -1)
			if r3 == 0:
				await walk_out()
				return
		to_vince() # you stood under your keys, the free items are on the bar
	drop_bottle()
	g.end_night()
	g.gift = true
	g.gifts = g.offers()
	save_run()
	await pick_trinket()
	next_night(g.ledger[-1] if g.ledger.size() > 0 else {})

## You empty your pockets on the bar, and he counts.
func pledge_scene(won: bool) -> void:
	play("chips", -4, 0.9)
	await wait(0.6)
	if won:
		play("payout", -2)
		hud.stamp("+%d SPINS" % Rules.PLEDGE_SPINS, Color("a9c777"))
	else:
		play("register", -6, 0.8)
		hud.stamp("HALF", Hud.RED)
		shake = 0.6
	hud.bump()
	await vince(Lines.PLEDGE_WON[randi() % Lines.PLEDGE_WON.size()] if won else Lines.PLEDGE_LOST[randi() % Lines.PLEDGE_LOST.size()])

func two_lines(t: String) -> String:
	if t.length() < 44:
		return t
	var i := t.rfind(" ", 44)
	return t.left(i) + "\n" + t.substr(i + 1)

func found(id: String) -> void:
	if not save.seen.has(id):
		save.seen.append(id)
		store_save()

func pick_trinket() -> void:
	picking = true
	refresh()
	for s in bar_signs:
		s.get_parent().visible = s.get_meta("gift")
	for k in goods:
		goods[k].visible = false
		price_tags[k].get_parent().visible = false
		goods_hots[k].area.collision_layer = 0 # they must not stand in front of the free items
	var z := 0.62
	base = bar_base
	gift_root = Node3D.new()
	add_child(gift_root)
	gift_l = omni(Vector3(-1.45, 1.62, 0.12), Color(1.0, 0.80, 0.45), 0.0, 1.7)
	var of := g.gifts
	var gap: float = { 4: 0.36, 5: 0.30 }.get(of.size(), 0.5)
	for o in of:
		var n := stand(prop(PROP[o][0], Vector3(-1.835, 1.06, z), PROP[o][1] * 1.25, 70), 0.33)
		n.reparent(gift_root)
		offer_nodes.append(n)
		offer_nodes.append(gift_card(o, z, gap - 0.03))
		var h := hot(n, Vector3(-1.80, 1.17, z), Vector3(0.3, 0.32, 0.36), "walk", func(): return "TAKE: %s" % Rules.TRINKETS[o][0], func(): return thing_text(o), func():
			if g.trinkets.size() >= g.slots():
				await_guard(no_room())
			else:
				picked.emit(o))
		h["offer"] = true
		h["tint"] = rare(o)
		offer_hots.append(h)
		respawn2(n)
		z -= gap
	base = Transform3D.IDENTITY
	picking = true
	busy = false
	player.face(bar_base * Vector3(-1.76, 1.10, 0.12), 0.8)
	hud.bark_hint("Night paid! Take 1 item. Or click Vince: %s." % Hud.money(skip_cash()))
	var id: String = await picked
	busy = true
	picking = false
	hovered = null
	if id == "":
		g.cash += skip_cash()
		hud.bump()
	else:
		var had := g.combos()
		g.gain(id)
		found(id)
		new_combo(had)
	if hud.bark_l.text.begins_with("Night paid"): # but a new combo may stay
		hud.bark_t = 0.0
	play("chips", -3)
	for h in offer_hots:
		hots.erase(h)
		h.area.queue_free()
	offer_hots.clear()
	for n in offer_nodes:
		n.queue_free()
	offer_nodes.clear()
	outline(null)
	gift_root.queue_free()
	gift_root = null
	gift_l.queue_free()
	gift_l = null
	for s in bar_signs:
		s.get_parent().visible = not s.get_meta("gift")
	for k in goods:
		goods[k].visible = true
		price_tags[k].get_parent().visible = true
		goods_hots[k].area.collision_layer = 1
		respawn(goods[k])
	refresh()

func respawn2(n: Node3D) -> void:
	var s := n.scale
	n.scale = s * 0.1
	create_tween().tween_property(n, "scale", s, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func win_deed() -> void:
	save.wins = int(save.wins) + 1
	var bonus := 10 + 5 * mini(int(save.asc), 4)
	run_cheese += bonus
	save.cheese = int(save.cheese) + bonus
	var first := int(save.asc) < Rules.PIECES
	if first:
		save.asc = int(save.asc) + 1
	store_save()
	save_run()
	goal("key")
	if int(save.asc) >= Rules.PIECES: goal("owner")
	show_deed(true)
	player.place(Vector3(0.05, 0.02, 0.5), 0.6)
	set_view("walk", 0.7)
	player.face(Vector3(-0.98, 2.80, -1.38), 0.8)
	await wait(1.6)
	if first and int(save.asc) >= Rules.PIECES:
		save.owner = true
		store_save()
		await vince("Five keys. So. The bar is yours. The machine too. And the smell.")
		await vince("You know how I got this bar? I owed money to the man before me. He was a badger.")
		await vince("Now you stand behind the bar. Give me a beer. I will pay you later.")

func walk_out() -> void:
	drop_run()
	run_over = true
	await finish("THE BAR IS YOURS" if save.owner else "YOU WON", "Night %d.  %s.  %d / 5 keys." % [g.night, Hud.money(g.cash), mini(int(save.asc), 5)], "", true)

func show_deed(pop_last := false) -> void:
	for i in deed.size():
		deed[i].visible = i < int(save.asc)
	var k := int(save.asc) - 1
	if pop_last and k >= 0 and k < deed.size():
		play("payout", 2)
		play("win_low", 0)
		var s: Vector3 = deed[k].scale
		deed[k].scale = s * 2.4
		create_tween().tween_property(deed[k], "scale", s, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func lose() -> void:
	save.best = maxi(int(save.best), g.night - 1)
	doom = true
	var tipline := lose_tip()
	g.close_book(false)
	play("bell", -9, 0.8)
	duck(-30.0, 6.0)
	to_vince()
	await wait(1.4)
	await vince(Lines.LOST[randi() % Lines.LOST.size()])
	drop_run()
	run_over = true
	if g.trinkets.size() > 0:
		var pick := g.trinkets.slice(-3)
		var opts := []
		for x in pick:
			opts.append(Rules.TRINKETS[x][0])
		hud.stats.hide()
		var cards := keep_cards(pick)
		save.keep = pick[-1] # closed the window here: you still keep one
		store_save()
		var r := await hud.ask("KEEP ONE", "One item stays with you for the next game. Which one?", opts, -1)
		cards.queue_free()
		save.keep = pick[r]
	store_save()
	await finish("YOU COULD NOT PAY", "Night %d.  Won %s.  Debt %s." % [g.night, Hud.money(g.total_won), Hud.money(maxf(0, g.debt - g.cash))], tipline)

## Picture, name and what it does, for every item you can keep. The whole card is a button.
func keep_cards(ids: Array) -> Control:
	var u := Control.new()
	u.size = Vector2(640, 360)
	u.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(u)
	var w := 192.0
	var x := 320.0 - (w * ids.size() + 10 * (ids.size() - 1)) / 2.0
	for i in 3:
		hud.paper(Rect2(x, 64, 640.0 - x * 2.0, 158), u)
	for i in ids.size():
		var id: String = ids[i]
		var r := Rect2(x + i * (w + 10), 68, w, 150)
		hud.card_button(r, u, func(): hud.chosen.emit(i))
		var pic := TextureRect.new()
		var a := AtlasTexture.new()
		a.atlas = Panels.TEX
		a.region = Panels.region(id)
		pic.texture = a
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.put(pic, Rect2(r.position + Vector2(w / 2 - 29, 4), Vector2(58, 58)), u)
		var y := 64.0
		for l in [["%d  %s" % [i + 1, Rules.TRINKETS[id][0]], 12, Hud.GOLD, hud.f40, 18], [Rules.TRINKETS[id][1], 13, Hud.INK, null, 36], ["Best with: " + Panels.partners(id), 11, Hud.FADED, null, 30]]:
			var t2 := hud.label(l[1], l[2], l[3])
			t2.text = l[0]
			t2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			hud.put(t2, Rect2(r.position + Vector2(8, y), Vector2(w - 16, l[4])), u, HORIZONTAL_ALIGNMENT_CENTER)
			y += l[4]
	return u

## The one thing that would have helped most.
func lose_tip() -> String:
	if g.passed:
		return "A full glass ends the night. A lime empties it a bit."
	if g.fed == 0:
		return "Press UPGRADE on the machine early. Every win gets bigger."
	if g.trinkets.size() < 2:
		return "Buy items at the bar early. They work on every spin."
	if g.tables_left():
		return "The tables were still open. One red can pay a whole night."
	if g.bottles.size() > 0:
		return "You had moonshine left. Drink it before a spin: next win +3x."
	if g.cigs >= 2:
		return "You had %d smokes left. Click a reel: 1 smoke spins it again." % g.cigs
	if g.combos().is_empty():
		return "Items work in pairs. Look for \"Best with\" in the menu."
	return "Pay a part early. Rats cannot steal it from the till."

func finish(a: String, b: String, tipline := "", won := false) -> void:
	save.top = maxf(float(save.get("top", 0.0)), g.stats.best)
	store_save()
	if won:
		play("cheer", -7)
		play("payout", 2)
		play("win_low", 1)
	else:
		play("fall", -6)
	duck(-14.0, 600.0) # the last page is quiet
	in_run = false
	drop_bottle()
	hud.stats.hide()
	var tw := create_tween()
	tw.tween_method(func(v): post.set_shader_parameter("dark", v), 0.0, 0.93, 0.7)
	await tw.finished
	var u := Control.new()
	u.size = Vector2(640, 360)
	u.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(u)
	hud.paper(Rect2(110, 40, 420, 286), u)
	var opened := []
	for j in range(int(save.get("best_start", save.best)) + 1, int(save.best) + 1):
		opened.append_array(Rules.opens(j).map(func(s): return s.to_lower()))
	var news := "New: " + ", ".join(opened.slice(0, 3)) + (" and %d more" % (opened.size() - 3) if opened.size() > 3 else "") if opened.size() > 0 else ""
	var y := 48
	for x in [[a, 24, Hud.INK, hud.title_font, 36], [b, 12, Hud.INK, null, 22]]:
		var l := hud.label(x[1], x[2], x[3])
		l.text = x[0]
		hud.put(l, Rect2(110, y, 420, x[4]), u, HORIZONTAL_ALIGNMENT_CENTER)
		y += x[4]
	# the last nights of this game: what you owed and how it ended
	for d in g.ledger.slice(-5):
		for x in [["Night %d" % d.night, 176, 70, Hud.FADED, HORIZONTAL_ALIGNMENT_LEFT], [Hud.money(d.owed), 250, 100, Hud.CREAM, HORIZONTAL_ALIGNMENT_RIGHT], ["paid" if d.paid else ("deal" if d.has("took") else "not paid"), 374, 90, Color("a9c777") if d.paid else Hud.RED, HORIZONTAL_ALIGNMENT_RIGHT]]:
			var l := hud.label(14, x[3], hud.hand)
			l.text = x[0]
			hud.put(l, Rect2(x[1], y, x[2], 17), u, x[4])
		y += 17
	y = maxi(y + 10, 158)
	for x in [["Best spin %s.   %d spins, %d drinks, %d smokes" % [Hud.money(g.stats.best), g.stats.spins, g.stats.drinks, g.stats.smokes], 12, Hud.FADED, 20], ["+%d cheese for upgrades" % run_cheese, 13, Hud.GOLD, 20], [news, 12, Hud.CREAM, 18 * ceili(news.length() / 62.0)], [tipline, 13, Hud.CREAM, 36]]:
		var l := hud.label(x[1], x[2])
		l.text = x[0]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hud.put(l, Rect2(130, y, 380, x[3]), u, HORIZONTAL_ALIGNMENT_CENTER)
		y += x[3]
	hud.put(hud.button("Play again", func(): hud.chosen.emit(1)), Rect2(150, mini(y + 8, 296), 165, 26), u)
	hud.put(hud.button("Menu", func(): hud.chosen.emit(0)), Rect2(325, mini(y + 8, 296), 165, 26), u)
	hud.fade_in(u)
	last_page = true
	var again: int = await hud.chosen
	last_page = false
	if test.on and again != 1: # a fresh start with the real save
		get_tree().reload_current_scene.call_deferred()
		return
	u.queue_free()
	g = Rules.new()
	hud.g = g
	refresh()
	post.set_shader_parameter("dark", 0.0)
	duck(0.0, 0.0)
	busy = true
	doom = false
	gloom = 0.0
	if again == 1:
		start_run()
		return
	set_view("title", 0.0)
	title_refresh()
	title_ui.show()

# ---------------------------------------------------------------- refresh and per-frame

func refresh() -> void:
	check_goals()
	if not tarp_moving:
		tarp.visible = not g.still_open()
		tarp.transform = tarp_home
		rou.cover.visible = not g.roulette_open()
		bj.cover.visible = not g.cards_open()
		set_table(g.cards_open())
	still_jug.visible = g.still_open()
	still_card.visible = g.still_open()
	for f in still_fx:
		f.emitting = g.still_open()
	for i in 10:
		var known: bool = Rules.FROM[i] <= g.night
		pay_icons[i].material_override = symmat[i] if known else locked_mat
		var ls: Array = pay_labels[i]
		if Rules.PAYING.has(i):
			for c in 3:
				var v: float = Rules.PAY[i] * Rules.RUN_X[3 + c]
				if i == Rules.LEMON and g.has("wedge") or i == Rules.BULL and g.has("lion"):
					v *= 2 if i == Rules.LEMON else 3
				ls[c].text = short(v * g.pay_scale() * pow(2.0, g.mod("over"))) if known else "?"
		else:
			ls[0].text = { Rules.HAT: "wild", Rules.DUCK: "3 = free spin", Rules.WATCH: "win +1x", Rules.RAT: "3 steal 30%" if not g.has("poison") else "3 pay you" }[i] if known else "later"
	lines_l.text = "%d lines" % g.line_count()
	fit_table()
	for k in price_tags:
		price_tags[k].text = Hud.money(g.price(k)) if not (k == "lime" and g.lime_used) else "gone"
		fit_card(price_tags[k])
		price_tags[k].modulate = Hud.GOLD if g.can_buy(k) else Hud.RED
	refresh_things()
	bar_signs[0].text = "YOUR ITEMS  %s:  they work every night" % room()
	slots_l.text = "YOUR ITEMS  %s" % room()
	slots_l.modulate = Hud.INK if g.trinkets.size() < g.slots() else Hud.GOLD
	for l in board_l:
		l.text = board_text()
	rou.rail()
	bj.rail()
	people.refresh()
	var bk := [g.bottles.map(func(b): return b[0] < 2), carry != null]
	if bk == bottle_key: # building twelve bottles again on every click was a visible stop
		return
	bottle_key = bk
	for n in bottle_nodes:
		n.queue_free()
	bottle_nodes.clear()
	for i in mini(12, g.bottles.size() - (1 if carry else 0)):
		base = still_base
		bottle_nodes.append(prop("bottles:B%d" % (13 if g.bottles[i][0] < 2 else 12), Vector3(2.08 + (i % 2) * 0.17, 0.48, -0.72 - (i / 2) * 0.13), 0.9, i * 47))
		base = Transform3D.IDENTITY

## The three things for sale stand on the bar, the things you own stand on the shelves by the machine.
func refresh_things() -> void:
	var sk := g.stock.duplicate()
	sk.append(picking or not in_run)
	if sk != stock_key:
		stock_key = sk
		for n in stock_nodes:
			n.queue_free()
		stock_nodes.clear()
		for h in stock_hots:
			hots.erase(h)
			h.area.queue_free()
		stock_hots.clear()
		if in_run and not picking:
			for i in g.stock.size():
				base = bar_base
				var id: String = g.stock[i]
				var z := 0.725 - i * 0.195
				var n := stand(prop(PROP[id][0], Vector3(-1.80, 1.06, z), PROP[id][1] * 0.8, 70), 0.20)
				stock_nodes.append(n)
				var tag := price_card(Rules.TRINKETS[id][0], z, rare(id))
				tag.set_meta("id", id)
				stock_nodes.append(tag.get_parent())
				stock_hots.append(hot(n, Vector3(-1.78, 1.17, z), Vector3(0.24, 0.28, 0.195), "walk", func(): return rare_word(id), func(): return thing_text(id), func(): buy_stock(id)))
				stock_hots[-1]["tint"] = rare(id)
				stock_hots[-1]["price"] = func(): return [g.item_price(id), g.cash >= g.item_price(id)]
				respawn2(n)
			base = Transform3D.IDENTITY
	for n in stock_nodes:
		if n.get_child_count() > 1 and n.get_child(1) is Label3D:
			var l: Label3D = n.get_child(1)
			var id: String = l.get_meta("id")
			l.text = Hud.money(g.item_price(id))
			fit_card(l)
			l.modulate = Hud.GOLD if g.cash >= g.item_price(id) else Hud.RED
	if own_key != g.trinkets:
		own_key = g.trinkets.duplicate()
		for n in trinket_nodes:
			n.queue_free()
		trinket_nodes.clear()
		for h in own_hots:
			hots.erase(h)
			h.area.queue_free()
		own_hots.clear()
		for i in mini(12, g.trinkets.size()):
			var id: String = g.trinkets[i]
			var side := -0.98 if i % 4 < 2 else 0.82
			var y: float = [1.36, 0.98, 1.74][(i / 4) % 3] + 0.008
			var at := Vector3(side + (-0.095 if i % 2 == 0 else 0.095), y, -1.21 + DEEP)
			var n := stand(prop(PROP[id][0], at, PROP[id][1] * 0.72, 15), 0.19)
			trinket_nodes.append(n)
			var h := hot(n, at + Vector3(0, 0.1, 0.03), Vector3(0.16, 0.24, 0.2), "walk", func(): return Rules.TRINKETS[id][0], func(): return own_text(id), func(): sell_own(id))
			h["own"] = true
			h["tint"] = rare(id)
			own_hots.append(h)

## Blue is rare, orange is legendary.
func rare(id: String) -> Color:
	return Hud.RARE[Rules.TRINKETS[id][2]]

func rare_word(id: String) -> String:
	return Rules.TRINKETS[id][0] + ["", "  (rare)", "  (legendary)"][Rules.TRINKETS[id][2]]

func own_text(id: String) -> String:
	var s := two_lines(Rules.TRINKETS[id][1])
	for c in g.combos():
		if Rules.COMBOS[c][1] == id or Rules.COMBOS[c][2] == id:
			s += "\n" + two_lines("%s:  %s" % [Rules.COMBOS[c][0].capitalize(), Rules.COMBOS[c][3]])
	s += "\n" + (("Click: sell for %s" if view == "walk" else "Stand up and click it: sell for %s") % Hud.money(g.sell_price(id)))
	return s

## The columns are 8.25 cm apart. The longest sum decides the size of all letters in the table, so they never touch.
func fit_table() -> void:
	var wide := 0.0
	var cells := []
	for ls in pay_labels:
		if ls.size() == 3:
			cells.append_array(ls)
	for l in cells:
		wide = maxf(wide, l.font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x)
	for l in cells:
		l.pixel_size = 0.0005 * minf(1.0, 0.070 / maxf(0.001, wide * 0.0005))

func short(v: float) -> String:
	if v >= 1e6 and v < 9.995e14: # two or three figures are enough here
		var i := 2
		while v / pow(1000.0, i) >= 999.5:
			i += 1
		var n := v / pow(1000.0, i)
		return "$%s%s" % [String.num(n, 1 if n < 9.95 else 0), Hud.UNITS[i]]
	if v >= 1000 and v < 1000000:
		return "$%sK" % String.num(v / 1000, 1 if v < 10000 else 0)
	return Hud.money(v)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and test.on:
		if e.physical_keycode in [KEY_F1, KEY_QUOTELEFT]:
			test.toggle()
			return
		if e.physical_keycode == KEY_F2:
			test.report()
			return
	# the arrow keys wake up the menu
	if title_ui.visible and not panels.visible and not pause_ui.visible and (e.is_action_pressed("ui_down") or e.is_action_pressed("ui_up")):
		if get_viewport().gui_get_focus_owner() == null:
			(cont_btn if cont_btn.visible else new_plate).grab_focus()
		return
	if e.is_action_pressed("ui_cancel"):
		if test.visible:
			test.toggle()
		elif panels.visible:
			panels.close()
		elif pause_ui.visible:
			toggle_pause()
		elif hud.speech.visible and (hud.waiting or hud.back >= 0):
			hud.leave()
		elif view in SEATS:
			if not busy:
				stand_up()
		else:
			toggle_pause()
		return
	if panels.visible and panels.tab == "who" and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_ENTER]:
		panels.play()
		return
	if pause_ui.visible or panels.visible or test.visible:
		return
	if (showing or hud.book_on or rou.spinning or hall.teller.dealing) and not hud.speech.visible and e.is_pressed() and not e.is_echo() and (e is InputEventMouseButton or e is InputEventKey and e.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_E]):
		if rou.spinning:
			rou.hurry()
		if hall.teller.dealing:
			fast = true
		hurry()
		hud.book_skip = true
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if view == "walk" and not coming_in and (not busy or not hud.speech.visible):
			player.look(e.screen_relative)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			use()
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			if carry and view == "walk":
				use_bottle("drink")
			else:
				stand_up()
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_E:
				if view in SEATS and not hud.speech.visible:
					stand_up()
				else:
					use()
			KEY_SPACE, KEY_ENTER:
				if last_page:
					hud.chosen.emit(1)
				elif hud.speech.visible:
					hud.click()
				elif title_ui.visible:
					if not panels.visible:
						(cont_btn if cont_btn.visible else new_plate).pressed.emit()
				elif view == "roulette":
					rou.spin()
				elif view == "blackjack": # Space: deal or one more card, Enter: stand
					if not g.bj_live():
						bj.deal()
					elif e.physical_keycode == KEY_SPACE:
						bj.hit()
					else:
						bj.stand()
				elif view == "seer":
					pass
				else:
					pull()
			KEY_Q:
				if hud.speech.visible:
					hud.leave()
				else:
					quick_till()
			KEY_1, KEY_2, KEY_3, KEY_4:
				if hud.speech.visible:
					hud.choose(e.physical_keycode - KEY_1)
				elif view == "seer":
					hall.teller.take(e.physical_keycode - KEY_1)
			KEY_F:
				if view == "machine" and not hud.speech.visible:
					feed()
			KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT:
				stand_up()
			KEY_M:
				use_radio()
			KEY_F11:
				cfg.full = not cfg.full
				apply_cfg(true)
				store_save()

func use() -> void:
	if hud.speech.visible:
		hud.click()
	elif busy:
		return
	elif view == "roulette":
		rou.click()
	elif view == "blackjack":
		return # the buttons do it
	elif hovered != null and closed(hovered):
		to_gifts()
	elif carry and hovered != null and not hovered.has("still") and not hovered.node is Patron:
		var what := bottle_on(hovered)
		if what != "":
			use_bottle(what)
		else:
			hud.note("Not with a bottle in your hand.", 1.6)
	elif hovered != null:
		reach(hovered)
		hovered.act.call()
	elif hover_reel >= 0:
		smoke(hover_reel)

## Your hand goes to the thing you use, when it is near enough and not a person or a seat.
func reach(h: Dictionary) -> void:
	if view != "walk" or h.node == null or h in [vince_hot, sit] or h.node is Patron or h.node == rou or h.node == hall.seer:
		return
	var r := ray_hot(cam.global_position, -cam.global_basis.z)
	if r.is_empty() or r.position.distance_to(cam.global_position) > 1.8:
		return
	me.tap(r.position, "pinch", 0.36)

## What the mouse points at.
func ray_hot(from: Vector3, dir: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * (2.3 if view == "walk" else 6.0))
	q.collision_mask = 1 | ((8 if g.still_open() else 24) if view == "walk" else 0)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	# boxes of another view (the whole cabinet, for example) must not stand in the way of the small things
	for i in 8:
		if r.is_empty() or r.collider.get_meta("h").view == view or (view == "walk" and r.collider.get_meta("h").view == "machine"):
			break
		var ex := q.exclude
		ex.append(r.rid)
		q.exclude = ex
		r = get_world_3d().direct_space_state.intersect_ray(q)
	return r

## While the free item waits on the bar nothing else works. It still answers and says why.
func closed(h) -> bool:
	return picking and not (h.has("offer") or h == vince_hot or h.has("own") and g.trinkets.size() >= g.slots())

func to_gifts() -> void:
	play("click", -10)
	player.place(BAR_SPOT, -PI / 2)
	player.face(bar_base * Vector3(-1.76, 1.10, 0.12), 0.01)
	set_view("walk", 0.7)

func update_hover() -> void:
	var h = null
	var hud_own = null
	hover_reel = -1
	if not busy and not hud.speech.visible and not pause_ui.visible and not panels.visible and not test.visible and (view == "walk" or get_viewport().gui_get_hovered_control() == null):
		var m := get_viewport().get_mouse_position() if view != "walk" else Vector2(get_viewport().get_visible_rect().size / 2)
		var from := cam.global_position
		var dir := cam.project_ray_normal(m)
		var r := ray_hot(from, dir)
		if view == "roulette":
			rou.hover(from, dir)
		elif r:
			var rh: Dictionary = r.collider.get_meta("h")
			if view == "walk" and rh.view == "machine":
				rh = sit
			if view == "machine" and rh.has("own"):
				hud_own = rh
			if rh.has("still") and not g.still_open():
				rh = { "view": "" }
			if rh.view == view and in_run:
				h = rh
		elif view == "machine" and g.spun_once:
			var fi := (face_n.global_transform).affine_inverse()
			var hit = Plane(Vector3(0, 0, 1), 0.0).intersects_ray(fi * from, fi.basis * dir)
			if hit and absf(hit.y - WINDOW_Y) < 0.15 and absf(hit.x) < CW * 2.5:
				hover_reel = clampi(int(floor(hit.x / CW + 2.5)), 0, 4)
	if h != hovered:
		hovered = h
		if h:
			play("click", -22, 1.3)
	if t < guard_until and not busy:
		pass
	elif busy:
		hud.tip("", "")
	elif view == "seer": # the words stand under the cards already
		hud.tip("", "")
	elif hovered and closed(hovered):
		hud.tip(hovered.title.call(), "Not yet. Click: go and take your free item.")
	elif carry and hovered and bottle_on(hovered) != "":
		var bt := bottle_tip(bottle_on(hovered))
		hud.tip(bt[0], bt[1])
	elif hovered:
		var pr: Array = hovered.price.call() if hovered.has("price") else []
		hud.tip(hovered.title.call(), hovered.desc.call(), "" if pr.is_empty() else ("FREE" if pr[0] <= 0 else Hud.money(pr[0])), pr.is_empty() or pr[1], hovered.get("tint", Hud.INK))
	elif hud_own != null:
		hud.tip(hud_own.title.call(), hud_own.desc.call(), "", true, hud_own.get("tint", Hud.INK))
	elif view == "roulette" and rou.hover_spot != "":
		hud.tip("%s  pays %d to 1" % [rou.label(rou.hover_spot), Rules.bet_pays(rou.hover_spot) - 1], "Bet %s.  Limit %s.%s" % [Hud.money(rou.chip(rou.chip_i)), Hud.money(g.table_max()), "  Your next win: %s" % Hud.times(g.next_mult) if g.next_mult > 1.0 else ""])
	elif hover_reel >= 0:
		if g.cigs > 0:
			hud.tip("SMOKE ONE", "This reel spins again. Only new or better lines pay.\n" + ("Glass +1" if g.free_smokes <= 0 else "This one is free: glass +0"))
		else:
			hud.tip("NO SMOKES", "The bar sells them.")
	else:
		hud.tip("", "")
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hovered or hover_reel >= 0 else Input.CURSOR_ARROW)

func _process(dt: float) -> void:
	if g.box_used:
		g.box_used = false
		play("pop", -4)
		hud.note("The first aid box woke you up.", 5.0)
		refresh()
	if not g.passed:
		woke = false
	elif in_run and not woke and not busy and not picking and not hud.speech.visible and not panels.visible and view != "title":
		wake()
	t += dt
	var sp: bool = hud.speech.visible or panels.visible or test.visible
	var want_mouse := Input.MOUSE_MODE_CAPTURED if view == "walk" and in_run and not pause_ui.visible and not panels.visible and not (sp and not hud.waiting) and not test.visible else Input.MOUSE_MODE_VISIBLE
	if (Input.mouse_mode != want_mouse or mouse_again) and not auto:
		mouse_again = false
		Input.mouse_mode = want_mouse
	player.enabled = view == "walk" and in_run and not busy and not sp and not pause_ui.visible and walk_t > 0.6
	player.drunk = drunk_vis
	if view == "walk":
		var hd := player.head(dt)
		cam.global_transform = hd if walk_t >= 1.0 else walk_from.interpolate_with(hd, walk_t)
		cam.fov = lerpf(walk_fov, 68.0, walk_t)
	hud.cross.visible = view == "walk" and in_run and not sp
	hud.cross_hot = hovered != null
	hud.tip_side = view in ["machine", "spin", "seer"]
	hands_idle()
	hud.set_hint(objective())
	hud.bark_low = view in ["machine", "spin"]
	hud.at_table = view in ["roulette", "wheel", "blackjack", "seer"]
	hud.tip_up = hovered != null and hovered == vince_hot and player.global_position.x > 2.9
	hud.stats.modulate.a = 0.0 if panels.visible or pause_ui.visible else 1.0 # no numbers behind a menu
	hud.quiet = view == "spin" or panels.visible or pause_ui.visible or hud.card.visible
	if hud.toast_box:
		hud.toast_hold(panels.visible or pause_ui.visible)
	hud.bottle_help(carry != null and view == "walk" and not sp)
	update_hover()
	dart_dot()
	life(dt)
	watch_fps(dt)
	# hold SPACE to keep spinning, faster
	held = held + dt if Input.is_physical_key_pressed(KEY_SPACE) and view in ["machine", "spin"] and not sp else 0.0
	if held > 0.5 and not busy and view == "machine" and g.spins > 0 and not pause_ui.visible:
		pull()
	if in_run and not pause_ui.visible and not sp:
		if g.tick(dt):
			hud.note("A bottle of moonshine is ready.")
			play("drop", -4)
			play("glass", -14)
			refresh()
	drops.emitting = g.mash > 0 and g.still_open()
	machine_lights()
	# one quiet blip now and then, only heard near the still
	bub_t -= dt
	if bub_t < 0.0:
		bub_t = randf_range(6.0, 14.0)
		if in_run and g.still_open() and g.mash > 0:
			bub.pitch_scale = randf_range(0.55, 0.8)
			bub.play()
	# drunk look
	drunk_vis = lerpf(drunk_vis, minf(1.0, g.drunk / float(g.blackout_at())), dt * 1.5)
	# the double picture: nothing till the glass is half full, and almost nothing while you play. You must be able to read the reels
	var see := smoothstep(0.55, 1.0, drunk_vis) * (1.0 if view == "walk" else 0.3) * (0.0 if cfg.calm else 1.0)
	post.set_shader_parameter("drunk", see)
	music.pitch_scale = 1.0 - drunk_vis * 0.04
	radio(dt)
	# safety net: nothing takes this long, so if the game waits for something that never comes, let go
	stuck_t = stuck_t + dt if in_run and busy and not sp and not picking and not pause_ui.visible else 0.0
	if stuck_t > 25.0:
		print("STUCK busy let go: view ", view) # the tests look for this word
		stuck_t = 0.0
		busy = false
		spin_snd.stop()
		heart.stop()
		refresh()
	# the record player stands in the pub: from the hall you hear it through the door
	(AudioServer.get_bus_effect(2, 0) as AudioEffectLowPassFilter).cutoff_hz = minf(lerpf(9000, 4000, drunk_vis), lerpf(9000, 2600, hall_k()))
	(AudioServer.get_bus_effect(5, 0) as AudioEffectLowPassFilter).cutoff_hz = lerpf(9000, 3000, drunk_vis)
	# camera life
	shake = move_toward(shake, 0.0, dt * 1.6)
	var sway := 0.0015 + see * 0.010
	var jolt := 0.0 if cfg.calm else 0.0085 * shake * shake # a wave, the same at every frame rate
	cam.h_offset = sin(t * 0.9) * sway + sin(t * 51.0) * jolt
	cam.v_offset = cos(t * 0.7) * sway * 0.7 + sin(t * 69.0 + 1.0) * jolt
	outline_live(dt)
	# lights
	party_t = maxf(0.0, party_t - dt)
	gloom = lerpf(gloom, trouble(), 1.0 - exp(-1.6 * dt))
	post.set_shader_parameter("gloom", gloom)
	for i in lamps.size():
		var up := 1.0 + (0.35 * maxf(0.0, sin(t * 9.0 + i * 1.6)) if party_t > 0.0 and not cfg.calm else 0.0)
		lamps[i][0].light_energy = lamps[i][1] * (1.0 - 0.55 * gloom) * lamp_dip * up
	fire_light.light_energy = lerpf(fire_light.light_energy, (0.9 + sin(t * 11) * 0.2 + sin(t * 23) * 0.15) * float(g.still_open()), dt * 3)
	var off := fmod(t, 9.0) > 8.8 or (fmod(t, 9.0) > 8.5 and fmod(t, 9.0) < 8.6)
	off = off and not cfg.calm
	neon_light.light_energy = 0.2 if off else 1.9
	for l in neon_glow:
		l.light_energy = 0.1 if off else 0.9
	neon.set_shader_parameter("power", 0.12 if off else (1.0 + 0.5 * absf(sin(t * 6.0)) if party_t > 0.0 else 1.0))
	# the glass and the candle on top follow what the machine is doing
	var k := 1.0
	match bulb_mode:
		0: k = 1.0 + 0.06 * sin(t * 1.7)
		1: k = 0.75
		2: k = 1.5 if cfg.calm or int(t * 5.0) % 2 == 0 else 0.6 # at most 2.5 flashes a second
		3: k = 1.9 if cfg.calm or int(t * 5.0) % 2 == 0 else 1.0
	top_mat.emission_energy_multiplier = lerpf(top_mat.emission_energy_multiplier, 0.55 * k, minf(1.0, dt * 22.0))
	candle.emission_energy_multiplier = lerpf(candle.emission_energy_multiplier, 0.35 if bulb_mode < 2 else 2.4 * k - 1.0, minf(1.0, dt * 18.0))
	candle_l.light_energy = candle.emission_energy_multiplier * 0.7
	# Vince breathes, watches you, nods when he talks
	rat_talk = maxf(0, rat_talk - dt)
	var to := cam.global_position - VINCE_AT
	var ty := clampf(wrapf(atan2(to.x, to.z) - VINCE_YAW, -PI, PI), -1.0, 1.0) if view != "title" else 0.25
	var tp := clampf(atan2(to.y, Vector2(to.x, to.z).length()), -0.35, 0.3) if view != "title" else 0.0
	var ease_ := 1.0 - exp(-3.0 * dt)
	vince_yaw = lerp_angle(vince_yaw, ty * 0.25, ease_)
	head_yaw = lerp_angle(head_yaw, ty * 0.75, ease_)
	nod = lerpf(nod, 1.0 if rat_talk > 0 else 0.0, 1.0 - exp(-10.0 * dt))
	head_pitch = lerpf(head_pitch, 0.75 if g.asleep else -tp, ease_)
	rat.transform = rat_home
	rat.rotation.y += vince_yaw
	rat.scale = Vector3(1, 1 + sin(t * 2.2) * 0.006, 1)
	lean = lerpf(lean, 0.0 if g.asleep else gloom, ease_)
	rat.rotation.x = sin(t * 0.8) * 0.012 + 0.10 * lean + (0.10 if g.asleep else 0.0)
	var hb := Basis(Vector3.UP, head_yaw) * Basis(Vector3.RIGHT, head_pitch + sin(t * 1.1) * 0.02 + sin(t * 17.0) * 0.05 * nod) * Basis(Vector3.BACK, sin(t * 0.6) * 0.03) * head_rest
	var par := skel.get_bone_global_pose(skel.get_bone_parent(head_i)).basis.orthonormalized()
	skel.set_bone_pose_rotation(head_i, (par.inverse() * hb).get_rotation_quaternion())
	cig_smoke.global_position = cig_tip.global_position

## At a machine your hand rests on its lever and goes down with it.
func hands_idle() -> void:
	if not in_run or me.taken():
		return
	if paying:
		me.rest_on(func(): return machine_root.position + TRAY_HOLD, TRAY_HAND)
	elif view in ["machine", "spin"]:
		var ball: MeshInstance3D = lever.get_node("LevBall")
		var knob := func() -> Vector3: return ball.global_transform * ball.get_aabb().get_center()
		var at := func(): return knob.call() - cam.global_basis * (LEVER_FWD.normalized() * 0.072 + LEVER_PALM.normalized() * 0.052)
		var how := func(): return Limb.hand(cam.global_basis * LEVER_FWD, cam.global_basis * LEVER_PALM)
		me.rest_on(at, how, func(): return cam.global_transform.affine_inverse() * knob.call() + LEVER_ARM)

## 0 = all is fine, 1 = the bar closes on you.
## The money you know about. A prize of an old slot that still turns is not told yet.
func purse() -> float:
	return g.cash - hud.held

func trouble() -> float:
	if doom:
		return 1.0
	if not in_run or picking or g.debt <= 0 or purse() >= g.debt:
		return 0.0
	return 0.75 if g.spins <= 0 else (0.4 if g.spins <= 2 else 0.0)

const NEON_RED := Color(1.0, 0.13, 0.12)

## Glass tubes on a black tin box on the wall, with a cable. Gives back the material of the tubes: "power" 1 = on.
func neon_sign(txt: String, at: Vector3, h: float, c: Color, parent: Node3D = self) -> ShaderMaterial:
	var n := Node3D.new()
	n.transform = local(at, parent)
	parent.add_child(n)
	var w: float = Signs.width(txt) * h + 0.17
	var tall := h + 0.13
	var b := MeshInstance3D.new()
	b.mesh = Signs.slab(w, tall, 0.045, 0.006)
	b.position.z = 0.045
	b.material_override = mat(Color(0.075, 0.062, 0.058), 0.78, 0.0, "old_metal", 1.6)
	n.add_child(b)
	var lit: ShaderMaterial = Signs.lit(c)
	var black := mat(Color(0.015, 0.014, 0.014), 0.5)
	var letters: Node3D = Signs.tubes(txt, h, h * 0.048, 0.036, lit, black)
	letters.position.z = 0.045
	n.add_child(letters)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			cyl(Vector3(sx * (w / 2 - 0.022), sy * (tall / 2 - 0.022), 0.046), 0.007, 0.005, mat(Color(0.5, 0.42, 0.3), 0.4, 0.9), n, 0.005).rotation.x = PI / 2
	return lit

## Display, button lamps and the coin slot.
func machine_lights() -> void:
	if in_run and view == "machine" and not busy and t > idle_t:
		# resting display: what your next win is worth, or the jackpot
		var say := "JACKPOT" if fmod(t, 5.0) < 1.6 else Hud.money(g.jackpot)
		if g.spins <= 0:
			say = "NO SPINS"
		elif g.sure_win and fmod(t, 5.0) > 3.4:
			say = "SURE WIN"
		elif g.next_mult > 1.0 and fmod(t, 5.0) > 3.4:
			say = "NEXT %s" % Hud.times(g.next_mult).to_upper()
		led_t = say
	# this font has no real space and no real point width
	led.text = led_t.replace("$", "$ ").replace(" ", "!") # $ and 6 side by side looked like 86
	var n := maxf(1.0, led.text.replace(".", "").length())
	led.pixel_size = minf(0.00066, 0.35 / (n * 67.0))
	jack_l.text = "jackpot %s\n4 sevens" % (Hud.money(g.jackpot) if g.jackpot < 10000.0 else short(g.jackpot))
	jack_l.pixel_size = 0.0007 * minf(1.0, 0.142 / (0.0007 * jack_l.font.get_multiline_string_size(jack_l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, jack_l.font_size).x))
	var here := view in ["machine", "spin"] and in_run and not busy
	deck.dbl.mat.emission_energy_multiplier = 0.55 + 0.45 * sin(t * 9.0) if here and g.can_double() else 0.05
	deck.feed.mat.emission_energy_multiplier = 0.40 + 0.20 * sin(t * 4.0) if here and g.cash >= g.feed_cost() else 0.05
	deck.feed.label.text = "UPGRADE %s" % Hud.money(g.feed_cost()) if in_run else "UPGRADE"
	deck.feed.label.pixel_size = 0.00046 * minf(1.0, 590.0 / 46.0 / deck.feed.label.text.length()) # not font_size, see fit_card()
	deck.spin.label.text = "SPIN  %d" % g.spins if in_run else "SPIN"
	deck.spin.mat.emission_energy_multiplier = 0.45 if here and g.spins > 0 else 0.05

func objective() -> String:
	if not in_run:
		return ""
	if picking:
		return "Take 1 free item from the bar"
	if view in ["roulette", "blackjack", "spin"]:
		return ""
	if view == "seer":
		return "Take one. It is the rule of tonight." if g.reading else ""
	if g.passed:
		return "You passed out.  Q: %s" % ("go home" if g.debt <= 0 else "pay Vince")
	if view == "machine":
		if g.night == 1 and g.used < 2:
			return "Space: spin     Esc: stand up"
		return "Esc: stand up"
	if g.pledge > 0:
		return "Q: go home and show him the money" if purse() >= g.pledge else "Q: go home"
	if g.debt <= 0:
		return "Q: go home"
	if purse() >= g.debt:
		return "Q: pay Vince"
	if g.spins <= 0:
		return "The tables are open     Q: pay" if g.tables_left() else "Q: pay"
	return ""

## Small things that move so the bar feels alive.
func life(dt: float) -> void:
	street.live(dt, t)
	hall.live(t)
	for i in niche_bulbs.size():
		niche_bulbs[i].emission_energy_multiplier = 1.5 if bulb_mode < 2 and party_t <= 0.0 or cfg.calm else (2.6 if (i + int(t * 9.0)) % 3 == 0 else 0.5)
	nephew_hot.area.position = nephew.position + Vector3(0, 0.12, 0)
	tv_light.light_energy = (0.7 + 0.3 * sin(t * 13.0) * sin(t * 5.1)) if tv_on else 0.0
	if new_sym >= 0:
		pay_icons[new_sym].scale = Vector3.ONE * (1.0 + 0.12 * sin(t * 5.0))
	var ready_pay: bool = in_run and purse() >= g.debt
	if gift_l:
		gift_l.light_energy = 2.0 + 0.7 * sin(t * 3.0)
	var pulse := 0.5 + 0.5 * sin(t * (5.0 if ready_pay else 1.8))
	var owe := (Hud.money(g.debt) if g.debt > 0 else "paid") if in_run else ""
	if till_label.text != owe:
		till_label.text = owe
		fit_card(till_label)
	till_label.modulate = Color("9fd07a") if ready_pay else Hud.RED
	till_sign.text = "PAY" if g.debt > 0 else "GO HOME"
	till_light.light_color = Color(0.45, 1.0, 0.5) if ready_pay else Color(1.0, 0.75, 0.35)
	till_light.light_energy = 0.30 + pulse * (0.45 if ready_pay else 0.12)
	if ready_pay and g.debt > 0 and not till_rang and not busy:
		till_rang = true
		play("register", -14, 1.15)
	juke_l.light_energy = (0.75 + 0.15 * sin(t * 2.1)) if music.playing else 0.15
	machine_root.rotation.z = sin(t * 55) * 0.0010 if spin_snd.playing else 0.0
	if pot:
		pot.rotation.z = sin(t * 31) * 0.006 * float(g.mash > 0 and g.still_open())
		pot.position.y = UP + 0.84 + absf(sin(t * 15)) * 0.002 * float(g.mash > 0 and g.still_open())
	for c in cells:
		for q in c:
			if q.visible:
				q.material_override.emission_energy_multiplier = 1.4 + sin(t * 9.0)
	# the nephew runs past now and then
	nephew_t -= dt
	if nephew_t < 0.0:
		nephew_t = randf_range(35, 70)
		var flip := randf() < 0.5
		var a := Vector3(-0.15, 0, 5.3) if flip else Vector3(0.75, 0, -1.2)
		var b := Vector3(0.05, 0, -0.35) if flip else Vector3(-0.1, 0, 5.0)
		nephew.position = a
		nephew.look_at_from_position(a, b, Vector3.UP, true)
		var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(nephew, "position", a.lerp(b, 0.45), 1.0)
		tw.tween_interval(randf_range(0.4, 1.2))
		tw.tween_property(nephew, "position", b, 1.1)
		tw.tween_callback(func(): nephew.position = Vector3(-9, 0, 0))
	if nephew.position.x > -5:
		nephew.position.y = absf(sin(t * 22)) * 0.012
