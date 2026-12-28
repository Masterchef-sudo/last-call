extends Node
## The people in the bar and the coin tray. play.sh <project> regulars
var m
var bad := 0
func w(s): await get_tree().create_timer(s).timeout
func ok(what: String, yes: bool, more = "") -> void:
	if not yes: bad += 1
	print("ok   " if yes else "FAIL ", what, "  ", more)
func _ready() -> void:
	m = load("res://main.tscn").instantiate(); add_child(m); m.auto = true; await w(0.8)
	ok("everybody is in the title", m.people.all.values().all(func(p): return p.visible))
	m.start_run(); await w(1.5)
	for i in 100:
		if m.hud.speech.visible: m.hud.click(); m.hud.click()
		elif not m.busy: break
		await w(0.1)
	var seen := {}
	m.g.uncovered.append("cards") # the pilot only sits at an open card table
	for n in range(1, 40):
		m.g.night = n
		m.people.tonight()
		var here := 0
		for id in m.people.all:
			var p = m.people.all[id]
			if p.visible: here += 1; seen[id] = seen.get(id, 0) + 1
			if (p.get_meta("hot").area.collision_layer == 1) != p.visible or p.get_meta("wall").disabled == p.visible: ok("hidden people are really gone", false, id)
		if here < 1: ok("somebody is here", false, n)
	ok("they come and go", seen.size() == 7 and seen.values().any(func(v): return v < 39), seen)
	m.g.night = 1
	for id in m.people.all:
		var p = m.people.all[id]
		p.visible = true
		p.get_meta("hot").area.collision_layer = 1
		p.next_drink = 0.1
	var from := { "p_wood": Vector3(3.9, 0.62, 1.6), "p_fisher": Vector3(0.1, 0.02, 1.5), "p_vest": Vector3(4.3, 0.62, 2.9), "p_lady": Vector3(4.3, 0.62, 3.9), "p_pilot": Vector3(0.2, 0.02, -3.47), "p_party": Vector3(3.7, 0.02, -4.55), "p_dealer": Vector3(2.75, 0.02, -2.5) }
	for id in from:
		var p = m.people.all[id]
		m.player.place(from[id], 0.0)
		m.set_view("walk", 0.0)
		m.player.face(p.global_position + Vector3(0, 0.95, 0), 0.01)
		var worst := 0.0
		for i in 60:
			await get_tree().process_frame
			await get_tree().physics_frame
			for l in [p.right, p.left]:
				if not l.wrist().is_finite(): ok("hand is broken", false, id)
				if p.base == "sit" and p.sip < 0.0 and p.ap.current_animation == "sit": worst = maxf(worst, p.spot.table - l.wrist().y)
		ok("%s: hands are not under the table" % id, worst < 0.03, worst)
		ok("%s can be clicked" % id, m.hovered != null and m.hovered.node == p, m.hovered.title.call() if m.hovered else "-")
		if m.hovered: m.use()
		ok("%s says something" % id, m.hud.bark_t > 0.0 and m.hud.bark_l.text.begins_with("\""), m.hud.bark_l.text)
		m.hud.bark_t = 0.0
	m.people.cheer(Vector3(2, 0, -4), true)
	await w(3.0)
	m.tray.pour(120, 0.5)
	await w(1.5)
	ok("coins lie in the tray", m.tray.there == 120 and m.tray.fly.is_empty(), m.tray.there)
	for i in 6: m.tray.pour(150, 0.2); await w(0.7)
	ok("the tray never overflows", m.tray.there <= Tray.MOST and m.tray.there > 0, m.tray.there)
	var out := 0
	for t in m.tray.places:
		if t.origin.y > 0.165 or t.origin.z > 0.31 or absf(t.origin.x) > 0.29: out += 1
	ok("no coin outside the tray", out == 0, out)
	# the hands point where the arms point, and the bottle is in the fist
	for id in m.people.all:
		var p: Patron = m.people.all[id]
		p.visible = true
		m.player.place(p.global_position + p.global_basis.orthonormalized().z * 1.5, 0.0)
		m.player.face(p.global_position + Vector3(0, 1.2, 0), 0.01)
		m.set_view("walk", 0.0)
		await w(0.5)
		if p.base in ["sit", "hold"]:
			var hand: Vector3 = p.sk.global_transform * p.sk.get_bone_global_pose(p.sk.find_bone("Bip01 R Finger2")).origin
			var a: float = rad_to_deg((hand - p.right.wrist()).angle_to(-p.world_hand(p.right).z))
			ok("hand direction " + id, a < 35.0, a)
		if p.base == "hold":
			var hand: Vector3 = p.sk.global_transform * p.sk.get_bone_global_pose(p.sk.find_bone("Bip01 R Finger2")).origin
			var u: Vector3 = p.bottle.global_position + p.bottle.global_basis.y * Patron.GRIP
			ok("bottle in the fist " + id, u.distance_to(hand) < 0.09, u.distance_to(hand))
	print("DONE, failed: ", bad)
	get_tree().quit()
