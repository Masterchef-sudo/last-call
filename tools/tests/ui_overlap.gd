extends "res://tools/tests/qa_base.gd"
## play: fps=30 lim=1500
## Every view and menu at four screen shapes: words and buttons may not lie on each other, leave the screen or be cut.
## It measures the ink of each line (the real width of the text in its font), not the box of the label.
## Also the cards with the free items on the bar (they stand in the 3D world). Not covered: the other words in the 3D world,
## and how bright the picture behind the words is.
## play.sh <project> ui_overlap     One size: QA_SIZES=1024x768 play.sh ...     Print every text: QA_ALL=1

const SIZES := ["1280x720", "1920x1080", "1024x768", "2560x1080"]
const HAIR := 1.5 # this much (of 360 lines) may touch

var size_ := ""
var scenes := 0

## One thing on the screen: name, where its ink is.
func ink(l: Label) -> Array:
	var out := []
	if l.text.strip_edges() == "":
		return out
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var gap: float = l.get_theme_constant("line_spacing")
	var p := TextParagraph.new()
	p.width = l.size.x if l.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
	p.break_flags = TextServer.BREAK_MANDATORY | (TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE if l.autowrap_mode != TextServer.AUTOWRAP_OFF else 0)
	p.add_string(l.text, f, fs)
	var n := p.get_line_count()
	var lh := f.get_height(fs) + gap
	var top := 0.0
	if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		top = (l.size.y - lh * n) / 2.0
	for i in n:
		var tw := p.get_line_width(i)
		var x := 0.0
		if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER: x = (l.size.x - tw) / 2.0
		elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT: x = l.size.x - tw
		var base := top + lh * i + f.get_ascent(fs)
		var low: bool = l.text.to_upper() != l.text or "$" in l.text or "," in l.text or "Q" in l.text # letters that hang under the line
		out.append(l.get_global_transform() * Rect2(x, base - fs * 0.72, tw, fs * (0.90 if low else 0.73)))
	return out

func alpha(c: Node) -> float:
	var a := 1.0
	while c is CanvasItem:
		a *= c.modulate.a
		c = c.get_parent()
	return a

## Everything with words that can be seen now: [name, rects, node].
func seen() -> Array:
	var out := []
	var menu: Node = null # a menu covers what is under it
	for c in [m.panels, m.pause_ui]:
		if c.is_visible_in_tree(): menu = c
	var walk := func(n: Node, f: Callable):
		for c in n.get_children():
			if c.is_queued_for_deletion() or c is CanvasItem and not c.visible: continue
			if c is Label and alpha(c) > 0.08 and c.self_modulate.a > 0.08:
				var r := ink(c)
				if r.size() > 0: out.append([c.text.replace("\n", " / ").left(50), r, c])
			elif c is Button and c.text != "" and alpha(c) > 0.08:
				out.append(["[%s]" % c.text, [c.get_global_rect()], c])
			f.call(c, f)
	walk.call(menu if menu else m.hud.root, walk)
	if menu == null and m.hud.stats.is_visible_in_tree() and m.hud.pips.is_visible_in_tree():
		var o: Vector2 = m.hud.root.position
		var g: Rules = m.g
		if m.hud.glass_shown():
			out.append(["(the glass)", [Rect2(m.hud.GLASS_AT.position + Vector2(0, 2.0 * o.y), m.hud.GLASS_AT.size)], null])
			out.append(["(the numbers of the glass)", [Rect2(50, 343 + 2.0 * o.y, m.hud.f20.get_string_size("%d / %d" % [g.drunk, g.blackout_at()], 0, -1, 11).x, 9)], null])
			out.append(["(what the glass does)", [Rect2(50, 330 + 2.0 * o.y, m.hud.f20.get_string_size("wins +65%", 0, -1, 11).x, 9)], null])
			if g.drunk >= g.blackout_at() - 3:
				out.append(["(almost out)", [Rect2(50, 316 + 2.0 * o.y, m.hud.f20.get_string_size("almost out", 0, -1, 12).x, 10)], null])
		if g.cigs > 0 and not m.hud.at_table and not m.hud.speech.visible:
			var k := mini(g.cigs, 14)
			out.append(["(the smokes)", [Rect2(o * 2.0 + Vector2(622.0 - (k - 1) * 5.5, 332), Vector2(k * 5.5, 16))], null])
	return out

