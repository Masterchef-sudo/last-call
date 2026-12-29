class_name Lines
## Everything Vince says. Short words, short sentences, one joke at a time.
const TALK := [
	"The machine is fair. I checked it. I own it.",
	"Most people stop right before the big win. Do not stop.",
	"I have 140 brothers and sisters. Nobody calls me.",
	"Nice coat, yes? A pilot lost it. Then he lost the plane.",
	"A man came to check my kitchen. Now he is a chair.",
	"There are no rats in this bar. I wrote that paper myself.",
	"I do not trust hamsters. They run all night and go nowhere.",
	"I like cats. I count the spoons after they leave.",
	"Pigeons drink here for free. You cannot win against a pigeon.",
	"A mouse is not a small rat. A mouse is a rat who went to art school.",
	"Do not call me a big mouse.",
	"Feed the machine early. Late is too late.",
	"Drunk people win more. They also fall more.",
	"You and that machine are the same. At night I empty both.",
	"A man wanted his money back. I gave him his coat back. No money.",
	"Smoking kills. So do I, if you do not pay.",
	"Beer is just wet bread. Eat something.",
	"I had a doctor for my head. Now I have his car.",
	"If you see my nephew, do not feed him.",
	"My cousin goes ice fishing. Nine hours. No fish. He is happy.",
	"Is this gambling? No. In gambling you can win.",
	"I sleep three hours a day. The money does not sleep at all.",
	"The piano has one good key. I ate the others.",
	"My wife left me for a squirrel. Nice tail. I understand.",
	"Do you hear that? Me neither. Quiet nights make no money.",
	"You can leave any time. The door is locked, but you can leave.",
	"I know your name. I just do not care.",
	"I was young once. It cost me a lot of cheese.",
	"The clock is right. You are late.",
	"I gave a man a second chance once. He used it to run.",
	"The bar top is real wood. The smile is not.",
	"Do not lean on the card table. It is older than the law.",
	"I play cards with the nephew. He eats the aces.",
	"The people here are not guests. They are furniture that drinks.",
	"I wipe this bar every year.",
	"The glasses are clean. I looked at them from far away.",
	"A man won at cards here. We still talk about him. Quietly.",
	"Tip the barman. That is me. That is a hint.",
]
## What he says when you sit down for a new game.
const HELLO := [
	"You again. Good. I need the money.",
	"Same chair. Same face. Same problem.",
	"I kept your glass. I did not wash it.",
	"Welcome back. Your pockets look empty.",
	"Oh, it is you. I was hoping for someone rich.",
	"You came back. They always come back.",
	"Tonight you win. I say that to everyone.",
	"Sit. Play. Pay. In that order.",
]
## What he says depends on what is going on. The first true one that he did not say yet wins.
static func about(g: Rules) -> Array:
	var o := []
	if g.drunk >= g.blackout_at() - 2: o.append("You look bad. Like old cheese.")
	if g.drunk >= 7: o.append("You are talking to the jukebox. I am here.")
	elif g.drunk >= 4: o.append("How many of me do you see? Pay all of them.")
	if g.cash >= g.debt * 2 and g.debt > 0: o.append("You have enough. Pay me, then play.")
	if g.cash < 3 and g.bottles.is_empty(): o.append("No money? I know. I checked your pockets.")
	if g.spins == 0 and g.cash < g.debt: o.append("No spins, no money. " + ("The tables are still open. Or buy a beer." if g.tables_left() else "Buy a beer. Or sell something."))
	if g.stats.stolen > 0: o.append("My rats took %s from you. Thank you." % Hud.money(g.stats.stolen))
	if g.bottles.size() >= 2: o.append("%d bottles, and none for me? I see." % g.bottles.size())
	if g.streak >= 3: o.append("%d wins in a row. Slow down." % g.streak)
	if g.has("gnome"): o.append("That gnome is looking at me. Turn him around.")
	if g.has("cheese"): o.append("Is that my cheese box? Give it back. No, keep it. No. Yes.")
	if g.has("trap"): o.append("You brought a mousetrap to a rat. Very funny.")
	if g.has("cheat"): o.append("Nice gamepad. I am old, not stupid.")
	if g.fed >= 4: o.append("You love that machine. Marry it.")
	if g.smokes_tonight >= 10: o.append("%d smokes tonight. Even I feel sick." % g.smokes_tonight)
	return o
const BUY := {
	"beer": ["Fresh. From Tuesday.", "Half of it is foam. You are welcome.", "Drink. Then play."],
	"vodka": ["Do not smell it first.", "Good for the heart. Bad for the rest.", "It also cleans windows."],
	"smokes": ["Breakfast.", "Three for you. I counted.", "Bad idea. Good price."],
	"lime": ["That is a fruit. Be careful.", "It was in a drink. Now it is medicine."],
}
const BIG := ["HEY. Who fixed that machine?!", "I am happy for you. This is my happy face.", "Nephew! Hide the money!", "Lucky. Only lucky."]
const BLACKOUT := ["You wake up on the floor. The night is over. Someone drew a rat on your face.", "You wake up next to the barrel. The night is over.", "You wake up. The night is over. These are not your shoes."]
const CUT := ["That is me. That is my money.", "Three rats. Thank you.", "The rats say thank you.", "I love that picture."]
const PAID := ["Good. Take one thing.", "Good. I counted it two times.", "Money. From you. Nice.", "Good. Same time tomorrow."]
const PLEDGE_WON := ["All of it. I counted twice. I hate this.", "Fine. Three spins. Do not smile.", "You have it. Now I feel poor."]
const PLEDGE_LOST := ["That is not enough. I take half. Fair is fair.", "Half for me. You keep the pockets.", "I can count. You cannot."]
const LOST := ["No money? Then we close. Good night.", "You tried. It was not good. But you tried.", "That is fine. I need a new chair."]
## How you paid: with your last coin, much too early, or with full pockets.
const PAID_CLOSE := ["That was close. I already picked your chair.", "Your hand is shaking. The money is fine.", "Your last coin. My favourite one."]
const PAID_EARLY := ["So early? Are you sick?", "Paid already. Now I am bored.", "Early money smells the same."]
const PAID_RICH := ["You have more in there. I can hear it.", "Big pockets. The debt will like that.", "Rich tonight. We can fix that."]
const DEAL := ["Do not tell the others. There were others.", "Next time I do not talk. Next time I close.", "That was the nice version."]
