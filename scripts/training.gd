class_name Training
extends RefCounted

## SPLASHDOWN, the first-session training maze (Economy.TUTORIAL_TEST; docs/tutorial/design.md sections 3,
## 14 and 17). Hand-made, not generated: the layout below in the MazeGenerator format (cell (cx, cy) = tile
## (2cx+1, 2cy+1), 1-tile corridors), so the game's fog, trail, coins, chalice and HUD run unchanged.
## game.gd plays it in Progress.MODE_TRAINING (its `training` branch); this file holds the layout, the
## meter numbers, the beat tiles and the state that carries across a RESTART (the scene reloads).
##
## Beats (owner playtest rework, 2026-11-09, design section 17): B1 glide out of a dead-end pocket (S), B2 the
## 12-tile leap straight, B3 the fork with the practice coin up a dead end (C, a forced glimmer; the playtest
## build's SLIME SNIPER lesson: shoot up, the shot shows the coin), B4 the split (GOO GRENADE: lob it down, it
## shows a dead end), B5 the long dark corridor (SLIMAKAZE: the splat lights up the chalice; then SLIME SENSE),
## B6 the chalice (G), HUB only. The meter starts full: no staged dry-up (a real one still gets the RESTART row).
## TrainingArrow points the way to the coin, then the chalice, whenever the player stalls or heads away.

## The maze, one string per tile row: '#' wall, '.' floor, '-' floor of the leap straight (drawn as
## floor), 'S' start, 'C' the practice coin, 'G' the golden chalice. 37 x 13 tiles (18 x 6 cells).
const LAYOUT: Array[String] = [
	"#####################################",
	"#################C###.......#####G..#",
	"#################.###.#####.#######.#",
	"#################.###.#####.#######.#",
	"#################.###.#####.#######.#",
	"#####..-----------###.#####.........#",
	"#####.###########.###.###############",
	"#####.###########.###.###############",
	"#####.###########.###.###############",
	"#S....###########.....###############",
	"#####################.###############",
	"#####################.....###########",
	"#####################################",
]

## The tile seed for MazeTiles (wall / floor variants and the border's rubble; any fixed number).
const SEED := 20261018
## The meter, in tiles of gliding (owner, 2026-11-09: full from the start, no staged dry-up). The route with the
## coin is 68 tiles (49%); the playtest build's four lessons cost about 22% more, which still leaves about 40 tiles
## of wandering before a real dry-up.
const FULL_METER_TILES := 140.0
## The leap straight: tiles (STRAIGHT_FROM.x .. FORK.x - 1) on row STRAIGHT_FROM.y; entering it is
## the "straight" beat. The fork tile ("fork" beat, forced glimmer over the coin).
const STRAIGHT_FROM := Vector2i(5, 5)
const FORK := Vector2i(17, 5)
## The split ("split" beat): up goes on, down is a short dead end. The corner where the long dark corridor to the
## chalice starts ("corridor" beat).
const SPLIT := Vector2i(21, 9)
const CORRIDOR := Vector2i(27, 5)
## The playtest build's ability lessons (AbilityCoach in training): the beat each one waits for and the way the slime
## faces when its line comes up (an aimed ability's aim starts there, so firing straight away does the useful thing).
## `spot`: the tile the lesson is taught on. A leap into the spot splats on the wall behind it and bounces the slime
## back a tile or two, so the line waits for the landing and the slime is set back on the spot (AbilityCoach._next):
## fired from beside it the shot showed nothing while the next line said it had.
const LESSONS := {
	rifle = {beat = "fork", face = Vector2.UP, spot = FORK},
	splat = {beat = "split", face = Vector2.DOWN, spot = SPLIT},
	kaze = {beat = "corridor", face = Vector2.RIGHT, spot = CORRIDOR},
	sense = {beat = "corridor", face = Vector2.ZERO, spot = CORRIDOR},  # (a peek has no way)
}
## The farthest (tiles, each axis) the slime is set back onto a lesson's spot from; farther off the lesson waits
## until the slime is back on its spot.
const LESSON_SNAP_TILES := 3
## Seconds between the two forced glimmers at the fork (one twinkle is easy to miss).
const GLIMMER_REPEAT := 1.2
## The direction line (HUD.show_training_line; owner playtest 2026-10-19): seconds "what coins buy" holds after
## the practice coin is picked up, the longest the chalice line holds (after the coin, or after a dry-up's
## RESTART; it goes sooner at the chalice), and how long the line after a lesson holds.
const COIN_INFO_TIME := 5.0
const CHALICE_LINE_TIME := 15.0
const LESSON_LINE_TIME := 6.0

## The run in progress, kept across the scene reloads of RESTART (game.gd retry): which attempt this is
## (2 on = after a dry-up's RESTART) and whether the practice coin was picked up (it stays found, never saved).
## `_restart_pending` is set by game.gd right before it reloads for a RESTART; any other way into the
## maze (the intro hand-off, PLAY, the SETTINGS replay) starts a fresh run at attempt 1.
static var attempt := 1
static var coin_taken := false
static var _restart_pending := false
static var _restart_next := true


## The maze name (level pod and area banner).
static func display_name() -> String:
	# i18n: training maze name; HUD level pod (max 120px) and the 16 px area banner (max 296px), 1 line
	return Loc.t("training.name", "SPLASHDOWN")


## The joke under the name on the area banner (must not repeat level 1's splat line).
static func banner_line() -> String:
	# i18n: joke under the training maze's name, one line, max 296px. Keep it funny, not literal.
	return Loc.t("training.line", "ROCK BOTTOM, NICE LANDING")


