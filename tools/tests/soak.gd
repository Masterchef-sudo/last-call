extends Node
## play: fps=30 lim=700
var first := []
var last := []
## A long evening: several games in a row, many spins, menus and nights. Nothing may grow. play.sh <project> soak
var m
func w(s): await get_tree().create_timer(s).timeout
func idle() -> bool:
	for i in 4000:
		if m.hud.speech.visible:
			if m.hud.waiting: m.hud.click(); m.hud.click()
			else: m.hud.chosen.emit(maxi(0, m.hud.btns.get_child_count() - 1))
		elif m.picking and not m.busy: m.picked.emit(m.g.gifts[0] if m.g.trinkets.size() < m.g.slots() else "")
		elif m.g.reading and not m.busy: m.hall.teller.take(randi() % 3)
		elif not m.busy: return true
		await get_tree().process_frame
	return false
func look(n: String) -> void:
	await w(6.0)
	last = [OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)]
	if n == "game 2": first = last
	print("SOAK %-10s mem %.1f MB  nodes %d  objects %d  orphans %d  resources %d" % [n, OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)])
func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)
	m.auto = true
	await w(1.0)
	var stuck := 0
	var spins := 0
	for game in 8:
		m.start_run()
		await w(2.0)
		if not await idle(): stuck += 1
		if game == 0: await look("start")
		for night in 5:
			m.g.drunk = 0
			m.g.cash = maxf(m.g.cash, 500.0)
			m.g.spins = 14
			m.set_view("machine", 0.0)
			while m.g.spins > 0 and m.in_run:
				m.g.drunk = 0
				if m.view != "machine": m.set_view("machine", 0.0)
				var was: int = m.g.used
				m.pull()
				if m.g.used == was:
					print("SOAK pull did nothing: view %s busy %s led %s" % [m.view, m.busy, m.led_t])
					stuck += 1
					break
				spins += 1
				if not await idle(): stuck += 1; break
			if not m.in_run: break
			m.panels.open_board(["who", "up", "things", "goals"][night % 4])
			await get_tree().process_frame
			m.panels.close()
			m.toggle_pause()
			await get_tree().process_frame
			m.toggle_pause()
			m.set_view("walk", 0.0)
			m.g.cash = m.g.debt * 3.0 + 100.0
			if night == 4: break
			m.pay()
			await w(0.5)
			if not await idle(): stuck += 1
		m.in_run = false
		m.busy = false
		m.drop_run()
		if game in [1, 3, 5, 7]: await look("game %d" % (game + 1))
	print("SOAK done: %d spins, stuck %d" % [spins, stuck])
	print("PASS " if stuck == 0 and spins > 300 else "FAIL ", "eight games, never stuck: ", spins, " spins, stuck ", stuck)
	print("PASS " if last[0] - first[0] < 60.0 else "FAIL ", "memory does not grow from game 2 to game 8: %.0f -> %.0f MB" % [first[0], last[0]])
	print("PASS " if last[1] - first[1] < 80 else "FAIL ", "nodes do not grow: %d -> %d" % [first[1], last[1]])
	print("PASS " if last[2] < 5 else "FAIL ", "no lost nodes: ", last[2])
	print("DONE")
	get_tree().quit()
