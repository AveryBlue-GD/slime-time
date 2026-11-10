# Hindi (hi) glossary

Standard everyday game Hindi in Devanagari. Informal `तुम` register; buttons use the `-ओ` imperative
without a pronoun (`खेलो`, `घुमाओ`, `कूदो`). Common gaming loanwords are written in Devanagari
(`लेवल`, `स्किन`, `अपग्रेड`, `हब`, `रन`, `सीड`, `बेस्ट`). Western digits. Full stop `।` only in the
story one-liners; UI labels have no full stop. Plurals: form 0 = 0 and 1, form 1 = 2 and up.
Widths measured with the real chain (slimy font 8 px + Noto Devanagari fixed 14 px / 18 px titles):
no string over its budget.

## Kept names (transliterated)

| English | Hindi |
|---|---|
| SLIME TIME | SLIME TIME (Latin, logo) |
| INKKY | इंक्की |
| CHAMELEON | कैमेलियन |
| SLIMAKAZE | स्लाइमाकाज़े |

## Terms

| English | Hindi | Note |
|---|---|---|
| slime | स्लाइम | also the meter resource |
| goo | चिपचिप | trail / shots |
| chalice | प्याला | CHALICE CONSUMED = प्याला गटक लिया! |
| meter | मीटर | |
| ticket / TIX | टिकट | TIX also टिकट (short enough) |
| coin | सिक्का / सिक्के | |
| maze | भूलभुलैया (obl. pl. भूलभुलैयों) | |
| random maze | रैंडम भूलभुलैया | |
| randomizer | रैंडमाइज़र | |
| level | लेवल | LV / L kept Latin as units |
| floor | मंज़िल | |
| hard / hard mode | हार्ड / हार्ड मोड | |
| heat | हीट | |
| upgrade | अपग्रेड | |
| tools (tab) | टूल | औज़ार did not fit 32 px |
| hub | हब | |
| descent | गहराई | DESCEND = नीचे चलो |
| pot | पॉट | गुल्लक was nicer but did not fit the HUD pod |
| cash out | भुनाओ | CASHED OUT = भुना लिया |
| paid runs | इनामी रन | HUD pod: इनामी {slot}/{total} |
| run | रन | |
| boon | वरदान | |
| bounty | इनाम | |
| practice | अभ्यास | |
| skin / skins | स्किन / स्किनें | |
| jelly skin | जेली स्किन | |
| hat / hats | टोपी / टोपियाँ | |
| hat wheel / prize wheel | टोपी पहिया / इनामी पहिया | SPIN = घुमाओ, a spin = घुमाव |
| shop | दुकान | |
| tailor | दर्ज़ी | |
| wardrobe | अलमारी | |
| trail | लकीर | |
| paper | कागज़ | |
| leap / jump | छलांग / कूदो | |
| glide | फिसलन | |
| splat | छपाक | |
| fog | कोहरा | |
| dried up | सूख गए | |
| best / record | बेस्ट / रिकॉर्ड | |
| medal bronze/silver/gold | कांस्य / रजत / स्वर्ण | |
| attempt | कोशिश | |
| assist | मदद | |
| seed / save code | सीड / सेव कोड | |
| locked | लॉक | |
| max / maxed | मैक्स | |
| ON / OFF | चालू / बंद | |
| BACK | वापस | |
| pause | पॉज़ | |

## Doubts for a native reviewer

- `title.tagline` "ESCAPE THE FOG / OR DRY TRYING" = `कोहरे से निकलो / या कोशिश में सूख जाओ` (echoes "die trying"; is the joke clear?).
- `result.chalice` `प्याला गटक लिया!` (gulped the chalice) for CHALICE CONSUMED.
- Level names: alliteration kept where natural (`काल कोठरी`, `काई की खदानें`, `डूबा देवस्थान`, `काले काँच की कोठरी`, `कब्रों की कंदराएँ`, `क्रिस्टल कंदराएँ`); `रेतीला देवालय` (Sandstone Sanctum) and `ज्वालामुखी तहख़ाना` have none.
- Story lines 2, 4, 7, 8, 10 are free transcreations (e.g. 7 `स्लाइम काँपता नहीं। थिरकता है।`, 8 `तुम्हें कोई नहीं भूलेगा।`).
- `workshop.nose` GOO NOSE = `चिपचिप नाक` (no pun); GLIMMERS = `चमक` (same word as GLOW TRAIL `चमक लकीर`).
- Skins: LIME = `हरा नींबू` vs LEMON = `नींबू`; CRIMSON = `किरमिज़ी` (may be unfamiliar to kids; `गहरा लाल` is the plain option).
- Heat mods: FOG BITES = `कटखना कोहरा`, GROUNDED = `ज़मीन से बँधे`.
- "ANY COLOR YOU LIKE" (Henry Ford joke) = `जो रंग चाहो`; the reference is lost in Hindi.
- `hub.station.quit` `बाहर जाओ` vs the dialog button `छोड़ो`.
- `wheel.won` written as `जीत लिया: {name}!` to avoid gender agreement with the hat name.
- `pot` = `पॉट` everywhere (loanword) only because `गुल्लक` overflowed the 80 px HUD pod.
- hi: `skins.wearing` (पहनी है) is feminine (a topi) but is also shown for trails; a native should pick a neutral form (fix pass F4 note).

## Catch-up 2026-11-10 (terms added or corrected)

PAID RUN = a run that pays out tickets (never "paid for"); SLIMAKAZE dashes INTO a wall (not through it);
the hat wheel is now the PRIZE WHEEL. Training / coach lines wrap to two lines (`HUD.show_training_line`, 192 px).

| English | Translation | ctx |
|---|---|---|
| PRIZE WHEEL | इनामी पहिया | `hub.station.wheel` |
| SLIME SNIPER | स्लाइम स्नाइपर | `ability.rifle.name` |
| GOO GRENADE | चिपचिप ग्रेनेड | `ability.splat.name` |
| SLIME SENSE | स्लाइम सेंस | `ability.sense.name` |
| WALL DASH | दीवार तक झपट्टा | `ability.kaze.desc` |
| PAID RUNS {left}/{total} | इनामी रन {left}/{total} | `hub.portal.info` |
| LURKERS: ON | घाती: चालू | `settings.lurkers.on` |
| RELAXED: ON | आराम: चालू | `settings.relaxed.on` |
| STREAK SAVED | सिलसिला बचा | `hub.prompt.daily_saved` |
| DAILY MAZE | डेली भूलभुलैया | `hub.station.daily` |
| WEEKLY MAZE | वीकली भूलभुलैया | `hub.station.weekly` |
| BOARDS | रिकॉर्ड बोर्ड | `hub.station.boards` |
| SHOW GHOST | भूत चालू | `boards.ghost_on` |
| ACHIEVEMENTS | उपलब्धियाँ | `hub.menu.achievements` |
| FULL GAME | पूरा गेम | `demo.full_game` |
| FULL GAME PREVIEW | पूरे गेम की झलक | `hud.area.preview` |
| COSMETICS | सजावट | `hub.station.wardrobe` |
| DYES | रंग | `wheel.section.dyes` |
| SPLASHDOWN | छपाक | `training.name` |
| TRAINING | अभ्यास | `settings.training` |
| PAR {time} | पार {time} | `hud.pod.par` |
