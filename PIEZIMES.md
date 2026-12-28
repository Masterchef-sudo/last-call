# LAST CALL - piezimes

Izlasi so pirms darba. Darba kartas beigas atjauno.
Atbildes lietotajam: latviski, isi, vienkarsi. Speles teksti: angliski, isi, vienkarsi vardi.

## Kur kas stav

| Kas | Kur |
|---|---|
| Spele datora | `C:\Users\serge\Documents\Mani projekti\Last Call`. Jaunakais: `Last Call_v2.2.exe`. Katra versija savs fails |
| Kods | GitHub `Masterchef-sudo/last-call` |
| Jaunakais kods | zars `casino/rc3` (2.2). `v2` neaiztikt un neko tur nesapludinat bez atlaujas |
| Itch lapa | https://masterchefss.itch.io/last-call (zip un bildes tur liek pats lietotajs) |

Dzinejs: Godot 4.5.1. Kods: `scripts/`. Paligriki: `tools/` (speles exe tos nelieto).

## Ideja

Tumss pubs. Tu esi parada zurkai Vince. Griez 5 rullu automatu un katru nakti samaksa paradu.
Dzer, smeke, taisi kandzu, spele ruleti un blekdzeku, perc mantas ar sinergijam. Pec 5. nakts nebeidzas.
GALVENAIS IR KAZINO: ar to japrogrese. Galdi atveras pa vienam: automats 1., rulete 2., blekdzeks 3. nakti.

## Kas patik

- 0.9+ telpas stils ar trepem, iela aiz logiem, masinas, kas brauc garam
- azarts, sinergijas, milzigi skaitli, bet balanss
- klaviermuzika ar vel kadu instrumentu
- teksturas (0.12 teica: patik, bet var uzlabot)

## Kas NEPATIK (nedari ta)

- AI slop: koda zimetas ikonas vai teli, "2 sekunzu Blender" lietas, izstieptas teksturas. Nem istus assetus no interneta
- balti papira kvadrati, daudz UI, daudz pogu un upgrade
- Vince runa par daudz; skanas, kas atkartojas; dzezs
- nudge, milziga gumijas pile, steampunk zurka
- (27.12. pats paludza atvert speli datora; citadi dod mapes celu Win+R)

## 0.13 (27.12., lietotaja saraksts)

- "NPC un kazino nakamaja diena nestrada": pec samaksas spele gaida, kamer panem bezmaksas mantu no bara, un viss cits klusedams bija izslegts. Tagad mantas izgaismotas, zime FREE ITEM, norade ekrana, un klikskis jebkur citur aizved pie bara
- Saglabasana atceras so posmu (`gift`, `gifts`, `paid_night` faila rules.gd): atslegu, sieru un dzeramnaudu vienu nakti dod tikai reizi
- Viesi: ja nevar, pasaka kapec. Skelets pienem ari mazaku likmi un pedejo griezienu
- Kandzas kartite pie aparata (`still_card`), ar pudeli roka saraksts pa kreisi (`bottle_help`)
- Griezieni: liels skaitlis augsa pa labi un uz SPIN pogas, kamera tuvak rulliem
- Health un drunk: `_gauge` faila hud.gd, bildes no menu.png. Redzami tikai, kad ir ko teikt
- Bars divas dalas: ITEMS (paliek) un EVERY DAY (izlieto); tas pats izvelnes cilne Items. Bildes: `tools/goods_icons.gd`
- Ruletes skana no istiem ierakstiem: `tools/roulette_sound.py` (sitieni sakrit ar bumbinas lecieniem)
- Zaudejot, mantu izveles kartitem ir bilde un apraksts (`keep_cards`)
- Testi: `play.sh <projekts> hover` (viss reage uz krustinu, viesi, bezmaksas manta), `gift_save` (iziet un Continue)

## 0.14 (27.12., "uztaisi to par istu indie speli")

