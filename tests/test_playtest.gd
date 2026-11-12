extends "res://tests/suite_base.gd"

## The Dry Trying Playtest build (scripts/playtest.gd): abilities at level 1 from the start, in story levels and the
## training maze with their tutorial; random mazes repeat with new seeds; tickets locked on mobile only; off = unchanged.
## Run: ./tools/godot.sh --path . --headless --fixed-fps 60 --quit-after 300000 -s res://tests/test_playtest.gd

const MAIN := preload("res://scenes/main.tscn")
var progress: Node


func _initialize() -> void:
	await process_frame
	progress = root.get_node("Progress")
	progress.saving_enabled = false
	_check(progress.save_path != progress.REAL_SAVE_PATH, "a throwaway save")
	progress.abilities = {}
	_off()
	_abilities()
	_tickets()
	_mazes()
	await _in_game()
	Platform.reset_overrides()
	_result()


func _off() -> void:
	Platform.playtest_override = 0
	Platform.override = "ios"
	_check(progress.ability_level("rifle") == 0, "off: no free ability")
	_check(not Playtest.tickets_locked(), "off: tickets not locked on iOS")
	var before: int = progress.tickets
	_check(progress.add_tickets(5, false) == 5 and progress.tickets == before + 5, "off: tickets pay")
	progress.tickets = before


func _abilities() -> void:
	Platform.playtest_override = 1
	Platform.override = "desktop"
	for id in Abilities.ids():
		_check(progress.ability_level(id) == 1, "%s at level 1" % id)
	_check(progress.abilities.is_empty(), "nothing written into the save's levels")
	progress.abilities = {rifle = 2}
	_check(progress.ability_level("rifle") == 2, "a higher level is kept")
	progress.abilities = {}


func _tickets() -> void:
	for platform: String in ["ios", "android"]:
		Platform.override = platform
		_check(Playtest.tickets_locked(), platform + ": locked")
		_check(progress.add_tickets(5, false) == 0 and progress.tickets == 0, platform + ": no tickets")
		_check(progress.random_payout(1, 7).tickets == 0, platform + ": a win pays nothing")
		_check(progress.random_payout(1, 7, 1.0, true).tickets == 0, platform + ": the daily pays nothing")
		_check(Economy.random_tickets() == 0, platform + ": no pickups")
		_check(not progress.can_buy_ability("rifle"), platform + ": no upgrades")
	Platform.override = "desktop"
	_check(not Playtest.tickets_locked() and Economy.random_tickets() > 0, "desktop: not locked")
	Platform.override = "ios"


func _mazes() -> void:
	progress.levels_cleared = Levels.COUNT
	_check(progress.is_randomizer_unlocked(), "the randomizer opens after the story")
	var seeds := {}
	for i in 30:
		progress.start_random()
		seeds[progress.random_seed] = true
		progress.complete_random(false, progress.random_seed, 1, 1.0)
	_check(seeds.size() == 30, "30 repeats, 30 new mazes")
	_check(progress.randoms_won >= 30 and progress.tickets == 0, "repeats count, no tickets")
	progress.levels_cleared = 0


func _start(setup: Callable) -> Node:
	setup.call()
	var game: Node = MAIN.instantiate()
	root.add_child(game)
	current_scene = game  # (the map peek reads it)
	await process_frame
	await process_frame
	return game


