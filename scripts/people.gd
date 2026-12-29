class_name People
extends Node3D
## The people of the bar. They sit, drink, look at you, clap when you win big, and each of them has one job.
## People and motion: Microsoft Rocketbox (MIT), recordings of real people.

## Four people. Everybody has one job and always sits in the same place, so you know where to go.
## name, what the tag says, first words with a deal, small talk (some of it is a tip)
const WHO := {
	"p_dealer": ["THE DEALER", "Deals the cards", [], ["Ten and nine is nineteen. Do not touch it.", "I stop at seventeen. Always. Ask anybody who lost.", "The first hand you win brings two spins. House rule.", "I dream in clubs and spades.", "Do not blow on the cards. They are not hot.", "Double on eleven. Then pray. Both help."]],
	"p_lady": ["THE LENDER", "Lends money", ["You look poor. I like that.", "Money now, more money later.", "I do not break legs. I add numbers.", "Paper is patient. I am not."], ["I lend money and I am still here. Think about that.", "My first husband had a system. I have his house.", "Pay a part early. Rats can not steal it from the till.", "Red, black. It is all my money in the end.", "Everybody here is one spin away. From me."]],
	"p_party": ["THE GAMBLER", "Bets against you", ["I bet you fail. I bet on everything.", "You look like bad luck. Good.", "Come on. Make me poor.", "I bet on a snail once. It is still running."], ["Three ducks, one free spin. I trust ducks.", "Two items that fit together. That is the whole secret.", "I won a car here. I lost it on the way out.", "Next win X4? Put it on red. Then breathe.", "I bet that you come back tomorrow.", "I never lose. I only wait longer."]],
	"p_fisher": ["THE SMUGGLER", "Sells a closed box", ["It fell off a boat. I drove the boat.", "One box. No questions.", "Maybe gold. Maybe a lemon.", "Do not shake it."], ["I say I fish. Nine hours. Nobody asks about the boxes.", "Give the rat a bottle. He sleeps. So do his rats.", "Good fish, good bars: do not talk about them.", "I keep my money in a boot. A wet boot.", "The sheet by the window? Night four. Then you smell it."]],
}
const JOBS := { "p_lady": "lender", "p_party": "gambler", "p_fisher": "smuggler" }
## where: the point on the floor under the seat, yaw, size, what the body does, table height, what is in the hand
const SPOTS := {
	"p_dealer": { "at": Vector3(2.75, 0.0, -4.62), "yaw": 0.0, "size": 0.97, "do": "stand", "table": 0.0, "drink": "", "hide": Vector4(1.80, -4.50, 3.70, -2.60), "hide_y": 0.78, "disc": true },
	"p_lady": { "at": Vector3(3.55, 0.09, -1.95), "yaw": 180.0, "size": 1.04, "do": "sit", "table": 0.80, "drink": "", "hide": Vector4(3.22, -2.86, 3.88, -2.18), "hide_y": 0.80, "disc": true },
	"p_party": { "at": Vector3(4.65, 0.0, -5.30), "yaw": -47.0, "size": 0.97, "do": "hold", "table": 0.0, "drink": "B4" },
	"p_fisher": { "at": Vector3(1.98, 0.02, 1.50), "yaw": -90.0, "size": 1.12, "do": "sit", "table": 1.0, "drink": "B4", "hide": Vector4(0.23, 1.08, 1.57, 2.02), "hide_y": 1.0 },
}
var m
var all := {}
var crate: Node3D # the closed box on the table of the Smuggler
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
		var h: Dictionary = m.hot(p, Vector3(o.x, o.y + (0.95 if sits else 1.0), o.z), Vector3(0.55, 1.05 if sits else 1.8, 0.55), "walk", func(): return WHO[id][0], func(): return tag(id), talk.bind(id))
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
	crate = m.prop("wooden_crate_01", Vector3(1.28, 1.0, 1.12), 0.36, 24, self)
	refresh()

func refresh() -> void:
	crate.visible = not m.in_run or m.g.job_open("smuggler") and not m.g.met.has("smuggler") and m.g.box != ""

func tag(id: String) -> String:
	var j: String = JOBS.get(id, "")
	if j == "":
		return WHO[id][1]
	if not m.g.job_open(j):
		return "Talk"
	return "%s.  Done for tonight" % WHO[id][1] if m.g.met.has(j) else WHO[id][1]

## The same clip without the legs, for somebody who sits.
static func upper(a: Animation) -> Animation:
	var b: Animation = a.duplicate(true)
	for i in range(b.get_track_count() - 1, -1, -1):
		var n := str(b.track_get_path(i)).get_slice(":", 1)
		if "Pelvis" in n or "Thigh" in n or "Calf" in n or "Foot" in n or "Toe" in n or n == "Bip01 Spine":
			b.remove_track(i)
	return b

func talk(id: String) -> void:
	if m.busy or m.picking or not m.in_run:
		return
	var g: Rules = m.g
	var p: Patron = all[id]
	p.notice = 8.0
	p.said += 1
	var j: String = JOBS.get(id, "")
	if j != "" and g.job_open(j) and not g.met.has(j):
		m.busy = true
		m.player.face(p.global_position + Vector3(0, 1.15 if p.base == "sit" else 1.5, 0), 0.5)
		var d := g.job(j)
		var hello: Array = WHO[id][2]
		var r: int = await m.hud.ask(WHO[id][0], "%s\n%s" % [hello[p.said % hello.size()], d[0] if d[2] else d[3]], ["NO", d[1]] if d[2] else ["LATER"])
		if r == 1:
			var had := g.combos()
			var own := g.trinkets.duplicate()
			m.hud.note(g.take_job(j), 6.0)
			m.play("register", -8)
			m.hud.bump()
			for x in g.trinkets:
				if not own.has(x):
					m.found(x)
					m.new_combo(had)
			m.save_run()
		m.refresh()
		m.busy = false
		return
	var l: Array = WHO[id][3]
	var s: String = l[p.said % l.size()]
	if id == "p_dealer" and p.said % 3 == 0:
		s = "Night three. Then we play." if g.night < 3 else ("Closed tonight. Not my idea." if g.event == "justice" else "Up to %s a hand. I stop at seventeen." % Hud.money(g.bj_max()))
	elif j == "gambler" and g.wager.size() > 0:
		s = "Fine. You can. Do not tell anybody." if g.wager.won else "Still my money. You have to %s." % Rules.BETS[g.wager.id][0]
	m.play("click", -14, 0.9)
	m.hud.note("\"%s\"" % s, 4.0)

## You won big. Whoever is near turns to your face, some of them clap.
func cheer(at: Vector3, loud: bool) -> void:
	for id in all:
		var p: Patron = all[id]
		if p.visible and p.global_position.distance_to(at) < 9.0:
			p.look_at_for(at, 5.0)
			if loud and p.global_position.z < -1.5:
				p.clap(randf_range(0.1, 0.7))
