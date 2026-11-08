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
	_check(training.training_line == "", "the ability lines go first")
	for i in 150:
		await physics_frame
	_check(coach.current == Abilities.ids()[0], "the first ability is up")
	coach.skip()
	await physics_frame
	_check(not coach.is_physics_processing(), "SKIP ends it")
	_check(training.training_line == "coin_ahead", "the training's own line comes back")
	_check(training.abilities.locked.size() == Abilities.ids().size(), "abilities held back after the lines")
	_check(is_equal_approx(training.slime_remaining, Training.start_percent(training.training_attempt)), "the meter is as the attempt set it")
	training.queue_free()
	await process_frame
	await _walk_through()


## The whole lesson on a phone: every ability fired from its own line, then the training maze carries on.
func _walk_through() -> void:
	progress.tutorial_seen = 0
	progress.mode = progress.MODE_TRAINING
	var game: Node = await _start(func() -> void: pass)
	var coach: AbilityCoach = game.coach
	var seen: Array[String] = []
	for i in 2400:
		await physics_frame
		if not coach.is_physics_processing():
			break
		if game.random_map_view != null:
			game.toggle_run_map()
		if coach.current != "" and game.abilities.aiming == "" and i % 20 == 0:
			if not seen.has(coach.current):
				seen.append(coach.current)
			var id: String = coach.current
			game.abilities.use(id)
			await physics_frame
			if game.abilities.aiming == id:
				game.abilities.fire_aim()
	_check(seen == Abilities.ids(), "every ability got its line: %s" % [seen])
	_check(not coach.is_physics_processing() and not game.finished, "the lesson ends and the run goes on")
	_check(not game.slime.hold, "the slime is free")
	_check(game.training_line == "coin_ahead", "the training line follows")
	for id in Abilities.ids():
		_check(progress.has_seen_tutorial(AbilityCoach.bit(id)), id + " marked seen")
	game.queue_free()
	await process_frame
