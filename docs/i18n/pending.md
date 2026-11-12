# Pending translation catch-up (English-only mode)

The running list for the later "bring all languages in line" session (`docs/i18n/plan.md` "English-only mode",
`tests/i18n_mode.gd`). While `ENGLISH_ONLY` is on, game changes are made in English only; add one row per change here.
`python3 tools/i18n_extract.py --pending` gives the exact per-locale entry list; `./tools/i18n_capture.sh --gate` writes
`<out>/i18n_pending_warnings.json` with the screens / locales that warn. Empty the table when the catch-up is done.

**Catch-up done 2026-11-10** (playtest branch): all 17 locales brought in line with the English (0 pending in
`python3 tools/i18n_extract.py --pending`, `--check` 0 errors), fonts re-subset. The earlier rows are in git history.
Not done in that session: `./tools/i18n_capture.sh --gate` (needs a window); run it on the Mac and review the shots.
`ENGLISH_ONLY` is back ON (the owner's English-only workflow). Layout findings the strict run (switch OFF) still
reports, all older than the catch-up (UI added in English-only mode): upgrades ABILITIES rows (ink 1 row into the goo /
gap 3 instead of 2, most locales), level select checkbox gap (ja, ko, zh_CN, zh_TW), hub tour station label against the
SKIP pod, title tagline (vi, zh_TW), `test_language_screen` "level with FOG" (hi), ar hat-wheel try-on slimes, and 48
pseudo-locale budget overflows (English budgets with no growing room). Fixed in the catch-up: cosmetics title under
JELLY / PASTEL / dice, SETTINGS rows under the bottom row (th, zh_TW, hi, ar), SETTINGS title under ACHIEVEMENTS (de),
TRAINING over BACK on the bottom row, touch pause over the ability pod (ar), training line wrap (2 lines, 192 px).

| date | change | strings added / changed (ctx) | screens / locales with gate warnings |
|---|---|---|---|
| 2026-11-11 | SLIMAKAZE lesson asks to turn first when the slime faces the wrong way (AbilityCoach.turn_line); comma / semicolon get a tail under the baseline (tools/make_font.py TAILS, every locale using page 0 punctuation) | coach.turn_way, coach.turn_touch_way, coach.turn_open | not run yet |