func check(what: String) -> void:
	scenes += 1
	await frame(3)
	var all := seen()
	var screen := get_tree().root.get_visible_rect()
	var why := []
	for i in all.size():
		var a: Array = all[i]
		if OS.get_environment("QA_ALL") != "": print("       ", a[0], " ", a[1])
		for r in a[1]:
			if not screen.grow(0.5).encloses(r):
				why.append("'%s' leaves the screen (%s of %s)" % [a[0], show(r), screen.size])
				break
		if a[2] is Label:
			var l: Label = a[2]
			if l.clip_text and l.get_minimum_size().x > l.size.x + 0.5 or l.visible_ratio == 1.0 and l.max_lines_visible > 0 and l.get_line_count() > l.max_lines_visible:
				why.append("'%s' is cut" % a[0])
			if l.text.contains("Health"):
				why.append("'%s' speaks of Health, which is gone since 2.2" % a[0])
			# words that belong to a card must stay on it
			var card := card_of(l)
			if card and not a[1].all(func(r): return card.get_global_rect().grow(1.0).encloses(r)):
				why.append("'%s' hangs out of its card (%s, card %s)" % [a[0], show(a[1][-1]), show(card.get_global_rect())])
		elif a[2] is Button:
			var b: Button = a[2]
			var f: Font = b.get_theme_font("font")
			var tw := f.get_string_size(b.text, 0, -1, b.get_theme_font_size("font_size")).x
			if tw > b.size.x + 0.5:
				why.append("%s is cut: the words need %.0f, the button has %.0f" % [a[0], tw, b.size.x])
		for j in range(i + 1, all.size()):
			var c: Array = all[j]
			for r in a[1]:
				var hit := false
				for q in c[1]:
					var x: Rect2 = r.intersection(q)
					if x.size.x > HAIR and x.size.y > HAIR:
						why.append("'%s' lies on '%s' (%.0f x %.0f)" % [a[0], c[0], x.size.x, x.size.y])
						hit = true
						break
				if hit: break
	ok("%s: %s" % [size_, what], why.is_empty(), "; ".join(why))

## The flat card button under this label, if it stands on one.
func card_of(l: Label) -> Button:
	var mid: Vector2 = ink(l)[0].get_center() # the box of a label that wraps can be much taller than its words
	for b in l.get_parent().get_children():
		if b is Button and b.text == "" and b.visible and not b.is_queued_for_deletion() and b.get_global_rect().has_point(mid):
			return b
	return null

func show(r: Rect2) -> String:
	return "x %.0f-%.0f y %.0f-%.0f" % [r.position.x, r.end.x, r.position.y, r.end.y]

func still_talk() -> void:
	m.hud.card_t = 0.0
	m.hud.bark_t = 0.0
	await until(func(): return m.hud.toast_box == null and m.hud.toasts.is_empty(), 12.0)

# ---------------------------------------------------------------- the menus

func menus() -> void:
	wipe()
	await boot()
	await frame(5)
	await check("title, new player")
	await press("Settings")
	await w(0.4)
	await check("settings from the title")
	await key(KEY_ESCAPE)
	m.save.asc = 5; m.save.best = 27; m.save.owner = true
	m.title_refresh()
	m.cont_btn.show(); m.new_word.show(); m.new_plate.hide(); m.level_l.show()
	await check("title, Continue, 5 keys, best night 27")
	for full in [false, true]:
		m.save.best = 27 if full else 0
		m.save.asc = 5 if full else 0
		m.save.cheese = 99999 if full else 0
		m.save.perks = { "cash": 3, "haggle": 1, "reroll": 1 } if full else {}
		m.save.seen = Rules.TRINKETS.keys() if full else []
		m.save.goals = Goals.LIST.keys() if full else []
		var n := "everything open" if full else "new player"
		for t in ["who", "up", "things", "goals"]:
			m.panels.daily = false
			m.panels.open_board(t)
			await w(0.4)
			await check("%s, %s" % [{ "who": "characters", "up": "upgrades", "things": "items", "goals": "achievements" }[t], n])
			if t == "things":
				m.panels.daily = true
				m.panels.draw_board()
				await frame(3)
				await check("items: every day, " + n)
				m.panels.daily = false
				m.panels.draw_board()
				await frame(3)
				if full: await item_words()
		m.panels.close()