func _in_game() -> void:
	for id in Abilities.ids():
		var used := Abilities.icon(id).get_image().get_used_rect()
		var art_center := TouchControls.icon_top_left(id, Vector2(100, 100)) + Vector2(used.position) * 2.0 + Vector2(used.size)
		_check(art_center == Vector2(100, 100), id + " art centered in its circle")
	progress.tutorial_seen = 0
	progress.mode = progress.MODE_STORY
	progress.hard_mode = false
	progress.current_level = 1
	var story: Node = await _start(func() -> void: pass)
	_check(story.abilities != null and story.abilities.levels.size() == Abilities.ids().size(), "level 1 has every ability")
	_check(story.coach != null, "level 1 teaches them when the tutorial was skipped")
	_check(story.hud.ability_pod.visible, "the icons show while playing")
	story.coach.skip()
	story._finish(true, "")
	story.abilities._refresh()
	_check(not story.hud.ability_pod.visible, "the icons are gone once the chalice is grabbed, and stay gone")
	var tap := InputEventScreenTouch.new()
	tap.position = Vector2(160, 150)
	tap.pressed = true
	story.touch_controls._input(tap)
	tap = tap.duplicate()
	tap.pressed = false
	story.touch_controls._input(tap)
	_check(not story.touch_controls.visible, "a real touch on the result screen does not bring the controls back")
	story.queue_free()
	await process_frame
	progress.hard_mode = true
	var hard: Node = await _start(func() -> void: pass)
	_check(hard.abilities == null, "hard mode has none")
	hard.queue_free()
	await process_frame
	progress.hard_mode = false
	progress.tutorial_seen = 0
	progress.mode = progress.MODE_TRAINING
	var training: Node = await _start(func() -> void: pass)
	_check(training.training and training.coach != null, "the training maze teaches the abilities")
	var coach: AbilityCoach = training.coach
	for i in 150:
		await physics_frame
	_check(coach.current == "" and not training.slime.hold, "no line before its spot: the slime is free")
	_check(training.training_line == "coin_ahead", "the training's own line shows at the start")
	_check(training.abilities.locked.size() == Abilities.ids().size(), "each ability waits for its lesson")
	_check(is_equal_approx(training.slime_remaining, 100.0), "the meter starts full (no staged dry-up)")
	coach.skip()
	await physics_frame
	_check(not coach.is_physics_processing(), "SKIP ends it")
	_check(training.abilities.locked.is_empty(), "after SKIP every ability works for the rest of the run")
	training.queue_free()
	await process_frame
	await _walk_through()
	await _walk_through({Vector2i(12, 5): 100.0, Vector2i(18, 9): 100.0})
	await _skip_keeps_a_line()


