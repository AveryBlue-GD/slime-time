#!/usr/bin/env bash
# macOS/Linux version of play.ps1: opens the game for playtesting.
# Usage: ./tools/play.sh [--dev | --story | --demo | --autoplay [--speed=N]] [--scene res://tests/demo_record_run.tscn] [extra game flags...]
#   --dev     everything unlocked, nothing saved (the --unlock-all debug flag)
#   --story   the whole story beaten on normal AND hard, all 165 coins found (none spent), nothing saved
#             and the real save never read (the --story-complete debug flag); for testing the postgame
#   --autoplay  watch the game play the whole story by itself (normal: every coin, upgrades bought,
#             gold medals; then hard mode), from a fresh in-memory state: the real save is never read or
#             written. --speed=N runs it at N x real time (default 3, 1-8; ~11 min at 3, ~6 min at 8).
#             F10 (fn+F10 on a Mac) or Esc -> QUIT TO HUB stops it and hands you control.
#             --autoplay-cinematics also plays the story intro and finale. See scripts/autoplay/autoplay.gd.
#   --demo    the demo build (docs/demo-plan.md) on a clean in-memory save, nothing saved; add
#             --save-path=user://demo_try.cfg to keep a separate save and try the carry-over
#   --scene   start in a specific scene instead of the title
#   --playtest  the playtest build's ability unlocks (scripts/playtest.gd): every ability at level 1 from the start,
#             in story levels and the training maze too; the real save keeps its own levels (read-time grant only).
#             On by default when this checkout is on the `playtest` branch; --no-playtest turns it off.
#   anything else is passed to the game as a debug flag (see scripts/progress.gd), e.g. --skin=ocean
root="$(cd "$(dirname "$0")/.." && pwd)"
scene=""
game_args=()
playtest=""
[ "$(git -C "$root" rev-parse --abbrev-ref HEAD 2>/dev/null)" = "playtest" ] && playtest=1
while [ $# -gt 0 ]; do
    case "$1" in
        --dev) game_args+=("--unlock-all") ;;
        --story) game_args+=("--story-complete") ;;
        --playtest) playtest=1 ;;
        --no-playtest) playtest="" ;;
        --scene) scene="$2"; shift ;;
        *) game_args+=("$1") ;;
    esac
    shift
done
[ -n "$playtest" ] && game_args+=("--playtest")
args=(--path "$root")
[ -n "$scene" ] && args+=("$scene")
exec "$root/tools/godot.sh" "${args[@]}" -- "${game_args[@]}"