## The line under the items, for each of them.
func item_words() -> void:
	var why := []
	for b in m.panels.body.get_children():
		if b is Button and b.text == "" and b.size.y < 60.0 and not b.is_queued_for_deletion():
			b.mouse_entered.emit()
			await frame(1)
			for l in m.panels.body.get_children():
				if l is Label and not l.is_queued_for_deletion() and "Best with" in l.text:
					var r := ink(l)
					if r.size() * 16.0 > 48.5 or r[-1].end.y > m.panels.body.get_global_rect().end.y or r[0].position.y < 80 + 3 * 62 + m.panels.global_position.y - 6:
						why.append(l.text.replace("\n", " / "))
	ok("%s: items, the words of each item" % size_, why.is_empty(), "; ".join(why))

# ---------------------------------------------------------------- in the bar

func bar() -> void:
	wipe()
	await boot()
	m.save.asc = 4
	m.save.goals = Goals.LIST.keys() # no achievements in between
	await new_game()
	var g: Rules = m.g
	for sum in [[23.0, 20.0], [999999.0, 999999.0], [1.234e45, 8.88e44]]:
		await still_talk()
		g.cash = sum[0]; g.debt = sum[1]
		m.hud.shown_cash = g.cash
		g.event = "tower"
		g.drunk = 12; g.cigs = 14; g.spins = 128
		g.slosh = 5; g.asleep = true
		g.wager = { "id": "streak", "n": sum[1], "have": 2, "won": false }; g.pledge = sum[1]
		var n: String = Hud.money(g.cash)
		m.player.place(m.BAR_SPOT, 0.0)
		m.set_view("walk", 0.0)
		await w(0.4)
		await check("walking, all numbers on, %s" % n)
		m.hud.bark(Lines.BIG[0])
		await w(0.3)
		await check("walking, Vince talks, %s" % n)
		m.hud.note("Roulette: 8 spins a night. The first win brings +2 spins on the machine.", 6.0)
		await w(0.3)
		await check("walking, long news, %s" % n)
		await still_talk()
		g.bottles = [[3, 0]]
		m.take_bottle()
		await w(0.3)
		await check("a bottle in the hand, %s" % n)
		m.take_bottle()
		g.bottles = []
	# the card at the start of a night, at its longest, with an achievement
	g.cash = 1e6; g.debt = 1e6
	for x in [[1, ""], [2, "tower"], [4, "fortune"], [6, "moon"]]:
		await still_talk()
		g.night = x[0]
		g.asc = 4
		g.event = x[1]
		m.night_news()
		m.hud.bark_hint("WASD: walk     Mouse: look     Click: use")
		await w(0.4)
		await check("the card of night %d and the news" % x[0])
		m.hud.toast("things")
		await w(1.2)
		await check("the card of night %d and an achievement" % x[0])
	g.pledge = 0.0
	await still_talk()
	await signs()
	# at the machine
	g.night = 3
	g.slosh = 5; g.drunk = 12; g.cigs = 14
	m.set_view("machine", 0.0)
	await w(0.4)
	await check("at the machine")
	for s in ["No spins left. You need $999,999 more. The tables are still open.", "This line is already paid. Only a better line pays more.", "So close! Click a reel: 1 smoke, spin it again.", "The ducks are tired. No more free spins tonight.", "Mixtape:  x1.4 for every win in a row"]:
		m.hud.note(s, 5.0)
		await w(0.2)
		await check("at the machine: " + s.left(24))
	await still_talk()
	g.spun_once = true
	g.last_win = 999999.0
	for t in [m.deck.dbl.node, m.deck.feed.node, m.deck.spin.node, m.lever]:
		await point(m.cam.unproject_position(t.global_position))
		await w(0.2)
		await check("at the machine, the hand on " + (m.hovered.title.call() if m.hovered else "nothing"))
	await point(m.cam.unproject_position(m.face_n.global_transform * Vector3(0, m.WINDOW_Y, 0)))
	await w(0.2)
	await check("at the machine, the hand on a reel")
	await talk()
	await tables()