## The whole lesson on a phone (owner, 2026-11-09): the autopilot walks the training maze; each ability's line comes up
## at its own spot (the fork, the split, the corridor), the slime is turned the useful way, firing straight away shows
## what the spot is about, the line after it says where to go, and the run reaches the chalice with the full meter.
## `leaps` (tile -> charge %): the slime leaps from those tiles on the way. A full leap into the fork or the split
## splats on the wall behind it and bounces back a tile or two; the lesson must still come up on its own spot
## (fired from beside it the shot showed nothing while the next line said the coin was up there).
func _walk_through(leaps := {}) -> void:
	progress.tutorial_seen = 0
	progress.mode = progress.MODE_TRAINING
	Training.coin_taken = false
	var game: Node = await _start(func() -> void: pass)
	var coach: AbilityCoach = game.coach
	var maze: Dictionary = game.maze
	var route := MazeGenerator.shortest_path(maze, maze.start, maze.coin)
	route.append_array(MazeGenerator.shortest_path(maze, maze.coin, maze.goal).slice(1))
	var pilot := RoutePilot.new()
	pilot.cells = route
	game.add_child(pilot)
	var seen: Array[String] = []
	var spots := {}
	var after := {}
	var revealed := {}
	var leapt := {}
	for i in 60 * 120:
		await physics_frame
		if game.finished:
			break
		var at := Vector2i((game.slime.position / 16.0).floor())
		if leaps.has(at) and not leapt.has(at) and game.slime.state == Slime.State.GLIDE and not game.slime.hold and Training.coin_taken == (at.y != Training.FORK.y):
			leapt[at] = true
			game.slime.launch(leaps[at])
		if game.random_map_view != null:
			game.toggle_run_map()
		if coach.current != "" and game.abilities.aiming == "" and not seen.has(coach.current):
			var id: String = coach.current
			seen.append(id)
			spots[id] = Vector2i((game.slime.position / 16.0).floor())
			_check(game.slime.hold, id + ": the slime is held for its line")
			if Training.lesson_face(id) != Vector2.ZERO:
				_check(Abilities.aim(game.slime.facing) == Vector2i(Training.lesson_face(id)), id + ": turned the useful way")
			pilot.set_physics_process(false)  # (hands off the stick while the line is read)
			for a in ["move_left", "move_right", "move_up", "move_down"]:
				Input.action_release(a)
			for k in 10:
				await physics_frame
			if id == "kaze":
				# (owner playtest 2026-11-11: a held key turned the slime to the wall below and 3 did nothing while its
				# prompt said to press it; the line asks to turn first and the key waits until the dash would fire)
				Input.action_press("move_down")
				for k in 3:
					await physics_frame
				Input.action_release("move_down")
				await physics_frame
				var way := Vector2i(Training.lesson_face(id))
				_check(game.hud.training_line_text() == AbilityCoach.turn_line(way) and "kaze" in game.abilities.locked,
					"kaze facing the wall: asks to turn first, the key waits (%s)" % game.hud.training_line_text())
				Input.action_press("move_right")
				for k in 3:
					await physics_frame
				Input.action_release("move_right")
				await physics_frame
				_check(game.hud.training_line_text() == AbilityCoach.line(id) and not "kaze" in game.abilities.locked,
					"kaze facing right: the 3 prompt is back (%s)" % game.hud.training_line_text())
			var lit_before := _lit(game)
			game.abilities.use(id) if not id in AbilityRunner.AIMED else game.abilities.start_aim(id)
			await physics_frame
			await physics_frame
			if game.abilities.aiming == id:
				var way := Vector2i(Training.lesson_face(id))
				_check(game.abilities.aim_dir == way and game.hud.training_line_text() == AbilityCoach.aim_line(way),
					"%s: the aim starts the useful way and the line names it (%s)" % [id, game.hud.training_line_text()])
				game.abilities.fire_aim()
			for k in 3:
				await physics_frame
			after[id] = game.training_line
			for k in 40:
				await physics_frame
			revealed[id] = _lit(game) - lit_before
			pilot.set_physics_process(true)
	pilot.queue_free()
	_check(leapt.size() == leaps.size(), "the leaps happened: %s" % [leapt.keys()])
	_check(seen == Abilities.ids(), "every ability got its line: %s" % [seen])
	_check(spots.get("rifle") == Training.FORK, "SLIME SNIPER at the fork (%s)" % spots.get("rifle"))
	_check(spots.get("splat") == Training.SPLIT, "GOO GRENADE at the split (%s)" % spots.get("splat"))
	_check(spots.get("kaze") == Training.CORRIDOR and spots.get("sense") != null, "SLIMAKAZE, then SLIME SENSE, at the corridor (%s)" % spots.get("kaze"))
	_check(after.get("rifle") == "after_rifle" and after.get("splat") == "after_splat" and after.get("sense") == "chalice_near",
		"the line after each lesson says where to go: %s" % [after])
	_check(revealed.get("rifle", 0) > 4 and revealed.get("splat", 0) > 4 and revealed.get("kaze", 0) > 4,
		"each shot / bomb / splat lit up new ground: %s" % [revealed])
	_check(game.finished and game.won, "the run reaches the chalice on the first try")
	_check(game.slime_remaining > 10.0, "with goo to spare (%.0f%%)" % game.slime_remaining)
	for id in Abilities.ids():
		_check(progress.has_seen_tutorial(AbilityCoach.bit(id)), id + " marked seen")
	game.queue_free()
	await process_frame


## SKIP during the first lesson (owner QA, 2026-11-09): the lesson's line goes and the direction line comes back
## (at the fork: the coin is up), so the player is not left with the arrow alone.
func _skip_keeps_a_line() -> void:
	progress.tutorial_seen = 0
	progress.mode = progress.MODE_TRAINING
	Training.coin_taken = false
	var game: Node = await _start(func() -> void: pass)
	var pilot := RoutePilot.new()
	pilot.cells = MazeGenerator.shortest_path(game.maze, game.maze.start, game.maze.coin)
	game.add_child(pilot)
	for i in 60 * 60:
		await physics_frame
		if game.coach.current == "rifle":
			break
	pilot.queue_free()
	for a in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(a)
	_check(game.coach.current == "rifle", "SKIP: the SLIME SNIPER lesson is up")
	game.coach.skip()
	for i in 10:
		await physics_frame
	_check(game.training_line == "coin_up" and game.hud.training_line_text() == Training.line("coin_up"),
		"SKIP: the direction line is back (%s: %s)" % [game.training_line, game.hud.training_line_text()])
	_check(not game.slime.hold and game.abilities.locked.is_empty(), "SKIP: the slime is free and every ability works")
	game.queue_free()
	await process_frame


## Tiles the game has revealed so far (floor in the survey, plus walls), a count.
func _lit(game: Node) -> int:
	var count: int = game.revealed_walls.size()
	for v in game.survey_tiles:
		count += 1 if v != 0 else 0
	return count


