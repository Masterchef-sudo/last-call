class_name Lines
## Everything Vince says.
const TALK := [
	"The machine is completely fair. I checked it myself. I own it.",
	"Ninety percent of players quit right before the big win. I know because I printed that poster.",
	"My mother had 140 kids. I am the only one with a business. The rest are 'in cheese'.",
	"The hat? A fisherman lost it. Then he lost the boat. Then his wife came. She lost too.",
	"Health inspector came once. He is a stool now.",
	"This place is 100% rat free. Read the certificate. I wrote it.",
	"I do not trust hamsters. They come here, take our wheels, run all night. Going nowhere. Hard workers though.",
	"I have nothing against cats. Some of my best customers are cats. I just count the spoons after.",
	"Pigeons drink here for free. You know why? Nobody has ever won an argument with a pigeon.",
	"Mice are not small rats. Mice are what happens when a rat goes to art school.",
	"Do not call me a big mouse. That word is ours.",
	"Feed the machine early. Not late. Late is called 'a plan' by people with no plan.",
	"Drunk people win more. It is on the paper. What they do after is not on the paper.",
	"You know what you and that machine have in common? I empty both at night.",
	"A guy asked me for a refund. I refunded his jokes. Now he has none.",
	"Smoking kills. So does the tab. The tab is faster.",
	"Beer is bread. Vodka is water. You have not even started drinking.",
	"I had a therapist. Now I have his car.",
	"Early Access? This bar has been in Early Access since 1987.",
	"One guy played two hours, minus five minutes, and wanted his money back. Animals.",
	"If you see my nephew running around, do not feed him. He is on a performance plan.",
	"My cousin goes ice fishing. Sits on a bucket for nine hours, catches nothing, tells everyone. I sell the same thing indoors.",
	"A guy once got fifteen hundred dollars in two spins here. On the first night. I fixed the machine. We do not talk about him.",
	"Is this gambling? No. Gambling has odds.",
]
## What he says depends on what is going on. The first true one that he did not say yet wins.
static func about(g: Rules) -> Array:
	var o := []
	if g.health <= 3: o.append("You are the colour of my cheese. The good one, but still.")
	if g.drunk >= 7: o.append("You are talking to the coat stand. I am here.")
	elif g.drunk >= 4: o.append("How many of me do you see? All of them want the money.")
	if g.cash >= g.debt * 2 and g.debt > 0: o.append("You have it twice. Pay once. Then we are friends for one evening.")
	if g.cash < 3 and g.bottles.is_empty(): o.append("Empty pockets. I know, I checked them when you came in.")
	if g.spins == 0 and g.cash < g.debt: o.append("No spins, no money. Talk to whoever sits on my sofa. They have bad ideas too.")
	if g.stats.stolen > 0: o.append("I took %s from you so far. I call it rent." % Hud.money(g.stats.stolen))
	if g.bottles.size() >= 2: o.append("%d bottles and you did not offer me one. Noted." % g.bottles.size())
	if g.streak >= 3: o.append("%d wins in a row. I am not sweating. Rats do not sweat. Look it up." % g.streak)
	if g.has("gnome"): o.append("Keep that gnome away from my sofa. They know each other.")
	if g.has("cheese"): o.append("Is that my cheese box? No, keep it. I am fine. I am FINE.")
	if g.has("trap"): o.append("You brought a mousetrap to a rat bar. That is a statement.")
	if g.has("cheat"): o.append("Nice gamepad. Up, up, down, down. I am old, not stupid.")
	if g.stake >= 3: o.append("You put more money in that machine than I did. Marry it.")
	if g.stats.smokes >= 10: o.append("%d smokes. My lungs are the size of a pea and I feel better than you." % g.stats.smokes)
	if g.guest.size() > 0 and not g.guest.done: o.append("Do not trust the one on the sofa. That is my job.")
	return o
const BUY := {
	"beer": ["Fresh. From Tuesday.", "Half of it is foam. Half of it is me being nice.", "Bread for the soul."],
	"vodka": ["No label means premium.", "Do not smell it first.", "Doctors hate it. Good."],
	"smokes": ["Breakfast.", "Three for you. I counted. Twice.", "The camel died for this."],
	"cigar": ["Now you look like money. You are not.", "Do not inhale. Ah. He inhaled."],
	"lime": ["That is a vegetable. We are basically a clinic.", "It was in someone's drink. Now it is medicine."],
}
const BIG := ["HEY. Who fixed that machine?!", "I am happy for you. This is my happy face.", "Nephew! Hide the till!", "Beginner's luck. Night %d beginner."]
const BLACKOUT := ["You black out. When you wake up, 3 spins are gone. Someone drew a rat on your face. It is a good drawing.", "You black out. You wake up 3 spins later in a very deep talk with the barrel.", "You black out. 3 spins gone. You are wearing someone else's shoes. Better shoes."]
const CUT := ["That's me. That's my cut.", "Three of a handsome face. Thank you.", "The house always eats.", "You know what that symbol means? Alimony."]
const PAID := ["Good. Pick something from the lost and found.", "Counted it twice. Take one. Not the hat.", "You smell awful. Take something and go wash.", "Huh. Money. From you. Take a prize."]
const LOST := ["Then we close early. Nothing personal. It is financial.", "You tried. No you didn't. But you were here.", "That's fine. I needed a new stool."]