## Looks at everything that can be used and measures its tag.
func signs() -> void:
	var g: Rules = m.g
	g.night = 3
	g.uncovered = ["still", "table", "cards"]
	g.asleep = false
	g.cash = 123456.0
	g.debt = 999999.0
	g.trinkets = ["watch"] # so that an item for sale shows a combo
	g.stock = ["alarm", "apple", "medkit"]
	m.refresh()
	await w(0.8)
	var why := {}
	var n := 0
	for h in m.hots.duplicate():
		if h.view != "walk" or not is_instance_valid(h.area) or h.area.collision_layer == 0:
			continue
		if not await aim(h):
			continue
		n += 1
		await w(0.05)
		var before := bad
		await check("looking at " + String(h.title.call()))
		if bad > before: why[h.title.call()] = true
	ok("%s: %d signs were read" % [size_, n], n >= 25, n)
	# every item as a free one and for sale
	m.player.place(m.BAR_SPOT, -PI / 2)

## The box with talk and questions at its longest.
func talk() -> void:
	var g: Rules = m.g
	m.set_view("walk", 0.0)
	await still_talk()
	var texts := []
	for a in [Lines.TALK, Lines.HELLO, Lines.LOST, Lines.DEAL, Lines.BLACKOUT]:
		texts.append_array(a)
	texts.append("Five keys. So. The bar is yours. The machine too. And the smell.")
	var why := []
	m.hud.say("VINCE", "x")
	await w(0.2)
	for t in texts:
		m.hud.speech_t.text = t
		m.hud.full = t
		m.hud.typing = false
		await frame(1)
		var r := ink(m.hud.speech_t)
		if r[-1].end.y > m.hud.speech_t.get_global_rect().end.y + 2.0: why.append("%d lines: %s" % [r.size(), t])
	ok("%s: %d sentences fit in the talk box" % [size_, texts.size()], why.is_empty(), "; ".join(why))
	m.hud.click(); m.hud.click()
	await w(0.2)
	g.night = 4
	g.debt = 999999.0
	var asks := [
		["PAY", "You need $999,999 more. One red pays it. Or sell an item. With $999,999 Vince would make a deal.", ["NOT NOW", "TO THE TABLE", "ASK FOR A DEAL", "GIVE UP"]],
		["PAY", "You can pay a part now. Rats can not steal it from here.", ["NOT NOW", "PAY HALF", "PAY ALL YOU HAVE"]],
		["PAY", "\"You have more in there. I can hear it.\"\n12 spins left. Tomorrow you owe $999,999. Play on, or go home for +$999,999?", ["PLAY", "VINCE'S BET", "GO HOME"]],
		["VINCE", "Show me $999,999 when you go home. Then you get +3 spins tomorrow. If not, I take half of your money.", ["NO", "BET"]],
		["VINCE", "One time. I take your money, your magnifying glass, and I hit you a little. Glass +3. Tomorrow you owe 25% more. No free item.", ["NO", "DEAL"]],
		["YOU WON A KEY", "The key is yours. Leave for good, or stay? The debt gets much bigger.", ["LEAVE FOR GOOD", "STAY"]],
	]
	for id in m.people.JOBS:
		for rich in [true, false]:
			g.night = 5
			g.trinkets = ["cake"]
			g.cash = 1e6 if rich else 0.0
			g.wager = {}
			for b in (Rules.BETS if m.people.JOBS[id] == "gambler" else { "": 0 }):
				if b != "": g.offer = b
				var d: Array = g.job(m.people.JOBS[id])
				var hello: Array = People.WHO[id][2].duplicate()
				hello.sort_custom(func(x, y): return x.length() > y.length())
				asks.append([People.WHO[id][0], "%s\n%s" % [hello[0], d[0] if d[2] else d[3]], ["NO", d[1]] if d[2] else ["LATER"]])
	g.drunk = 12
	for a in asks:
		m.hud.ask(a[0], a[1], a[2])
		await w(0.2)
		m.hud.click()
		await w(0.4)
		var r := ink(m.hud.speech_t)
		if r.size() > 0 and m.hud.btns.get_child_count() > 0 and r[-1].end.y > m.hud.btns.get_global_rect().position.y + 1.0:
			ok("%s: question of %s" % [size_, a[0]], false, "%d lines run into the buttons: %s" % [r.size(), a[1].replace("\n", " / ")])
		else:
			await check("question of %s: %s" % [a[0], a[2][-1]])
		m.hud.chosen.emit(0)
		await w(0.1)
	# the three cards of KEEP ONE, with every item
	var ids := Rules.TRINKETS.keys()
	for i in range(0, ids.size(), 3):
		var three: Array = ids.slice(i, i + 3)
		m.hud.stats.hide()
		var cards: Control = m.keep_cards(three)
		m.hud.ask("KEEP ONE", "One item stays with you for the next game. Which one?", three.map(func(x): return Rules.TRINKETS[x][0]), -1)
		await w(0.4)
		m.hud.click()
		await check("keep one of %s" % ", ".join(three))
		cards.queue_free()
		m.hud.chosen.emit(0)
		await w(0.1)
	m.hud.stats.show()

