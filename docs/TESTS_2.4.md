# Last Call 2.4: what was tested

29 December 2026, branch `casino/v2.4`, on a Linux computer without a graphics card and without speakers.

- `tools/tests/all.sh`: 25 of 25 pass. New: `bar24` (39 checks) covers what was found in 2.3.
- Pictures of every changed place were looked at: bar, free items, neon, darts, the board by the machine, the pay table with late-game sums.
- Darts (calculated): a click at a random moment hits the middle in 6 of 100 throws, a click at the right moment with 0.14 s of error in about 68.
- Balance, 4000 games, sensible bot, tables when short: a key in 47.2% without darts, 50.4% when the bullseye spin comes on 65 of 100 nights (chance error 0.8).

Not tested: a real Windows computer with a graphics card, how the dart sounds (chosen by length and loudness, nobody listened), real players.