- Maksasana: monetas lido uz kasi, parads kust, zimogs PAID, Vince pasaka vienu teikumu par to, ka tu samaksaji (`pay_show`, `paid_line`)
- Darijums: reizi spele, ja ir vismaz puse no parada (1.-4. nakts). Vince panem visu naudu, labako mantu, 3 health, rit +25% (`can_beg`, `beg` rules.gd; `deal` main.gd)
- "Last call": pie 2 griezieniem zvans un lampas nomirgo (`last_call`). Ja naudas nepietiek, bars satumst (`gloom`, `trouble`)
- Starp naktim melns ekrans ar nakts gramatu (`read_book`), klikskis izlaiz
- Automats: atra rulla bildes ir izpludinatas (`symbols_blur.png`), zaudejusas bildes satumst, BIG WIN / HUGE WIN / NEW BEST, skaitisanu var izlaist ar Space, "SO CLOSE" bilde nomirgo
- `party()`: lampas, neons, cilveki un klusaka muzika pie liela laimesta
- Mantas uzlabotas: nag, glasses, bulb, alarm, apple, medkit, can, elephant. Zils = rare, oranzs = legendary. COMBO zimogs
- Beigu ekrans: naktis, viens padoms (`lose_tip`), "Play again"
- Iestatijums "Shake, flash" izsledz kratisanu un zibsnus
- Boti (900 speles, normals): zaude 1. nakti 3% (bija 12%), tiek lidz atslegai 44% (bija 37%)
- Labota kluda: pec ruletes laimesta automata monetas bira pie ruletes
- Tests: `play.sh <projekts> night`

## 0.13.1 = 0.13 + 0.12.2 (27.12.)

- 0.12.2 tika taisita citur un nebija GitHub; tas kods atjaunots no 0.12.2 exe (atskiras tikai casino.gd un coins.gd)
- Vecajiem automatiem zale griezas isti rulli un kustas svira (`cut_slot()` casino.gd: rulli izgriezti no pasa modela). Rulli rada tiesi to, ko samaksa (`Coins.stops`), linija ir pie bultinam uz korpusa
- Ja pirmie divi rulli sakrit, tresais griezas ilgak. Izmaksa ta pati: 92%. "3 sevens" tagad ir "3 bars", jo septitnieku uz ruliem nav

## 0.12: kas izdarits

| Lieta | Stavoklis |
|---|---|
| Azartspelu zale | gatava. MADAME RATTI zime ZOLTAR vieta, gaisma pie sarkana paklaja |
| Vecie automati zale | strada (`coins.gd`): 2% no parada, atdod 92%, kopa 12 monetas nakti (v1: ar isti rulli, svira, monetas lodzina) |
| Biljards | likme 10%, melna 3 sitienos = 2x, 2 speles nakti. Boti: neuzmanigs 17%, normals 50-54%, eksperts 78% |
| Alus | jauna glaze (`pint.gd`): 5 bildes, vienmer skatas uz kameru |
| Kase | pilniba uz bara, atvilktne ciet, zimite PAY tada pati ka precem |
| Viesi pie galda | visi 7 apskatiti. Oranza linija vairs neiet cauri galdam (`ghost.gdshader`) |
| Iela | majas tuksumos, brugis, trotuars, apmales, luksofors, atkritumi, 7 stavosas masinas, pelkes |
| Logi | rain.gdshader `tint` 0.32 (0.36 bija par tumsu) |
| Muzika | 8 dziesmas (4 jautras iznemtas, 4 tumsakas klat), viens skalums, 6-20 s klusuma starp tam |
| Skanas | biezakajam 3-4 varianti; lietus pie logiem; piano atslegai ista nots |
| Achievementi | 24 gab., visiem ir bildes |
| Bezmaksas griezieni | ne vairak ka 30 nakti (`FREE_MAX`), citadi ar kruasanu un pilu nakti nakts nebeidzas |
| Saglabasana | pec katra grieziena, ari ar "Quit game" un aizverot logu |
| Sienas zale, kandzas aparats, kartes simboli | salaboti pec parbaudes |

