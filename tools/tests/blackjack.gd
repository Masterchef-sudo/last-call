extends Node
## play: lim=150
## The card table in the real game: the sheet, sitting down, a hand, double, leaving and closing in the middle.
var m
var bad := 0
func w(s): await get_tree().create_timer(s).timeout
func ok(what: String, yes: bool, more = "") -> void:
	if not yes: bad += 1
	print("PASS " if yes else "FAIL ", what, "  ", more)
func quiet() -> void:
	for i in 200:
		if m.hud.speech.visible:
			m.hud.click(); m.hud.click()
		elif not m.busy: return
		await w(0.1)
func idle() -> void:
	for i in 200:
		await w(0.1)
		if not m.busy: return
func key(k: int) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = true
	m._unhandled_input(e)
func aim(p: Vector3) -> String:
	m.player.face(p, 0.01)
	await w(0.3)
	return m.hovered.title.call() if m.hovered else "-"
## Cards in the order they come: yours, hers, yours, hers, then the rest.
func stack(order: Array) -> void:
	var s := []
	for i in 20: s.append(1)
	var o := order.duplicate()
	o.reverse()
	m.g.shoe = s + o
func _ready() -> void:
	m = load("res://main.tscn").instantiate()
	add_child(m)
	m.auto = true
	await w(0.6)
	m.start_run()
	await w(1.5)
	await quiet()
	await w(1.3) # the head turns to the casino by itself at the very first start
	var g = m.g
	var bj = m.bj
	var at: Vector3 = Casino.TABLE_AT
	m.player.place(at + Vector3(0.1, 0.02, 1.4), 0.0)
	m.set_view("walk", 0.0)
	var tip: String = await aim(at + Vector3(0, 0.8, 0))
	ok("night 1: a sheet on the table", bj.cover.visible and tip == "BLACKJACK", [bj.cover.visible, tip])
	ok("nothing pokes through the sheet", not m.hall.on_table.any(func(n): return n.visible) and not bj.deck.any(func(n): return n.visible))
	m.pull_cards()
	await w(0.5)
	ok("it does not come off on night 1", not g.cards_open())
	g.night = 2; m.refresh()
	ok("night 2: roulette can open, cards can not", not g.cards_open())
	await w(4.0) # the guard on the last message
	g.night = 3; g.first_win = { "cards": true }; m.refresh()
	tip = await aim(at + Vector3(0, 0.8, 0))
	if m.hovered: m.use()
	else: m.pull_cards()
	await idle()
	ok("night 3: the sheet comes off", g.cards_open() and not bj.cover.visible, [g.cards_open(), bj.cover.visible])
	ok("the bottle and the deck are on the table", m.hall.on_table.all(func(n): return n.visible) and bj.deck.all(func(n): return n.visible))
	await w(0.3)
	tip = await aim(at + Vector3(0, 0.8, 0))
	ok("the table can be clicked", tip == "PLAY BLACKJACK", tip)
	m.use()
	await w(1.2)
	ok("you sit at the table", m.view == "blackjack" and bj.ui.visible, m.view)
	g.cash = 500.0; g.debt = 1700.0; g.hands = 5; bj.refresh()
	# 16 against a ten, hit a four, stand: she has 17
	stack([48, 25, 31, 6, 16])
	key(KEY_SPACE)
	await idle()
	ok("Space deals", g.bj_live() and bj.you.size() == 2 and bj.house.size() == 2 and g.hands == 4, [g.bj_you, g.bj_dealer])
	ok("her second card is face down", int(bj.house[1].get_meta("k")) == -1 and bj.house_l.text == "10", [bj.house[1].get_meta("k"), bj.house_l.text])
	var bet: float = g.bj_bet
	ok("the bet left your pocket", g.cash == 500.0 - bet, [bet, g.cash])
	key(KEY_SPACE)
	await idle()
	ok("Space takes a card", bj.you.size() == 3 and bj.you_l.text == "20", bj.you_l.text)
	key(KEY_ENTER)
	await w(0.2)
	await idle()
	ok("Enter stands and you win", not g.bj_live() and g.cash == 500.0 + bet and int(bj.house[1].get_meta("k")) == 6, g.cash)
	ok("the buttons come back", bj.ui.visible and bj.deal_btn.visible and not bj.hit_btn.visible)
	# blackjack pays 3 to 2 without asking
	g.cash = 500.0
	stack([0, 25, 12, 6])
	bj.deal()
	await w(0.2)
	await idle()
	bet = g.bj_chip(bj.pick)
	ok("blackjack pays by itself", not g.bj_live() and g.cash == 500.0 + bet * 1.5, [g.cash, bet])
	# double on 11
	g.cash = 500.0
	stack([4, 8, 5, 8, 9])
	bj.deal()
	await idle()
	ok("double is offered on two cards", bj.double_btn.visible)
	bet = g.bj_bet
	bj.double()
	await w(0.2)
	await idle()
	ok("double: one card, two bets", bj.you.size() == 3 and g.cash == 500.0 + bet * 2, [g.cash, bet])
	# leaving in the middle of a hand stands
	g.cash = 500.0
	stack([8, 25, 9, 8]) # 19 against her 19 would be a push: 9 + 10 vs 10 + 9
	bj.deal()
	await idle()
	bet = g.bj_bet
	key(KEY_ESCAPE)
	await w(0.8)
	ok("Esc stands and pays", not g.bj_live() and m.view == "walk" and g.cash == 500.0 and not bj.ui.visible and bj.you.is_empty(), [g.cash, m.view])
	# closing the game in the middle of a hand also stands
	m.sit_cards()
	await w(1.2)
	g.cash = 500.0
	stack([9, 25, 9, 6]) # 20 against 17
	bj.deal()
	await idle()
	bet = g.bj_bet
	m.keep_run()
	ok("closing the game stands and pays", not g.bj_live() and g.cash == 500.0 + bet, g.cash)
	bj.clear()
	g.hands = 0; bj.deal()
	await w(0.3)
	ok("no hands left: nothing happens", not g.bj_live() and bj.you.is_empty())
	g.hands = 3
	m.quick_till()
	await w(1.2)
	ok("Q from the table goes to the till", m.view == "walk" and not bj.ui.visible, m.view)
	print("DONE, failed: ", bad)
	get_tree().quit()
