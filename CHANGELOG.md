# Last Call: changes

## 2.4 (29 December 2026)

Things that were found while playing 2.3.

- **Price cards and signs on the bar** are boards now, with an edge and a foot. The long signs hung 8 cm in front of the bar in the air; now they are screwed to it.
- **The free item:** the orange line does not shine through the cards any more, and the items do not stand inside them.
- **LAST CALL** and **CASINO** are bent glass tubes on a tin box, not flat words on the wall.
- **Darts are back:** three a night. The dot moves with your hand, the dart goes where the dot is. The first bullseye of the night brings +1 spin. In 2.2 the dart flew to a random place, wherever you aimed.
- **Your items:** the sign on the bar and a new board by the machine show how many you have and may have. Look at an item of yours and it says what you get when you sell it.
- **A new game starts slower,** so you see the bar, and you always end up looking at Vince. Moving the mouse on the way turned you to the wall.
- The display of the machine keeps a space between $ and the number. $67 looked like 867.
- A bottle stood in the middle of the floor until you saw the Gambler for the first time. It is hers, and now it is in her hand.
- Bots: a player who hits the middle on two nights of three gets a key in 50 of 100 games instead of 47.

## 2.3 (29 December 2026)

The casino is now the centre of the rules, not only of the room. 2.2 stays as it was, on its own branch and in its own file.

### The casino
- **Tables pay in spins.** The first win of the night at the roulette and at the card table brings +2 spins for the machine (with the middle chip or a bigger one). Gold words on the felt say how much you must bet, and go dark when the spins are taken.
- **"Next win +3x" works everywhere.** The bonus from vodka, moonshine and cards also multiplies a win at a table.
- **The house gets braver.** The roulette takes half of the debt on nights 2 and 3, all of it on nights 4 and 5, and everything you own after night 5. The card table takes half of that. A blackboard at the entrance shows tonight's limits.
- **Short of money?** The game now tells you that the tables are open ("One red pays it"), and the till has a button TO THE TABLE.
- **Vince's bet**, from night 2. You have paid and there are spins left: show him three times the money when you go home and you start tomorrow with +3 spins. If not, he takes half.
- Tomorrow's debt stands under your money as soon as you are safe tonight. Going home early is worth 3% of the debt for every spin you leave.

### One card between two nights
- The fortune teller lays three open cards after every paid night. You take one, and it is the rule of the coming night: more spins for more debt, more rats for bigger wins, no tables for a smaller debt, and so on. Ten cards.
- This replaces the random events, the coin you had to throw, and the closed cards. The card of tonight stays in her window.
- The night begins where you stand: in the casino.

### People
- Four people instead of fourteen. Everybody has one job and his own place: the DEALER, the SMUGGLER (one closed box a night, from night 2), the LENDER (from night 3) and the GAMBLER (bets that you cannot do something, from night 4). One deal a night each, nobody walks away while you play. The night card says who is new.
- The Gambler never sells a bet that cannot be won any more, and small change on a table does not count for it.
- The character you can play called "The Gambler" is now "High Roller", so there are not two of them.

### One glass
- Everything you drink or smoke fills the glass, and the glass now says what it does: "9 / 14  wins +45%".
- The still opens on night 4, so night 4 has something new. A bottle has three uses instead of five.
- Your next win is full at x6. The bar tells you, and does not sell you another vodka for nothing.
- The double picture starts at glass 8, is half as strong, and almost disappears while you sit at the machine or a table.

### The machine
- **Real suspense.** The drum that decides something big turns longer and brakes slowly. In 2.2 the code for this did nothing.
- "SO CLOSE" only when bars, sevens or crowns were one picture away. In 2.2 it was on 97 of 100 lost spins.
- A click or Space hurries everything: lines, combos, counting, the roulette ball.
- What a win brings over the limit of the night goes into the jackpot and is not lost. The limits are twice as high.
- At the roulette the number comes at once when the ball lies still. In 2.2 you waited 2.2 seconds for it.
- Your smokes were three rectangles drawn in code. Now it is a picture of the pack from the bar with a number.

### Sound
- Five clear knocks for five drums, a heavier last one. Wins in steps: small is quiet, huge has a low hit and more coins.
- The pub and the hall sound different: own room tone, own echo, the record player far away behind the door.
- Two songs that their composer filed as jazz are gone. 30 to 70 seconds of quiet between songs.
- Winning the game no longer plays the sound of falling down.

### Balance (bots, see `docs/TESTS_2.3.md`)
- The debts are 16, 150, 1900, 17000 and 170000 (were 16, 190, 1700, 15000, 150000): the second night, when you see the roulette for the first time, is kinder, and the last two are harder, because the tables now help you more.
- Items follow the debt, and drinks a little too. In 2.2 they cost almost nothing from night 4.
- Money instead of the free item: 10% of the next debt (was 20%, which was always the best choice).
- LUCKY ELEPHANT pays only when the whole ball loses. In 2.2 a chip on all 37 numbers could not lose.
- Vince makes his deal at any glass.

### Repaired
- Main menu while the ball rolls lost a win or gave a lost bet back.
- A crash while saving could delete all keys and upgrades. The game now writes a second file first and keeps the last good one.
- The sheet on the roulette said "Night 3", but it opens on night 2.
- Holding Space for 25 seconds could unlock the game in the middle of a spin.
- Moonshine could end the night without a warning.
- Passing out could be undone by closing the game. Quit and Continue gave the small rat's money again.
- The game lowered your graphics setting at every start on slower screens.
- PLAY asks once before your old game is gone.
- From night 5 the button that ends the whole game is called LEAVE FOR GOOD. In 2.2 it had the same words as going home for the night.
- Old words "Health" and "Drunk" are gone. $1000M is $1.00B. One way to write a bonus: x4.
- Textures of people and hands take 19 MB instead of 124 MB of graphics memory (calculated from the files, not measured on a graphics card).

### Removed, and why
- 7 guests and 3 regulars: statues with one-line jokes, two rooms away from the game.
- Random events, bonus goals of the night, the skeleton's bet: three systems that did what one card and one gambler do better.
- The machine that asked questions three times a night: it stopped the game.
- Cigar, selling bottles, throwing coins and darts for money: they were worth nothing or doubled something else.

### File
- Windows program: 342 MB (2.2 was 388 MB).

### Saves
- Keys, cheese, upgrades and achievements from 2.2 stay. A game in progress from 2.2 can be continued: things that are gone are taken out, and money that was in a bet comes back.