func tables() -> void:
	var g: Rules = m.g
	await still_talk()
	g.night = 9
	for d in [1700.0, 999999.0, 1e33]:
		g.cash = d * 40.0
		g.debt = d
		g.drunk = 12
		m.set_view("roulette", 0.0)
		m.rou.sit()
		await w(0.4)
		await check("roulette, debt %s" % Hud.money(d))
		var c: Vector2 = m.rou.center("d1")
		await point(m.cam.unproject_position(m.rou.to_global(Vector3(c.x, m.rou.TOP, c.y))))
		await w(0.2)
		await check("roulette, the hand on 1 to 12, debt %s" % Hud.money(d))
		m.hud.note("Lucky Elephant: +%s back." % Hud.money(d), 3.0)
		await w(0.2)
		await check("roulette, news, debt %s" % Hud.money(d))
		await still_talk()
		m.rou.leave()
		m.set_view("blackjack", 0.0)
		m.bj.sit()
		await w(0.4)
		await check("blackjack, before the deal, debt %s" % Hud.money(d))
		g.hands = 5
		g.shoe = [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 5, 5, 6, 4]
		m.bj.deal()
		await until(func(): return not m.busy, 10.0)
		await w(0.2)
		await check("blackjack, your turn, debt %s" % Hud.money(d))
		m.bj.leave()
	m.set_view("walk", 0.0)
	# her three cards, each of them once
	var ids := Rules.FATES.keys()
	for i in range(0, ids.size(), 3):
		g.night = 5
		g.fates = [ids[i], ids[(i + 1) % ids.size()], ids[(i + 2) % ids.size()]]
		g.reading = true
		m.read_fate()
		await until(func(): return not m.busy, 15.0)
		await w(0.4)
		await check("three cards: %s" % ", ".join(g.fates))
		await click_at(m.hall.teller.words.get_children().filter(func(b): return b is Button)[i % 3])
		await until(func(): return not g.reading and not m.busy, 15.0)
	ok("%s: a click on the words takes the card" % size_, not g.reading and g.event != "", g.event)

## Pause, the book of the night, the free items, the last page, the test panel.
func pages() -> void:
	var g: Rules = m.g
	await still_talk()
	m.set_view("walk", 0.0)
	await key(KEY_ESCAPE)
	await w(0.4)
	await check("settings in a game")
	await key(KEY_ESCAPE)
	await w(0.2)
	m.hud.stats.hide()
	m.hud.read_book("Night 12", [["You won", "+$1.23e45", Hud.CREAM], ["Rats took", "-$999,999", Hud.RED], ["Vince took", "everything", Hud.RED], ["and your", "magnifying glass", Hud.RED], ["In your pocket", "$1.23e45", Hud.CREAM], ["Tonight you owe", "$8.88e44", Hud.GOLD]], "ONE TIME")
	await w(3.2)
	await check("the book of the night, deal")
	await w(3.0)
	m.hud.read_book("Night 1", [["You won", "+$999,999", Hud.CREAM], ["Paid to Vince", "-$999,999", Hud.CREAM], ["In your pocket", "$999,999", Hud.CREAM], ["Tonight you owe", "$999,999", Hud.GOLD]], "PAID")
	await w(2.6)
	await check("the book of the night, paid")
	await w(3.0)
	m.hud.stats.show()
	# free items: every one of them
	var ids := Rules.TRINKETS.keys()
	g.trinkets = []
	g.night = 6
	for i in range(0, ids.size(), 4):
		g.gifts = ids.slice(i, i + 4)
		m.busy = true
		m.pick_trinket()
		await w(0.8)
		for h in m.offer_hots.duplicate():
			if await aim(h):
				await w(0.1)
				await check("a free item, " + String(h.title.call()))
		m.picked.emit("")
		await w(0.6)
	m.busy = false
	# the last page at its longest
	g = m.g
	g.ledger = []
	for i in 6: g.ledger.append({ "night": 7 + i, "owed": 1.23e45, "paid": i < 5 })
	g.stats = { "spins": 12345, "best": 1.23e45, "smokes": 999, "drinks": 999, "stolen": 0, "dares": 0 }
	m.run_cheese = 999
	for best in [2, 3, 5, 7]: # a first game that ends well opens many things at once
		m.save.best_start = 0
		m.save.best = best
		m.title_ui.hide()
		m.g.ledger = []
		for i in mini(6, best + 1): m.g.ledger.append({ "night": i + 1, "owed": Rules.DEBTS[mini(i, 4)], "paid": i < best }) # one line for each night of such a game
		m.finish("YOU COULD NOT PAY", "Night 12.  Won $1.23e45.  Debt $8.88e44.", "You had 14 smokes left. Click a reel: 1 smoke spins it again.")
		await w(1.6)
		await check("the last page of a first game that got to night %d" % (best + 1))
		await press("Menu")
		await w(1.0)
		m.g.ledger = g.ledger
		m.g.stats = g.stats
	await check("the title after a game")
	# the panel of the test mode
	await boot()
	m.save.goals = Goals.LIST.keys()
	m.start_test()
	await w(1.6)
	await calm()
	await w(0.3)
	await still_talk()
	await check("test mode, walking")
	m.test.toggle()
	for p in m.test.tabs:
		m.test.open_page(p)
		await w(0.2)
		await check("test mode, page " + p)