## 0.12.1 (lietotaja kludas, 25.12. vakars)

- Pipejot rulli no jauna, vecas linijas vairs nemaksa atkal. Katra linija viena grieziena samaksa ne vairak ka savu labako vertibu, labaka linija piemaksa starpibu (`paid` faila rules.gd). Tas pats pilem, zurkam un jackpot
- Mantas uz bara un plauktiem stav ar apaksu uz koka (`stand()`), agrak 6 mantas grima ieksa
- Viesiem bez kajam ielikti biksu modeli (`legs()`), Pete rokas vairs nekaras lidz gridai
- Tests: `play.sh <projekts> items`

## 0.12.2 (27.12.)

- Vecajiem automatiem zale griezas isti rulli un kustas svira (v1 to aizstaj ar `oldslot.gd`). Rulli rada tiesi to, ko samaksa (`Coins.stops`), linija ir pie bultinam uz korpusa
- Ja pirmie divi rulli sakrit, tresais griezas ilgak. Izmaksa ta pati: 92%. "3 sevens" tagad ir "3 bars", jo septitnieku uz ruliem nav
- Draugs QUINN666 ir uzaicinats GitHub repo

## 0.12.3 (27.12.)

- Galvena izvelne: lietotajam nepatika pogas un parak daudz teksta. Galvena poga ir emaljas zime (`plate.png`, izgriezta no CLOSED zimes ar `tools/plate.py`), parejas ir tikai lieli vardi bez linijam
- Izmests: apakstitrs, siers, lielakais laimests, "opens". Palika atslegas un "Best: night N". Atslegu paskaidrojums redzams jaunam speletajam vai uzbraucot ar peli
- Bultinas un Enter strada izvelne. Tests: `play.sh <projekts> menu_test`

## v2 (27.12. vakars, "deep development pass")

- v1 un 0.14 sapludinati viena spele (zars `v2`). Turpmak: **viens cats = viena spele**, pirms darba skaties, vai GitHub nav jaunu zaru
- Pastavigie viesi (`people.gd`, `patron.gd`): 7 cilveki no Microsoft Rocketbox ar istam cilveku kustibam. Dzer, skatas uz tevi, plauks pie liela laimesta. Katru nakti citi (`tonight()`), izvelne visi. Klikskis = viens teikums, bieze padoms. Jaunus taisa `tools/blender/people.py`
- Kustibas ir tikai `p_fisher.glb` (virieti) un `p_lady.glb` (sievietes), parejie tas aiznemas
- Rokas uz galda: musu mebeles ir augstakas par ieraksta galdu, `hands()` pacel plaukstas. Augstumus skaties `SPOTS`
- Monetu tekne (`tray.gd`): katrs laimests iekrit teknee zem automata un paliek lidz rita. Lielam laimestam kamera noliecas uz tekni (`glance("payout")`)
- Svira un rulli: rulli sak griezties, kad svira ir leja, viens pec otra, ar mazu ievilkumu atpakal
- Skanas: liels laimests bija klusaks par kases aparatu (merits), tagad ir skalakais. Monetu skana sakas ar monetam, ne pec tam
- Pazinojumi par sasniegumiem gaida, kamer rulli griezas vai ir atverta izvelne. Pie automata zinas ir apaksa, ne virsu tabulai
- Rokas ari pie ruletes (zetons, rats), makso no plaukstas, sniedzas pec mantam (`reach()`)
- Zilnieces kartis tagad ir `rules.gd` (`deal_cards`, `take_card`), tapec boti tas parbauda: `sim.gd -- cards 0 1`. Bez vinas 44% tiek lidz atslegai, ar vinu 49%
- Balanss: STOPPED WATCH +4 griezieni, CHEAT CODE katrs 3. (bija vajaki par RARE mantam). Kartis MAGICIAN, WHEEL, DEATH stiprakas
- Iela ir atseviska faila `street.gd` (main.gd par 330 rindam isaks). Izmests nelietots modelis blackjack
- Parbaudijums (28.12.) atrada 13 lietas, visas izlabotas. Svarigakas: veca automata laimestu pateica, pirms rulli apstajas (`purse()`); izejot uz izvelni grieziena vidu, slikts grieziens pazuda (`spin_end()` tagad pagaida lidz beigam); ar OLD GLASSES retak naca viesi; zales neons pie liela laimesta nemirgoja (pazuda, sapludinot)
- Oranza linija ap cilvekiem neiet cauri galdam: `hide`, `hide_y`, `disc` faila people.gd, `ghost.gdshader`
- Cilvekiem plaukstas bija pagrieztas nepareizi un meitenei pudele bija vedera (`world_hand()`): izlabots, tests `regulars` to tagad mera. Matu baltie plankumi bija lampas atspidums (`metallic_specular`)
- Exe izmers: ar visiem cilvekiem bija 410 MB, tapec 17 mazu prieksmetu bildes ir 512 px un Vince reljefs 1024 px. Tagad 397 MB, tuvu robezai: nakamajam modelim vispirms atbrivo vietu
- Margas un bars aizsedz oranzo liniju: melna forma, ko redz tikai maska (`mask_wall()` main.gd)
- DEATH karts tagad nem 1 health (ar 2 to nemt nebija verts, boti)
- Testi: `regulars` (cilveki, tekne), `small` (si parbaudijuma kludas), `pace` (cik sekundes ilgst grieziens)

