class_name People
extends Node3D
## The regulars. They sit, drink, look at you and clap when you win big. Not everybody is here every night.
## People and motion: Microsoft Rocketbox (MIT), recordings of real people.

const LINES := {
	"p_wood": ["THE LUMBERJACK", ["Two items that fit together. That is the whole secret.", "I had a house. The machine has it now.", "He puts water in the beer. I put beer in the water.", "Beer gives one more spin. Beer is work.", "This stool knows me better than my wife did.", "I cut trees. They stand still. Money does not.", "Vince counts my beers. I count his teeth."]],
	"p_fisher": ["THE FISHERMAN", ["Old moonshine sells for more. Wait one night.", "I fish with his cousin. Nine hours. No fish. Good day.", "Quiet here. The fish are louder.", "Give the rat a bottle. He sleeps. So do his rats.", "I keep my money in a boot. A wet boot.", "Good fish, good bars: do not talk about them."]],
	"p_vest": ["THE HUSBAND", ["Feed the machine first. Then drink.", "One more spin, I said. In March.", "I am winning. I am only early.", "My wife holds the money. I hold the bottle."]],
	"p_lady": ["THE WIFE", ["We came for one drink. That was in March.", "He says he has a system. He has a problem.", "If he sells the car, tell me first.", "I like it here. The chairs do not lie to me.", "Look at him. He smiles at the machine, not at me."]],
	"p_pilot": ["THE PILOT", ["Have you seen my coat?", "The rats took my money three times. Pay a part early.", "I fly better when I do not look.", "Cards are like landing. Do not ask for one more.", "I had twenty. I asked for a card. I always do.", "I came down here for one coin. Long landing."]],
	"p_party": ["THE NIGHT GIRL", ["Three ducks, one free spin. I trust ducks.", "She sees the future. I see a man with no money.", "I watch the cards. The dealer never blinks.", "Stand on seventeen. Nobody listens.", "The big one eats all night. It is never full.", "Do not play cards drunk. Or do. It is funny."]],
	"p_dealer": ["THE DEALER", ["This table is closed. It was never open.", "The wheel does not know you. That is why it is fair.", "Dice? I do not play with things that roll away.", "I shuffle every night. Nobody comes. Good cards.", "Vince pays me to stand here. I stand very well."]],
}
## where: the point on the floor under the seat, yaw, size, what the body does, table height, what is in the hand
const SPOTS := {
	"p_wood": { "at": Vector3(4.70, 1.025, 2.42), "yaw": 132.0, "size": 1.12, "do": "sit", "table": 1.80, "drink": "B4" },
	"p_fisher": { "at": Vector3(1.98, 0.02, 1.50), "yaw": -90.0, "size": 1.12, "do": "sit", "table": 1.0, "drink": "B4", "hide": Vector4(0.23, 1.08, 1.57, 2.02), "hide_y": 1.0 },
	"p_vest": { "at": Vector3(3.24, 0.655, 2.42), "yaw": 0.0, "size": 1.12, "do": "sit", "table": 1.6, "drink": "", "hide": Vector4(2.88, 2.82, 3.70, 4.0), "hide_y": 1.6 },
	"p_lady": { "at": Vector3(3.24, 0.655, 4.40), "yaw": 180.0, "size": 1.12, "do": "sit", "table": 1.6, "drink": "", "hide": Vector4(2.88, 2.82, 3.70, 4.0), "hide_y": 1.6 },
	"p_pilot": { "at": Vector3(1.77, 0.09, -3.47), "yaw": 94.0, "size": 1.04, "do": "sit", "table": 0.78, "drink": "", "hide": Vector4(1.80, -4.50, 3.70, -2.60), "hide_y": 0.78, "disc": true },
	"p_party": { "at": Vector3(4.65, 0.0, -5.30), "yaw": -47.0, "size": 0.97, "do": "hold", "table": 0.0, "drink": "B4" },
	"p_dealer": { "at": Vector3(2.75, 0.0, -4.62), "yaw": 0.0, "size": 0.97, "do": "stand", "table": 0.0, "drink": "", "hide": Vector4(1.80, -4.50, 3.70, -2.60), "hide_y": 0.78, "disc": true },
}
var m
var all := {}
var later := {} # who still has to come or go
var moves := { "m": null, "f": null }

