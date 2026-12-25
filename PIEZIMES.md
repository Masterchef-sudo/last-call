# LAST CALL - piezimes

Izlasi so pirms darba. Darba kartas beigas atjauno.
Atbildes lietotajam: latviski, isi, vienkarsi. Speles teksti: angliski, isi, vienkarsi vardi.

## Kur kas stav

| Kas | Kur |
|---|---|
| Spele datora | `C:\Users\serge\Documents\Mani projekti\Last Call` (LastCall.exe = 0.11) |
| Kods | GitHub `Masterchef-sudo/last-call` |
| Laba versija 0.11 | zars `main` |
| Iesakta versija 0.12 | zars `v0.12` (sis) |
| Itch lapa | https://masterchefss.itch.io/last-call (zip un bildes tur liek pats lietotajs) |

Dzinejs: Godot 4.5.1. Kods: `scripts/`. Palīgriki: `tools/` (speles exe tos nelietot).

## Ideja

Tumss pubs. Tu esi parada zurkai Vince. Griez 5 ruļļu automatu un katru nakti samaksa paradu.
Dzer, smēķē, taisi kandzu, spele ruleti, perc mantas ar sinergijam. Pec 5. nakts nebeidzas.

## Kas patik

- 0.9+ telpas stils ar trepem, iela aiz logiem, masinas, kas brauc garam
- azarts, sinergijas, milzigi skaitli, bet balanss
- klaviermuzika ar vel kadu instrumentu

## Kas NEPATIK (nedari ta)

- AI slop: kodā zīmētas ikonas vai tēli, "2 sekunžu Blender" lietas, izstieptas teksturas. Nem istus assetus no interneta
- balti papira kvadrati, daudz UI, daudz pogu un upgrade
- Vince runa par daudz; skanas, kas atkartojas; dzezs
- nudge, milziga gumijas pile, steampunk zurka
- nepalaid neko vina datora: dod tikai mapes celu Win+R

## 0.12: lietotaja saraksts (25.12.)

| # | Lieta | Stavoklis |
|---|---|---|
| 1 | Azartspelu zale aiz automata ejas | UZTAISITA, redzeta bildes. Telpa, biljards, rulete, automati, arkades, zilniece, kartis, neons |
| 2 | Viesim pie galda kermenis | Modeli gatavi (`g_oldman, g_doctor, g_collector, g_boss, g_soldier, g_gart`). NAV parbaudits, ka sez speles galda |
| 3 | Zurka bez steampunk | UZTAISITA: cepure, vilnas metelis, bez brillem. Ari zurkas bilde uz rulliem |
| 4 | Alus | Bildes gatavas: `assets/tex/beer_02,14,26,38,52.png`. NAV ielikts spele, tur vel vecais alus |
| 5 | Oranza kontura ap lietam | UZTAISITA, viena vieta redzeta (cigars). Jaapskata visas lietas |
| 6 | Kase pa labi | PABIDITA, bet zime "PAY" ir pa pusei zem kases un kase karajas pari malai. Jaizlabo |
| 7 | Glezna aiz TV | NONEMTA |
| 8 | Logu stikls tumsaks | IELIKTS (rain.gdshader `tint` 0.36), nav apskatits |
| 9 | Iela: tuksumi starp majam, bruģis, trotuars, detalas | NAV SAKTS. Modeli un teksturas jau ir |

## Kas vel jadara 0.12 (sada seciba)

1. ALUS. `main.gd` funkcija `pint()`: vecos glazes modelus nomainit pret plakni, kas skatas uz kameru.
   Bildes skaitlis = kameras leņķis uz leju grados, nem tuvako. Bilde rada 0.1067 x 0.200 m (ortho), glāzes vidus 0.0805 m virs bara.
   Plakni pavirzi ~4 cm uz kameras pusi, lai neieiet bara. Zem glazes mīksta ena. Plaknei `set_meta("cut", textura)`, tad kontura iet pa glazes malu. `gulp()` japarbauda.
2. KASE. Zime "PAY" priekša, kase pilnigi uz bara, nekam nepieskaras. `build_bar()`, `TILL_AT`, `TILL_SPOT`.
3. VIESI. Apskatit visus 7 pie galda (`GUEST_FIT`, `GUEST_AT`, `show_guest()`). Resnajam (`g_collector`) peleko T-kreklu tumsaku.
4. IELA. `build_street()`: `brickhouse, cityhouse, midwest, factory` tuksumos; `patterned_cobblestone` celam, `rectangular_paving` trotuaram; apmales, `streetprops` (konteiners, urnas, zimes, luksofors), `hydrant` (merogs ~0.15), vel stavosas masinas.
5. ZALE, sikumi: rozas arkades sans par spilgtu; uz zilnieces kastes rakstits ZOLTAR (aizsegt ar savu uzrakstu); gaisma pie sarkana paklaja par tumsu.
6. ACHIEVEMENTI. Pieliktas `pool`, `shark`, `fortune`, bet to bildes (`ball8`, `ball1`, `hand` failā goals.gd) NEEKSISTE: jaieliek istas, citadi izvelne var salūzt. Rezgim `panels.gd` `_goals` tagad vajag 8 rindas (24 gab.).
7. Biljarda noteikumi: likme 10% no nakts parada, melna bumba 3 sitienos = 2x, 2 speles nakti (`pool.gd`). Nav izspelets lidz galam. Balanss nav merits.
8. Versija `project.godot` -> 0.12, README, jaunas bildes.
9. Tests (skat. zemak), tad exe + zip.

## Ka testet

- Pirms bildem vai testa: `godot --headless --path . --import`
- Bildes: `tools/tests/run_shots.sh` (saliek `shots_base.gd` + `shots_body.gd`). Bez videokartes 5-10 min, laid fona un nelaid blakus neko smagu, citadi beidzas atmina. Celi skriptos jāpielago
- Pilna izspele: `tools/tests/playtest.gd`; pele un Esc: `mouse.gd`
- Pirms eksporta izdzes `test.gd` un `test.tscn`
- Kad labojumi gatavi: palaid 1 apaksagentu, kas parbauda speli un NEKO NEMAINA, lai atdod kludu sarakstu. Izlabo, parbaudi velreiz

## Eksports

- `tools/export_presets.cfg` ielikt projekta sakne. Exe jabut zem 400 MB (0.11 bija 390.7), citadi to nevar iekopet datora. Jaunajam teksturam importa `compress/mode=2`, lielajam `size_limit=512`
- `CREDITS.txt` jaliek zip klat. Katrs jauns modelis tur jaieraksta

## Darba kartiba

- Viena darba karta = viens cats, 3-5 lietas reize
- Pec katras labas versijas commit
- Skanas neviens AI nav dzirdejis, tikai merijis. Windows exe pirms atdosanas nav palaists

## 0.12 pec tam (idejas)

- Piķa galds zale ir tikai dekoracija; ari vecie automati un arkades