## v1 (26.12. vakars, lietotaja saraksts)

- **Vecos failus neparrakstit.** Katra jauna versija ir jauns fails: `Last Call_v1.exe`, `Last Call_v2.exe` utt.
- **Pirms darba atrod 3-8 GitHub skillus, salidzini, no tiem viens kopigs skils** (lietotaja skils `speles-bez-slopa`), tad uzlabo speli
- Kermenis: `me.gd` + `limb.gd` (IK roka). Kajas redz, kad skaties leja. Roka stav uz sviras, spiez pogas, tur cigareti un glazi, met monetu
- Vecie automati: `oldslot.gd` + `coins.gd`. Apsedies, svira, 3 isti papira rulli. Laimests = ka uz automata uzdrukatas tabulas. `Coins.stops()` vienmer izvelas bildes, kas so laimestu tiesam rada
- Zilniece: `seer.gd`. Dziva sieviete aiz stikla, 3 taro kartis (1909). Pirma ir atverta: nem to vai risko ar aizvertu. 12 kartis
- Dzerusam roka trapa slikti: `toss.gd`, `miss()` no 3 dzerieniem, lidz 70%. Moneta krit uz gridas, to var pacelt
- Test mode: poga sakuma ekrana, F1 panelis, F2 bilde + teksts mape `test_reports`. Isto saglabajumu neaiztiek (`testmode.gd`)

- Izvelnes jaunais izskats no 0.12.3 paturets, klat vards "Test mode"
- Parbaudei: programmatiska Vulkan bildes reizem ir melni laukumi (zales ReflectionProbe). Ta bija ari 0.12.1; uz istas videokartes nav redzets. Bildem to paslepj (`shots_body.gd`), bet, ja lietotajs redz melnus laukumus zale, vaina ir tur

## Ka testet

- Pirms bildem vai testa: `godot --headless --path . --import`
- Bildem vajag Vulkan: `apt-get install mesa-vulkan-drivers`, citadi izskats nav ists
- Bildes: `tools/tests/shots.sh <projekts> <body.gd> <mape>` (paraugs `shots_body.gd`). 6 bildes = 5-10 min. Viens renders reize
- Izspele: `tools/tests/play.sh <projekts> playtest` (7 naktis, 1 min); ari `hall_test`, `testmode_test`, `continue`, `items`, `glass`, `blackjack`, `cards_rules` (bez grafikas, ar -s); pele un Esc: `mouse.gd`
- Pirms eksporta izdzes `test.gd` un `test.tscn`
- Kad labojumi gatavi: palaid 1 apaksagentu, kas parbauda speli un NEKO NEMAINA, lai atdod kludu sarakstu. Izlabo, parbaudi velreiz