func setup(main) -> void:
	m = main
	for k in ["p_fisher", "p_lady"]: # these two files carry the motion for everybody
		var s: Node = load("res://assets/models/%s.glb" % k).instantiate()
		var ap: AnimationPlayer = s.find_children("*", "AnimationPlayer", true, false)[0]
		var lib: AnimationLibrary = ap.get_animation_library("").duplicate(true)
		for a in lib.get_animation_list():
			lib.get_animation(a).loop_mode = Animation.LOOP_LINEAR if a in ["sit", "stand", "drunk", "hold"] else Animation.LOOP_NONE
		lib.add_animation("sit_clap", upper(lib.get_animation("clap")))
		moves["m" if k == "p_fisher" else "f"] = lib
		s.free()
	for id in SPOTS:
		var p := Patron.new()
		add_child(p)
		p.setup(m, id, SPOTS[id], moves["f" if id in ["p_lady", "p_party"] else "m"])
		all[id] = p
		var o: Vector3 = SPOTS[id].at
		var sits: bool = SPOTS[id]["do"] == "sit"
		var h: Dictionary = m.hot(p, Vector3(o.x, o.y + (0.95 if sits else 1.0), o.z), Vector3(0.55, 1.05 if sits else 1.8, 0.55), "walk", func(): return LINES[id][0], func(): return "Talk", talk.bind(id))
		p.set_meta("hot", h)
		var b := StaticBody3D.new()
		var c := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = 0.24
		cs.height = 2.4
		c.shape = cs
		b.add_child(c)
		b.position = Vector3(o.x, o.y + 1.0, o.z)
		add_child(b)
		p.set_meta("wall", c)
	tonight()

## The same clip without the legs, for somebody who sits.
static func upper(a: Animation) -> Animation:
	var b: Animation = a.duplicate(true)
	for i in range(b.get_track_count() - 1, -1, -1):
		var n := str(b.track_get_path(i)).get_slice(":", 1)
		if "Pelvis" in n or "Thigh" in n or "Calf" in n or "Foot" in n or "Toe" in n or n == "Bip01 Spine":
			b.remove_track(i)
	return b

## Who is here tonight. The title shows everybody. While you can see them nobody appears or disappears, so `now` = false waits.
func tonight(now := true) -> void:
	var out := []
	if m.in_run:
		var r := RandomNumberGenerator.new()
		r.seed = int(m.g.night) * 7919 + int(m.g.stats.get("face", 0))
		if r.randf() < 0.30: out.append("p_wood")
		if r.randf() < 0.30: out.append("p_fisher")
		if r.randf() < 0.35: out.append_array(["p_vest", "p_lady"])
		if r.randf() < 0.30: out.append("p_pilot")
		if r.randf() < 0.30: out.append("p_party")
		if not m.g.cards_open() and not out.has("p_pilot"):
			out.append("p_pilot") # nobody sits at a covered table
	later.clear()
	for id in all:
		later[id] = not out.has(id)
	come_and_go(now)

func come_and_go(now: bool) -> void:
	for id in later.keys():
		var p: Patron = all[id]
		var here: bool = later[id]
		if p.visible != here and not now and p.in_picture():
			continue
		p.visible = here
		p.get_meta("hot").area.collision_layer = 1 if here else 0
		p.get_meta("wall").disabled = not here
		later.erase(id)

func _process(_dt: float) -> void:
	if later.size() > 0:
		come_and_go(false)

func talk(id: String) -> void:
	if m.busy or m.picking:
		return
	var p: Patron = all[id]
	var l: Array = LINES[id][1]
	p.said = (p.said + 1) % l.size()
	p.notice = 6.0
	m.play("click", -14, 0.9)
	m.hud.note("\"%s\"" % l[p.said], 3.6)

## You won big. Whoever is near turns to your face, some of them clap.
func cheer(at: Vector3, loud: bool) -> void:
	for id in all:
		var p: Patron = all[id]
		if p.visible and p.global_position.distance_to(at) < 9.0:
			p.look_at_for(at, 5.0)
			if loud and p.global_position.z < -1.5:
				p.clap(randf_range(0.1, 0.7))
