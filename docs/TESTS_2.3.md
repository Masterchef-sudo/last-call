# Last Call 2.3: what was tested

29 December 2026, branch `casino/rc4`. All runs on a Linux computer without a graphics card and without speakers.

## Automatic tests

`tools/tests/all.sh <project>`: the real game scene, real key and mouse events, real save files. **24 of 24 pass** (16 minutes).

| Test | What it does | Checks |
|---|---|---|
| rules_all, rats, cards_rules, ev, items | the rules: every item, card, combo, person, bet, limit; payback of the machine and the tables | 137, 24, 24, 9, 6 |
| fates, regulars, hover | the three cards, the four people, everything that can be pointed at on nights 1 to 4 | 47, 21, 98 |
| night, glass, blackjack, small, gift_save, continue | one night, the glass, a hand of cards, small things, the free item, Continue | 29, 17, 21, 17, 8, 3 |
| menu_test, testmode_test | menus and settings, test mode (F1) | 11, 10 |
| ending | winning, losing, Vince's deal, the last page, the fifth key, nights after 5 | 156 |
| save_all | closes the window at every moment and continues; six real 2.2 saves; damaged, cut and empty files | 186 |
| ui_overlap | no text over text, over a button or out of the screen: 1280x720, 1920x1080, 2560x1080, 1024x768 | 719 |
| pace | a spin is over in time, Space held down gives 38 to 70 spins a minute (it is 42) | 5 |
| playtest | whole games from the first night, all menus | 2 |
| walk | 30 minutes on foot: nobody gets stuck or falls, all 35 things can be reached. Also with seeds 3, 4, 5 | 9 |
| soak | many games in a row: memory and nodes do not grow | 4 |
| monkey | presses anything at any time. 6 x 900 steps, and once 6 x 1200 with other seeds: no stop, no lost money | 7 |

## Balance: 2.2 against 2.3

Bots play the real rules (`scripts/sim.gd -- big`). 2.3: 10 000 games in every row, 2.2: 20 000 games. Numbers are percent.
`n1` to `n5`: lost on that night. `key`: paid five nights. Chance error about 0.5.

| Player | Tables | Version | n1 | n2 | n3 | n4 | n5 | key |
|---|---|---|---|---|---|---|---|---|
| careless | never | 2.2 | 1.7 | 6.6 | 19.0 | 29.9 | 16.4 | 26.4 |
| | | 2.3 | 1.4 | 9.0 | 11.1 | 23.9 | 26.9 | 27.7 |
| careless | when short | 2.2 | 1.7 | 6.6 | 12.2 | 25.8 | 19.4 | 34.2 |
| | | 2.3 | 1.4 | 7.4 | 11.0 | 22.1 | 22.7 | 35.4 |
| sensible | never | 2.2 | 2.8 | 4.6 | 10.3 | 23.8 | 20.4 | 38.1 |
| | | 2.3 | 1.4 | 10.7 | 8.6 | 17.2 | 22.8 | 39.3 |
| sensible | when short | 2.2 | 2.8 | 4.6 | 6.5 | 17.1 | 21.5 | 47.5 |
| | | 2.3 | 1.4 | 8.7 | 7.7 | 16.0 | 19.7 | 46.5 |
| sensible | every night | 2.3 | 1.4 | 8.2 | 6.7 | 15.6 | 17.6 | 50.4 |
| hunts combos | never | 2.2 | 2.8 | 4.6 | 7.6 | 11.0 | 10.3 | 63.7 |
| | | 2.3 | 1.4 | 10.6 | 6.5 | 8.1 | 12.8 | 60.5 |
| hunts combos | when short | 2.2 | 2.8 | 4.6 | 4.8 | 7.5 | 9.3 | 71.0 |
| hunts combos | every night | 2.3 | 1.4 | 8.0 | 4.8 | 6.5 | 8.4 | 70.9 |

So: the game is as hard as 2.2. New is that going to the tables every night helps (sensible player: 39 without, 50 with). In 2.2 playing at the tables with money you did not need made it worse.
Night 2 is harder than in 2.2 (about 8 instead of 5 to 7), night 4 is easier.

Smaller runs (900 to 1200 games in a row, chance error about 1.5):

| Question | Answer |
|---|---|
| Vince's bet, taken every time | key 38, 52, 70 against 39, 50, 72 without it: no free gift and no trap. Won 59, 70, 79 of 100 |
| The same card every night, sensible player | from 34 (JUSTICE, no tables) to 52 (CHARIOT, TOWER). No card makes a night free or impossible |
| Roulette pays back | 97.3% on every bet |
| Blackjack pays back | 99.2 to 99.5%, the same rules as in 2.2 |

## The Windows program

- `Last Call_v2.3.exe`: 342.3 MB (2.2: 388.4 MB).
- `tools/check_build.py` looks inside: no `addons/`, no tests, no documents.
- Started without a picture under Wine (Windows programs on Linux): runs 1500 frames and ends without a script error.
- In the Windows version of the engine, also under Wine: a whole game of 7 nights passes; save tests: 100 checks pass, none fail (two of the three parts were stopped by a time limit).

## The independent critic

A reviewer who did not write the code compared 2.2 and 2.3: "better than 2.2, no blocker", and nine things to fix. All nine are done: the words on the tables did not say how big the bet must be, one person sold bets that could not be won, bonuses that work only on the machine did not say so, Vince sent you to closed tables, night 2 taught too much at once, GO HOME also ended the whole game, a vodka at the full bonus x6 was wasted, old pictures in the README, this file was missing.

## Not tested

- A real Windows computer, a real graphics card, frames per second, loading time.
- **How anything sounds.** Loudness was measured, nobody listened.
- Real mouse capture, gamepad, screens with 4K.
- Real players. The bots do not feel if a night is boring.