## Eksports

- `tools/export_presets.cfg` ielikt projekta sakne. Exe jabut zem 400 MB, citadi to nevar iekopet datora
- Pec jauniem modeliem palaid `python3 tools/shrink.py` un importu: tas samazina reljefa teksturas (0.12 bez ta bija 502 MB)
- `CREDITS.txt` jaliek zip klat. Katrs jauns modelis tur jaieraksta

## Darba kartiba

- Viena darba karta = viens cats, 3-5 lietas reize
- Pec katras labas versijas commit
- Skanas neviens AI nav dzirdejis, tikai merijis. Windows exe pirms atdosanas nav palaists

## Idejas pec 0.12


## 2.1 RC1 (28.12., zars `godot-mcp`)
- Zinas pie automata stav zem pogam, skaitli iet istajos ekrana sturos (4:3, 21:9), izvelnes laika skaitlus neredz
- Grieziens atkal atrs (`pace`: 46-48 minute). Aizverot logu grieziena vidu, grieziens skaitas (`end_now()`)
- Testi: `soak` (8 speles pec kartas, atmina). MCP: aina `tools/tests/mcp_play.tscn`, atskaite `docs/RELEASE_RC1.md`

## 2.1 RC2 (28.12., zars `polish/rc2-graphics`, pirms ta `polish/rc1-cleanup`)
- Traipi un nodilums: `dirt.gd` (Decal mezgli, izslēdzas zemajā grafikā, izņemot svarīgākos). Bildes taisa `tools/dirt.py` no ambientCG un Poly Haven (CC0)
- Kroga sienas: tumši zaļš lupains krāsojums (bija betons). Automāta rāmis, slieksnis, zelta līnijas: vecs misiņš (`old_metal()` main.gd)
- `post.gdshader`: ēnas vēsas, lampas siltas, ļoti smalks grauds. Agrāk viss bija viens oranžs tonis
- Neons ar fontu Tilt Neon: gaišs vidus, sarkans stikls (`light_neon()`)
- Svešie zīmoli nost: `tools/labels.py` maina etiķeti bildē UN .glb failā (degvīns, mūzikas automāts, cigārs)
- Vieta exe failā: arcade1 un g_bones reljefa kartes ir 256 px
- Bildēm ātrāk ir viena dzīva spēle (MCP), nevis `shots.sh`: katrs jauns starts bez videokartes ir 4-8 min

## 2.2 (29.12., zars `casino/rc3`)

- Zurkas: 3+ blakus strada jebkura vieta (no kreisas zog 30%)
- Zilniece: kartis paliek, lidz noklikskini. Patafons stav uz mucas
- Ara: biljards, 3 mazie automati, arkades kastes. Vecas sadalas augstak par tiem vairs neder
- Health + Drunk = viena glaze (14, nakti iztuksojas 8). Pilna = atslegsies, nakts beigta, japarekinas ar Vinsu
- Roka pie sviras tur bumbu no augsas
- Blekdzeks zales vida (`blackjack.gd`, noteikumi `rules.gd` bj_*): Hit/Stand/Double, dileris stav uz 17, 3:2, 5 rokas nakti,
  likme lidz 25% no parada (ar 50% spele botiem kluva par ~10% vieglaka)
- Gaida lietotaja izveli: Vinsa modelis (3 varianti), mazo automatu vieta (A skrejiens / B rats / C nekas)
- Jauns Godot projekta atverums: pec jauna `class_name` vajag `godot --headless --path . --editor --quit`, citadi testi neredz klasi