## The direction lines (game.gd's _training_line; one at a time, bottom centre or under the top pods).
## `which`: "coin_ahead" (the start while the coin waits), "coin_up" (at the fork), "coin_use" (the coin was picked
## up: what coins are for; D12: no upgrade is named), "chalice" (the way out: after the coin, or after a dry-up), and
## the lines after the playtest build's lessons: "after_rifle" (the shot showed the coin), "after_splat" (the bomb
## showed a dead end), "chalice_near" (the splat showed the chalice).
static func line(which: String) -> String:
	match which:
		"coin_ahead":
			# i18n: training direction line (HUD pod, bottom centre), max 184px (its pod: 192), wraps (HUD.show_training_line), 2 lines; the coin is up the maze from the start
			return Loc.t("training.coin_ahead", "A COIN IS UP AHEAD, GRAB IT!")
		"coin_up":
			# i18n: training direction line at the fork (the coin's dead end goes up), max 184px (its pod: 192), wraps (HUD.show_training_line), 2 lines; UP = the up direction
			return Loc.t("training.coin_up", "GO UP AND GRAB THE COIN!")
		"coin_use":
			# i18n: training line after the first coin, max 184px (its pod: 192), wraps (HUD.show_training_line), 2 lines; the hub = the round room the player goes to next
			return Loc.t("training.coin_use", "COINS BUY UPGRADES IN THE HUB")
		"chalice":
			# i18n: training line after drying up once, max 184px (its pod: 192), wraps (HUD.show_training_line), 2 lines; the golden chalice is the maze's exit
			return Loc.t("training.chalice", "FIND THE CHALICE TO GET OUT!")
		"after_rifle":
			# i18n: training line after the SLIME SNIPER lesson (the shot lit up the coin's dead end, straight up), max 184px (its pod: 192), wraps (HUD.show_training_line), 2 lines
			return Loc.t("training.after_rifle", "THE COIN IS UP THERE, GRAB IT")
		"after_splat":
			# i18n: training line after the GOO GRENADE lesson (the bomb showed the way down is a dead end), max 184px (its pod: 192), wraps (HUD.show_training_line), 2 lines; UP = the up direction
			return Loc.t("training.after_splat", "DEAD END DOWN THERE, GO UP")
		"chalice_near":
			# i18n: training line after the SLIMAKAZE / SLIME SENSE lessons (the splat lit up the golden chalice, the exit, nearby), max 184px (its pod: 192), wraps (HUD.show_training_line), 2 lines
			return Loc.t("training.chalice_near", "THE CHALICE IS CLOSE, GO GET IT")
	return ""


## The tile config game.gd feeds MazeTiles (the Dark Dungeon look, level 1's tile wear).
static func config() -> Dictionary:
	return {seed = SEED, theme = Themes.DUNGEON, tile_level = 1}


## Parses LAYOUT into a MazeGenerator maze: {size, cells, walls, start, goal, goal_steps} plus `coin`
## (the practice coin's cell).
static func build_maze() -> Dictionary:
	var size := Vector2i(LAYOUT[0].length(), LAYOUT.size())
	var walls := PackedByteArray()
	walls.resize(size.x * size.y)
	var start := Vector2i.ZERO
	var goal := Vector2i.ZERO
	var coin := Vector2i.ZERO
	for y in size.y:
		var row: String = LAYOUT[y]
		assert(row.length() == size.x, "SPLASHDOWN rows are all as wide")
		for x in size.x:
			var ch := row[x]
			walls[y * size.x + x] = 1 if ch == "#" else 0
			var cell := Vector2i(x >> 1, y >> 1)
			match ch:
				"S":
					start = cell
				"G":
					goal = cell
				"C":
					coin = cell
	var maze := {size = size, cells = (size - Vector2i.ONE) / MazeGenerator.CELL_SPAN, walls = walls,
		start = start, goal = goal, coin = coin}
	maze.goal_steps = int(MazeGenerator.distances_from(maze, start).get(goal, 0))
	return maze


## The meter's start (percent of the full meter) for attempt `n`: full on every attempt (owner, 2026-11-09: no
## staged dry-up).
static func start_percent(_n: int) -> float:
	return 100.0


## The beat the lesson of ability `id` waits for in the maze ("" = none: it comes at once).
static func lesson_beat(id: String) -> String:
	return String(LESSONS.get(id, {}).get("beat", ""))


## The tile the lesson of ability `id` is taught on ((-1, -1) = anywhere).
static func lesson_spot(id: String) -> Vector2i:
	return LESSONS.get(id, {}).get("spot", Vector2i(-1, -1))


## The way the slime faces when the lesson of ability `id` comes up (ZERO = leave it).
static func lesson_face(id: String) -> Vector2:
	return LESSONS.get(id, {}).get("face", Vector2.ZERO)


## game.gd, right before reloading the scene for a RESTART: the next run is the next attempt
## (`next`: after a dry-up) or this attempt again (R / pause RESTART mid-run); the coin stays found.
static func mark_restart(next := true) -> void:
	_restart_pending = true
	_restart_next = next


## game.gd's _ready: begins a run and returns its attempt number. After mark_restart it is the next
## attempt (or the same one, mark_restart(false)) with the coin kept; otherwise a fresh run (attempt 1, no coin).
static func begin_run() -> int:
	if _restart_pending:
		_restart_pending = false
		if _restart_next:
			attempt += 1
	else:
		attempt = 1
		coin_taken = false
	return attempt


## True on the leap straight (the corner at its west end included, the fork excluded).
static func on_straight(tile: Vector2i) -> bool:
	return tile.y == STRAIGHT_FROM.y and tile.x >= STRAIGHT_FROM.x and tile.x < FORK.x
