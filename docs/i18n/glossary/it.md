# Italian (it) glossary

Register: informal `tu`, imperatives (`SCEGLI IL TUO COLORE`, `GIRA`).
All msgstr in capitals with accented capitals `À È É Ì Ò Ù` (`PIÙ`, `METÀ`, `CITTÀ`); `È` for "è".

## Typography

- No space before `! ? :` (`TEMPO SCADUTO!`, `AUDIO: SÌ`).
- Apostrophe: typographic `’` (U+2019) everywhere (`D’ORO`, `L’USCITA`).
- Quotes (if ever needed): `“ … ”`.
- No space before `%`; layout spaces of the English kept as is.

## Terms

| English | Italian | Notes |
|---|---|---|
| SLIME | SLIME (masc., `LO SLIME`) | `PIÙ SLIME` |
| goo | BAVA | `SPARA BAVA`, trail descriptions |
| trail | SCIA (pl. SCIE) | `SCIA D’INCHIOSTRO`…; `SKIN GOO` = `BAVA IN TINTA` |
| chalice | CALICE | `CALICE TRANGUGIATO!` |
| tank (meter) | SERBATOIO | |
| ticket / TIX | TICKET (invariable) / TIX | `TIX` kept as the short unit |
| coin | MONETA | upgrades tab `SOLDI` (32 px tab) |
| maze | LABIRINTO | result buttons use `GIRO` (round): `NUOVO GIRO`, `STESSO GIRO` |
| level | LIVELLO; `L` / `LV` as in English | |
| floor (Descent) | PIANO | |
| pot | POSTA | (stake) `PIATTO` did not fit the 80 px pod |
| run (Descent) | PARTITA | `PARTITE PAGATE` |
| descent / descend | DISCESA / SCENDI | |
| boon | DONO (masc.) | as in Hades IT |
| heat | CALORE; pods `CAL.` | 50 / 52 px pods |
| hard mode | DIFFICILE / MODALITÀ DIFFICILE | |
| upgrades | POTENZIAMENTI; button `POTENZIA` | |
| hub | BASE | `ENTRA IN BASE`, `TORNA ALLA BASE` |
| randomizer | MODALITÀ CASUALE; `LABIRINTO CASUALE` | |
| seed | SEME | |
| skin | SKIN (fem., invariable) | `NUOVA SKIN`, `BLOCCATA` |
| jelly | GELATINA | `SKIN GELATINA` |
| hat | CAPPELLO | |
| paper | CARTA | |
| wheel / spin | RUOTA / GIRA, `GIRO` | |
| tailor | SARTO | |
| wardrobe | GUARDAROBA | |
| shop | NEGOZIO | |
| leap | BALZO | |
| glide | SCIVOLATA | |
| splat | SPLAT | |
| jump (touch button) | HOP | `TOCCA HOP`; keys list uses `SALTO (TIENI)` |
| assist | AIUTO | |
| practice | ALLENAMENTO | |
| medal | MEDAGLIA; BRONZO / ARGENTO / ORO | |
| dried up | RINSECCHITO | |
| cash out / bank | INCASSARE | |
| BACK | TORNA | `INDIETRO` is 44 px > 32 px |
| SETTINGS / OPTIONS / MORE | IMPOSTAZIONI / OPZIONI / ALTRO | |

Kept names: `SLIME TIME`, `INKKY`, `CHAMELEON`, `SLIMAKAZE`; pad / key names (`ESC`, `START`, `A`…).

## Doubts for a native reviewer

- Touch jump button `HOP` (tutorial keycap is 27 px; `SALTO` is 30 px), so hub prompts say `TOCCA HOP`.
- `common.back` = `TORNA` (`INDIETRO` too wide); `upgrades.tab_coins` = `SOLDI` (`MONETE` 36 > 32 px).
- `wheel.section.hats` `CAPPELLI` 46 > 44 px and `upgrades.tab_tools` `ARNESI` 34 > 32 px
  (translator comments `overflow:` in the .po).
- `NUOVO GIRO` / `STESSO GIRO` for NEW MAZE / REPLAY MAZE (`NUOVO LABIRINTO` is 84 px > 76 px).
- `POSTA` for the Descent pot; `VINCI {count} TIX` for "TIX AVAILABLE".
- Level names: `SEGRETE SCURE`, `MINIERE MUSCHIOSE`, `SANTUARIO SABBIOSO`, `CATACOMBE CUPE`,
  `OUBLIETTE D’OSSIDIANA` (loanword kept for the O-O alliteration), `VOLTA VULCANICA`.
- Tagline pun: `FUGGI DALLA NEBBIA / O SECCA NEL TENTATIVO` (after "morire nel tentativo").
- Ford joke: `(DEL COLORE CHE VUOI)`.
- Story lines: 1 `SU È DI LÀ`, 5 `UNO SLIME NELLA MELMA` (slime-in-slime pun lost), 7 `TREMOLA`.
- Boons / heat mods: `VESCICA DI SCORTA`, `BAVA AVIDA`, `LA NEBBIA MORDE`, `A TERRA`, `GARA`.
- `GOO NOSE` = `NASO DA BAVA`; `SECOND WIND` = `SECONDO FIATO` (pod `FIATO`); `WALL POWER` = `SFONDAMURI`.
- `skin.bubblegum` = `CHEWING GUM`; `paper.blueprint` = `CIANOTIPO`.

## Catch-up 2026-11-10 (terms added or corrected)

PAID RUN = a run that pays out tickets (never "paid for"); SLIMAKAZE dashes INTO a wall (not through it);
the hat wheel is now the PRIZE WHEEL. Training / coach lines wrap to two lines (`HUD.show_training_line`, 192 px).

| English | Translation | ctx |
|---|---|---|
| PRIZE WHEEL | RUOTA DEI PREMI | `hub.station.wheel` |
| SLIME SNIPER | SLIME CECCHINO | `ability.rifle.name` |
| GOO GRENADE | GRANATA DI BAVA | `ability.splat.name` |
| SLIME SENSE | SENSO DI SLIME | `ability.sense.name` |
| WALL DASH | SCATTO AL MURO | `ability.kaze.desc` |
| PAID RUNS {left}/{total} | PARTITE PAGATE {left}/{total} | `hub.portal.info` |
| LURKERS: ON | CREATURE: SÌ | `settings.lurkers.on` |
| RELAXED: ON | RELAX: SÌ | `settings.relaxed.on` |
| STREAK SAVED | SERIE SALVATA | `hub.prompt.daily_saved` |
| DAILY MAZE | LAB. DEL GIORNO | `hub.station.daily` |
| WEEKLY MAZE | LAB. SETTIMANALE | `hub.station.weekly` |
| BOARDS | CLASSIFICHE | `hub.station.boards` |
| SHOW GHOST | FANTASMA | `boards.ghost_on` |
| ACHIEVEMENTS | OBIETTIVI | `hub.menu.achievements` |
| FULL GAME | COMPLETO | `demo.full_game` |
| FULL GAME PREVIEW | ANTEPRIMA DEL GIOCO COMPLETO | `hud.area.preview` |
| COSMETICS | COSMETICI | `hub.station.wardrobe` |
| DYES | TINTE | `wheel.section.dyes` |
| SPLASHDOWN | SPLASH | `training.name` |
| TRAINING | ALLENAMENTO | `settings.training` |
| PAR {time} | PAR {time} | `hud.pod.par` |
