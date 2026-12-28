extends Node
## Small things that were wrong once: leaving in the middle of a spin, a prize that is told too early,
## a note hidden by a menu, a hand that waits behind your back, glasses that eat the guest.
var bad := 0

func ok(n: String, c: bool) -> void:
	print("ok   " if c else "FAIL ", n)
	if not c: bad += 1

func w(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _ready() -> void:
	var m = load("res://main.tscn").instantiate()
	add_child(m)
	m.auto = true
	await w(0.8)
	m.start_run()
	await w(1.5)
	for i in 100:
		if m.hud.speech.visible:
			m.hud.click()
			m.hud.click()
		elif not m.busy: break
		await w(0.1)
	m.auto = false
	m.busy = false
	# the prize of an old slot is not told before the reels stand still
	m.g.cash = 1000.0
	m.hud.held = 990.0
	m.g.debt = 500.0
	m.g.spins = 1
	ok("till does not know the prize", m.trouble() > 0.0 and m.purse() == 10.0)
	m.hud.held = 0.0
	ok("then it does", m.trouble() == 0.0)
	m.g.spins = 5
	# main menu in the middle of a spin waits for the end of it
	m.set_view("machine", 0.0)
	await w(0.3)
	m.pull()
	await w(0.4)
	var left: int = m.g.spins
	var flag := [false]
	var wait := func():
		await m.spin_end(m.menu_btn)
		flag[0] = true
	wait.call()
	await w(0.3)
	ok("menu waits while it spins", m.busy and not flag[0] and m.menu_btn.text.begins_with("After"))
	for i in 400:
		if flag[0]: break
		await w(0.05)
	ok("menu goes on after it", flag[0] and not m.busy and m.menu_btn.text == "Main menu" and m.g.spins >= left)
	# a note stops while a menu is open
	for i in 200:
		if not m.busy: break
		await w(0.05)
	m.set_view("walk", 0.0)
	while m.hud.toast_box or m.hud.toasts.size() > 0:
		await w(0.2)
	m.hud.card_t = 0.0 # the note waits for the night card
	await w(0.1)
	m.hud.toast(Goals.LIST.keys()[0])
	await w(1.0)
	ok("note is there", m.hud.toast_box != null)
	m.toggle_pause()
	await w(5.0)
	ok("still there after 5 s in settings", m.hud.toast_box != null and not m.hud.toast_box.visible)
	m.toggle_pause()
	await w(0.5)
	ok("seen again", m.hud.toast_box != null and m.hud.toast_box.visible)
	await w(5.0)
	ok("then it goes", m.hud.toast_box == null)
	# no hand from before
	m.me.tap(m.cam.global_position + Vector3(0.4, -0.2, 0.0), "pinch", 0.4)
	await w(0.1)
	m.view = "title"
	await w(0.2)
	ok("the hand forgot", m.me.jobs["R"].is_empty() and m.me.w["R"] == 0.0)
	m.set_view("walk", 0.0)
	# nobody vanishes while you look at him
	var p: Patron = m.people.all["p_fisher"]
	m.people.come_and_go(true)
	p.visible = true
	m.player.place(Vector3(4.1, 0.62, 1.2), PI / 2)
	m.player.face(p.global_position + Vector3(0, 1, 0), 0.01)
	await w(0.4)
	m.people.later = { "p_fisher": false }
	await w(0.4)
	ok("he stays while you look", p.in_picture() and p.visible)
	m.player.face(m.VINCE_AT, 0.01)
	await w(0.5)
	ok("gone when you look away", not p.visible and m.people.later.is_empty())
	m.people.later = { "p_fisher": true }
	await w(0.2)
	ok("and back", p.visible)
	# closing the window in a spin: the spin counts and the money is right
	m.auto = false
	for at in [0.3, 2.0]: # drums turn; money is counted
		for i in 100:
			if not m.busy: break
			await w(0.05)
		m.set_view("machine", 0.0)
		m.g.spins = 6; m.g.health = 10; m.g.cash = 100.0; m.g.debt = 1e6
		m.g.forced = [0, 5]
		await w(0.3)
		m.pull()
		await w(at)
		var used: int = m.g.spins
		var mid: bool = m.busy
		m.notification(NOTIFICATION_WM_CLOSE_REQUEST)
		var f := FileAccess.open("user://run.dat", FileAccess.READ)
		var d = f.get_var()
		f.close()
		ok("closed after %.1f s: spin used, win kept" % at, mid and used == 5 and d.g.spins == 5 and d.g.cash > 100.0)
		for i in 300: # let the old spin run out
			if not m.busy: break
			await w(0.05)
		await w(0.3)
	# the same at the roulette: chips that wait, a ball that rolls, the moment after the money came
	var rou = m.rou
	var read := func():
		var ff := FileAccess.open("user://run.dat", FileAccess.READ)
		var dd = ff.get_var()
		ff.close()
		return dd.g
	for step in ["chips", "ball", "after"]:
		for i in 200:
			if not m.busy: break
			await w(0.05)
		m.in_run = true
		m.run_over = false
		rou.bets.clear()
		m.g.cash = 100.0; m.g.night = 3; m.g.debt = 1e6; m.g.balls = 5; m.g.trinkets = []
		m.set_view("roulette", 0.0)
		rou.sit()
		rou.add("red", 10.0)
		rou.add("black", 5.0)
		m.save_run()
		if step == "chips":
			m.notification(NOTIFICATION_WM_CLOSE_REQUEST)
			ok("closed with chips on the table: they are yours again (%s)" % read.call().cash, is_equal_approx(read.call().cash, 100.0))
			rou.clear()
			continue
		rou.spin()
		await w(0.3)
		var gets: float = rou.owed
		if step == "after":
			for i in 400:
				if rou.owed < 0.0: break
				await w(0.05)
			await w(0.2)
		ok("still busy (%s)" % step, m.busy)
		m.notification(NOTIFICATION_WM_CLOSE_REQUEST)
		var r = read.call()
		ok("closed, %s: ball used, money right (%s = 85 + %s)" % [step, r.cash, gets], r.balls == 4 and is_equal_approx(r.cash, 85.0 + gets))
		for i in 400:
			if not m.busy: break
			await w(0.05)
	# and a lost double
	m.set_view("machine", 0.0)
	await w(0.3)
	m.g.cash = 50.0; m.g.last_win = 10.0; m.g.doubles = 0; m.g.spun_once = true
	m.save_run()
	m.double_up()
	for i in 200:
		if m.g.doubles > 0: break
		await w(0.03)
	var real: float = m.true_cash if m.true_cash >= 0.0 else m.g.cash
	m.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	ok("closed after a double: it counts (%s)" % real, m.g.doubles > 0 and is_equal_approx(read.call().cash, real) and real != 50.0)
	print("DONE, failed: ", bad)
	get_tree().quit()
