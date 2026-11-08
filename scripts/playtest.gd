class_name Playtest
extends RefCounted

## The Dry Trying Playtest build (owner, 2026-11-08): an export preset with the custom feature `playtest`
## ("iOS Playtest": PLAYTEST=1 tools/ios_build.sh), or the debug flag `--playtest`. With it off (every other
## build) the game is unchanged. What it changes:
##   - every ability is owned at level 1 from the first run and works in normal story levels and the training
##     maze too (hard mode stays without them); the ability tutorial plays in the SPLASHDOWN training maze;
##   - on iOS / Android tickets are locked behind the full game: none are earned, so abilities stay at level 1.


static func on() -> bool:
	return Platform.is_playtest()


## Tickets can't be earned (mobile only): payouts are 0, mazes hold no pickups, the TICKETS tab says FULL GAME.
static func tickets_locked() -> bool:
	return on() and Platform.is_mobile_native()
