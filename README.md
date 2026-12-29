# Last Call

You owe money to a rat. Pay him before last call.

![Last Call](docs/cover.jpg)

A first-person game about a dark pub, a slot machine and a rat called Vince. Made in Godot 4.5.

**Download for Windows:** https://masterchefss.itch.io/last-call

## The game

- Spin a 5-reel slot machine and pay your debt every night, for five nights
- The casino opens one table at a time: the machine, then roulette, then blackjack. The first real win at a table brings extra spins, and your "next win" bonus works there too
- Between two nights the fortune teller lays three cards. You take one, and it is the rule of the night
- Drink, smoke and make moonshine. It all fills one glass: the fuller it is, the bigger you win. When it is full, the night is over
- Three darts a night: the first bullseye is worth a spin
- 33 items, 6 characters, 21 achievements
- 17 combos: two items that belong together multiply your wins
- Upgrade the machine: more lines, bigger wins. Go double or nothing, chase the jackpot
- Carry moonshine around the bar: drink it, pour it into the machine, or put Vince to sleep
- Paid already? Vince bets that you cannot show him three times the money when the night ends
- Four people with one job each: the dealer, the lender, the gambler and the smuggler
- Pay five nights in a row to get a key. Five keys and the bar is yours
- New characters and upgrades open when you reach a new best night
- After night 5 it does not end. The debt grows faster and the numbers get silly

| | |
|---|---|
| ![A big win on the slot machine](docs/1.jpg) | ![The bar and the things for sale](docs/2.jpg) |
| ![The roulette: a chip on red](docs/3.jpg) | ![Blackjack](docs/6.jpg) |
| ![The pub, the casino in the back](docs/4.jpg) | ![The casino hall](docs/5.jpg) |
| ![One card between two nights](docs/7.jpg) | |

Only play money. Contains alcohol, tobacco and simulated gambling.

## Controls

| Key | Action |
|---|---|
| WASD, mouse | walk, look |
| Click | use |
| Space | spin (hold for fast) |
| F | upgrade the machine |
| Right click | drink the bottle in your hand, stand up |
| Q | pay |
| M | next song |
| Esc | leave the machine or a menu, settings |

## Run it from source

1. Install [Godot 4.5](https://godotengine.org).
2. Import `project.godot` and press F5.

## Build and licence

1. Copy `tools/export_presets.cfg` to the project folder and export the "Windows" preset.
2. `python3 tools/check_build.py "Last Call.exe"` looks inside the file.
3. Ship the exe together with `LICENSE`, `CREDITS.txt` and `THIRD_PARTY_LICENSES.txt`.

## Code

| File | What it does |
|---|---|
| `scripts/rules.gd` | all rules and numbers, no graphics |
| `scripts/main.gd` | the bar, input and the flow of a night |
| `scripts/reel.gd` | one reel of the slot machine |
| `scripts/roulette.gd` | the roulette table |
| `scripts/casino.gd`, `scripts/blackjack.gd` | the casino hall, the card table |
| `scripts/seer.gd` | the fortune teller and her three cards |
| `scripts/me.gd`, `scripts/limb.gd` | your body and hands, the arm solver |
| `scripts/people.gd`, `scripts/patron.gd` | the four people: their jobs, how they sit, drink, look and clap |
| `scripts/tray.gd` | the coin tray under the machine |
| `scripts/street.gd` | everything outside the windows |
| `scripts/testmode.gd` | test mode (F1) |
| `scripts/player.gd` | walking and looking |
| `scripts/hud.gd`, `scripts/panels.gd` | text on screen, shop and menus |
| `scripts/goals.gd` | achievements |
| `scripts/tv.gd`, `scripts/lines.gd` | the TV shows and what Vince says |
| `scripts/sim.gd` | bots that play the game to check the balance |

```
godot --headless --path . -s res://scripts/sim.gd -- skill 0 1
```

## Credits

Built with the help of AI (Claude). The 3D models are made by people on Sketchfab (CC BY 4.0) and Poly Haven (CC0). The music is by Kevin MacLeod (CC BY 4.0). The posters are public domain works from the 1890s (Art Institute of Chicago, CC0). The full list is in [CREDITS.txt](CREDITS.txt).
