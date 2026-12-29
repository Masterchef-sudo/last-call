# LAST CALL - piezimes

Izlasi so pirms darba. Darba kartas beigas atjauno.
Atbildes lietotajam: latviski, isi, vienkarsi. Speles teksti: angliski, isi, vienkarsi vardi.
Vecaku versiju sikumi (0.12 - 2.2) ir git vesture: `git show casino/rc3:PIEZIMES.md`

## Kur kas stav

| Kas | Kur |
|---|---|
| Spele datora | `C:\Users\serge\Documents\Mani projekti\Last Call`. Jaunakais: `Last Call_v2.4.exe`. Katra versija savs fails, vecos neparrakstit |
| Kods | GitHub `Masterchef-sudo/last-call` |
| Jaunakais kods | zars `casino/v2.4` (2.4). `casino/rc4` = 2.3, `casino/rc3` = 2.2, neaiztikt. `v2` neaiztikt un neko tur nesapludinat bez atlaujas |
| Itch lapa | https://masterchefss.itch.io/last-call (zip un bildes tur liek pats lietotajs) |
| Kas mainijas | `CHANGELOG.md`, testi: `docs/TESTS_2.3.md` |

Dzinejs: Godot 4.5.1. Kods: `scripts/`. Paligriki: `tools/` (speles exe tos nelieto).

## Ideja

Tumss pubs. Tu esi parada zurkai Vince. Griez 5 rullu automatu un katru nakti samaksa paradu. Pec 5. nakts nebeidzas.
GALVENAIS IR KAZINO: ar to japrogrese.

| Nakts | Kas jauns |
|---|---|
| 1 | automats, bars, mantas |
| 2 | rulete (limits 50% parada), zilnieces karts, kontrabandists, Vinsa deribas |
| 3 | blekdzeks (25%), aizdeveja |
| 4 | kandzas aparats, galdi nem dubulti (100% / 50%), spelmane |
| 5 | CROWN, atslega |
| 6+ | galdiem nav limita, parads aug atrak |

Viens noteikums dzerieniem un smekem: viss lejas viena glaze. Jo pilnaka, jo lielaki laimesti. Pilna = nakts beigusies.

## Kas patik

- telpas stils ar trepem, iela aiz logiem, masinas, kas brauc garam
- azarts, sinergijas, milzigi skaitli, bet balanss
- klaviermuzika ar vel kadu instrumentu
- kvalitate, nevis funkciju daudzums

## Kas NEPATIK (nedari ta)

- AI slop: koda zimetas ikonas vai teli, "2 sekunzu Blender" lietas, izstieptas teksturas. Nem istus assetus no interneta
- balti papira kvadrati, daudz UI, daudz pogu un upgrade saraksti
- Vince runa par daudz; skanas, kas atkartojas; dzezs
- nudge, milziga gumijas pile, steampunk zurka
- lietas palaist vina datora: dod mapes celu Win+R

## Gaida lietotaja izveli

- **Vinsa modelis**: jaunu nelikt bez vina izveles (ieprieksejie 3 varianti nepatika)
- Dalai veco skanu (kops 0.6) nav pierakstita avota lapa, saraksts `CREDITS.txt` pie "Open question". Pirms Steam atrast vai nomainit

## 2.4 (29.12., zars `casino/v2.4`): ko sergejs atrada 2.3

- Zimites un plaksnes: `note3` taisa delki ar malu (`scripts/signs.gd` `slab`), `on_foot` tai pieliek kaju. Nekad vairs plakans QuadMesh gaisa. Letes mala ir pie x = 4.25, 8.5 cm augsta
- Neons: `neon_sign` main.gd, `tubes` signs.gd (burti L A S T C I N O, citi japieliek `LETTERS`)
- Katrai kartitei ir zala kopija slani `GHOST_LAYER`, lai oranza linija nespid cauri
- Pudele uz gridas: stavosa cilveka pudelei nebija vietas, kamer vinu neredz (0,0,0). `in_hand` patron.gd
- Skautrinas: `dart_aim`, `throw_dart` main.gd; `darts`, `dart_won` rules.gd (saglabajas)
- Mantu skaits: `room()` main.gd, delkis `slots_l` pie automata
- Sakuma celojums: `coming_in`, peles kustiba to vairs nepagriez
- Tests: `tools/tests/bar24.gd`

## 2.3 (29.12., zars `casino/rc4`)

Komanda: dizains, kods, QA, vizualais, audio, ekonomika, GitHub izpete, neatkarigs kritikis. Galvenais atrastais:

- Rullu "spriedze" nestradaja: `slow()` tika izsaukts, kad rullis jau bija apstajies. Tagad cels ir garaks jau sakuma (`tease()` rules.gd, `pull()` main.gd, `brake` reel.gd)
- "SO CLOSE" bija 97% zaudejumu. Tagad tikai BAR, 7 un kronis (`near_big()`)
- 59% griezienu notika, kad parads jau samaksats. Tapec: rits parads zem naudas, Vinsa deribas (`pledge`), galdi dod griezienus
- Mantas no 4. nakts maksaja 0.1% parada. Tagad cena iet lidzi paradam (`item_scale()`)
- Kritikis: ekrana noteikumiem jabut istajiem. Mazais zetons nedod griezienus un neskaitas deribas, tapec videjais ir izvelets jau sakuma un summa ir uzrakstita
- ELEPHANT ar zetonu uz visiem 37 skaitliem nevareja zaudet

Kur kas ir koda:

| Lieta | Kur |
|---|---|
| Karts starp naktim | `FATES`, `deal_fates`, `take_fate` rules.gd; `read_fate` main.gd; `seer.gd` tikai rada |
| Cilveki | `PEOPLE`, `job`, `take_job`, `BETS`, `note` rules.gd; teksti un vietas `people.gd` |
| Galdu nauda | `table_max`, `chip`, `bj_chip`, `table_bonus`, `table_spins`, `ball_result`, `ball_pay`, `bj_end` rules.gd |
| Vinsa deribas | `can_pledge`, `pledge_target`, `pledge_end` rules.gd; `pay`, `pledge_scene` main.gd |
| Nakts seciba | maksa -> bezmaksas manta (`gift`) -> nakts gramata -> 3 kartis (`reading`) -> nakts sakas kazino |
| Skanas | kopnes Master, Sfx, Music, Radio, Room (atbalss), Bed (fons). `TRIM` izlidzina ierakstus. Jaunas taisa `tools/make_sounds.py` |
| Saglabasana | `put_file`: raksta `.new`, veco patur ka `.old`. `restore()` izmet nezinamas lietas. `run.dat` "v": 23 |

- Izmests: 7 viesi, 3 pastavigie, notikumi, nakts bonusi, automata jautajumi, cigars, pudelu pardosana, monetas mesana, skautrinas par naudu
- `hud.held` un `purse()` palikusi no vecajiem automatiem, netrauce

## Ka testet

- Pirms bildem vai testa: `godot --headless --path . --import`. Pec jauna `class_name`: `godot --headless --path . --editor --quit`
- Viss uzreiz: `tools/tests/all.sh <projekts>`; viens: `tools/tests/play.sh <projekts> <tests>`. Tagad tests BEIDZAS AR KLUDU, ja ir FAIL, STUCK, HANG, SCRIPT ERROR vai laiks beidzas
- Boti: `godot --headless --path . -s res://scripts/sim.gd -- <skill|tables|cards|pledge|runs|items|combos|endless> 0 1`. Bez argumentiem tikai pasaka, ka lietot
- Bildes: `tools/tests/shots.sh`. Bez videokartes pirma bilde pec 6 min, tad 1 min katra, vajag ap 5 GB atminas. Viens renders reize
- Programmatiska Vulkan bildes ReflectionProbe var but melns: tas ir datora, ne speles vaina
- Wine darbojas tikai ar tiru vidi: `env -i PATH=/usr/bin:/bin HOME=... WINEPREFIX=... wine exe --headless`
- Skanas neviens AI nav dzirdejis, tikai merijis

## Eksports

- `tools/export_presets.cfg` ielikt projekta sakne. Exe jabut zem 400 MB
- Pec jauniem modeliem: `python3 tools/shrink.py` un imports
- `python3 tools/check_build.py "<exe>"` parbauda, kas ir ieksa
- Zip: exe + `CREDITS.txt`, `LICENSE`, `THIRD_PARTY_LICENSES.txt`. Katrs jauns modelis jaieraksta CREDITS

## Darba kartiba

- Viena lieta = viens cats, pirms darba skaties, vai GitHub nav jaunu zaru
- Pec katras labas versijas commit
- Pirms darba atrod 3-8 GitHub skillus, salidzini, labako ieliec skila `speles-bez-slopa`
- Beigas 1 neatkarigs agents, kas tikai parbauda
- Septini agenti reize iztere 5 stundu limitu ap 1,5 stundas. Labak 2-3 reize