## The free items on the bar: 3, 4 (upgrade or after night 5) or 5 (both). The cards may not touch each other or the PAY card,
## and the words must stay on their card.
func gift_cards() -> void:
	wipe()
	await boot()
	await new_game()
	var ids := Rules.TRINKETS.keys()
	var till: Vector3 = m.till_label.get_parent().global_position
	var spill := {}
	for n in [3, 4, 5]:
		var g: Rules = m.g
		var why := []
		var no := []
		for i in range(0, ids.size(), n):
			g.trinkets = []
			g.gifts = []
			for k in n: g.gifts.append(ids[(i + k) % ids.size()])
			m.busy = true
			m.pick_trinket()
			await w(0.7)
			var at := [] # [z, half of the width, whose]
			for k in n:
				var c: Node3D = m.offer_nodes[k * 2 + 1]
				var box: Vector3 = (c.get_child(0) as MeshInstance3D).get_aabb().size
				at.append([c.global_position.z, box.x / 2.0, g.gifts[k]])
				for l in c.get_children():
					if l is Label3D:
						var a: AABB = l.get_aabb()
						var up: float = l.position.y + a.end.y
						var down: float = l.position.y + a.position.y
						if a.size.x > box.x + 0.001 or up > box.y / 2.0 + 0.001 or down < -box.y / 2.0 - 0.001:
							spill["%s (%d cards)" % [g.gifts[k], n]] = "words %.0f x %.0f mm, card %.0f x %.0f mm" % [a.size.x * 1000, (up - down) * 1000, box.x * 1000, box.y * 1000]
			at.append([till.z, 0.079, "the PAY card"])
			for a in at.size():
				for b in range(a + 1, at.size()):
					var over: float = at[a][1] + at[b][1] - absf(at[a][0] - at[b][0])
					if over > 0.002 and i == 0: why.append("%s and %s: %.0f mm" % [at[a][2] if at[a][2] == "the PAY card" else "card %d" % (a + 1), at[b][2] if at[b][2] == "the PAY card" else "card %d" % (b + 1), over * 1000])
			if i == 0:
				for h in m.offer_hots.duplicate():
					if not await aim(h): no.append(h.title.call())
			m.picked.emit("")
			await w(0.4)
		ok("%d free items on the bar: no card lies on another" % n, why.is_empty(), "; ".join(why))
		ok("%d free items on the bar: each can be clicked" % n, no.is_empty(), no)
	ok("free items: the words stay on their card", spill.is_empty(), spill)

func _ready() -> void:
	Engine.max_physics_steps_per_frame = 60
	await gift_cards()
	var sizes := OS.get_environment("QA_SIZES")
	for s in (sizes.split(",") if sizes != "" else SIZES):
		size_ = s
		var v := Vector2i(int(s.split("x")[0]), int(s.split("x")[1]))
		get_tree().root.size = v
		await frame(3)
		print("     ", s, ": the layout is ", get_tree().root.get_visible_rect().size)
		await menus()
		get_tree().root.size = v
		await bar()
		await pages()
		errors(s)
	wipe()
	print("     %d screens looked at" % scenes)
	done()
