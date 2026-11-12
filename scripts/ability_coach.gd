class_name AbilityCoach
extends Node

## The ability tutorial (owner, 2026-10-22): one short line at a time on the HUD's training line pod, for each
## ability the run has that the player hasn't been shown yet (BITS in Progress.tutorial_seen; the demo's FULL GAME
## PREVIEW shows every one on its first run: Progress.STORY_DEMO_PREVIEW_COACHED): the key (on touch: TAP, and that
## ability's button blinks gold), the name and what it does. While a line shows the slime is held (Slime.hold: the
## direction keys only turn it, to aim; no clock, no drain) until that ability is used (an aimed one first says how to
## fire once its aim is up). Only the prompted ability works meanwhile (AbilityRunner.locked, owner 2026-10-23: the
## others don't fire and show dimmed, also between lines); all of them once it ends. SKIP (a pod under the top right
## pods: the use key F / pad X, or a tap or click) ends the whole tutorial. A line used or skipped is marked seen. Built by game.gd next to the AbilityRunner; it waits while
## the preview's card is up and stops when the run ends.
## In the SPLASHDOWN training maze (the playtest build; owner, 2026-11-09) each line waits for its own spot instead
## (Training.LESSONS: the beat it waits for, the way the slime is turned to face so the aim starts on the useful way),
## nothing is held or shown in between, and after each one game.gd's lesson_done shows where to go next.

## Each ability's Progress.tutorial_seen bit: its coach line was shown (1-8 are the tutorial's own bits).
const BITS := {rifle = 16, splat = 32, kaze = 64, sense = 128}
## Seconds before the first line (the area banner goes first) and between lines.
const START_DELAY := 1.6
const GAP := 0.6
## How long the closing line stays (the preview only).
const DONE_TIME := 3.0
## The preview (owner, 2026-10-23): once the tutorial is done (or SKIPped) the run starts over, the same maze and look,
## a full meter, a fresh clock and charges, nothing the tutorial opened or revealed; RESTART_TIME after its line.
const RESTART_TIME := 1.2

var game: Node
var runner: AbilityRunner
## The abilities still to show, in Abilities order.
var steps: Array[String] = []
var current := ""
var skipped := false
var _charges_at := 0
var _wait := START_DELAY
## The aim's line showing ("" = the ability's own line): aim_line, or cancel_line while JUMP is held on touch.
var _aim_text := ""
## The current line's ability would fire as things stand (_ready_to_fire); its key is locked while not.
var _ready_shown := true
var _done_left := -1.0
var _restart_left := -1.0
## The training maze: each line waits for its beat (Training.lesson_beat); `beats` = beats seen this attempt.
var gated := false
var beats := {}
var _layer: CanvasLayer
var skip_pod: PanelContainer
var skip_key: Label


## The coach for `owner_game`'s run (added as its child), or null when there is nothing to show.
static func create(owner_game: Node) -> AbilityCoach:
	var runner_node: AbilityRunner = owner_game.get("abilities")
	var progress: Node = owner_game.progress
	if runner_node == null or progress == null:
		return null
	var all: bool = owner_game.get("preview") == true
	if all and progress.has_seen_story(progress.STORY_DEMO_PREVIEW_COACHED):
		return null  # (a later preview run: just the maze)
	var todo: Array[String] = []
	for id in Abilities.ids():
		if runner_node.levels.has(id) and int(runner_node.charges.get(id, 0)) > 0 and (all or not progress.has_seen_tutorial(bit(id))):
			todo.append(id)
	if todo.is_empty():
		return null
	var coach := AbilityCoach.new()
	coach.game = owner_game
	coach.runner = runner_node
	coach.steps = todo
	coach.gated = owner_game.get("training") == true
	if coach.gated and owner_game.has_signal("training_cue"):
		owner_game.connect("training_cue", coach._on_cue)
	owner_game.hud.ensure_training_line()
	owner_game.add_child(coach)
	runner_node.set_locked("")  # (none works until its line comes up)
	return coach


## The tutorial_seen bit of ability `id` (BITS).
static func bit(id: String) -> int:
	return int(BITS.get(id, 0))


## True when the touch controls are what the player uses (the lines say TAP, the button blinks).
static func on_touch() -> bool:
	return UIKit.touch_active() and not Platform.using_pad()


## The key (or pad button) of input action `action`.
static func key_text(action: String) -> String:
	var progress: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("/root/Progress")
	var key: String = progress.key_name(progress.bindings.get(action, 0)) if progress else ""
	return Platform.prompt_for(action, key)


## What ability `id` does, in a few words (the coach line's end).
static func what(id: String) -> String:
	# i18n: ability tutorial line's end (what the ability does), max 100px, 1 line
	match id:
		"rifle":
			return Loc.t("coach.rifle", "SHOOTS PAST WALLS")
		"splat":
			return Loc.t("coach.splat", "LOBS GOO OVER WALLS")
		"kaze":
			return Loc.t("coach.kaze", "DASHES INTO A WALL")
		"sense":
			return Loc.t("coach.sense", "PEEKS AT THE MAP")
	return Abilities.tag(id)


## The coach line for ability `id`: its key (TAP on touch), its name and what it does.
static func line(id: String) -> String:
	if on_touch() and id in AbilityRunner.AIMED:
		# i18n: ability tutorial line (touch, an aimed ability: tap its button, then the joystick aims), max 192px, wraps (HUD.show_training_line), 2 lines; {name} = ability name
		return Loc.t("coach.line_touch_aim", "TAP {name}, AIM WITH THE STICK", {name = Abilities.display_name(id)})
	if on_touch():
		# i18n: ability tutorial line (touch: its button blinks), max 192px, wraps (HUD.show_training_line), 2 lines; {name} = ability name, {what} = coach.*
		return Loc.t("coach.line_touch", "TAP {name}: {what}", {name = Abilities.display_name(id), what = what(id)})
	# i18n: ability tutorial line, max 192px, wraps (HUD.show_training_line), 2 lines; {key} = its key (1, 2, 3, M, a pad button), {name} = ability name, {what} = coach.*
	return Loc.t("coach.line", "{key} {name}: {what}", {key = key_text(Abilities.action(id)), name = Abilities.display_name(id), what = what(id)})


## The line while JUMP is held on touch with the aim up (its X shows): let go fires, on the X cancels.
static func cancel_line() -> String:
	# i18n: ability tutorial line (touch, JUMP held while aiming: letting go fires, letting go on the small X beside JUMP cancels), max 192px, wraps (HUD.show_training_line), 2 lines
	return Loc.t("coach.aim_cancel", "LET GO TO FIRE, DRAG TO X TO CANCEL")


## The touch JUMP button's word (its label: TouchControls draws Loc touch.jump).
static func jump_word() -> String:
	return Loc.t("touch.jump", "JUMP")  # i18n: touch jump button, inside a 38 px circle, max 34px, grows to 48px (the circle grows)


## The line while an aimed ability's aim is up: how to fire it. `way` (the training maze's lessons): the way to aim.
static func aim_line(way := Vector2i.ZERO) -> String:
	if way != Vector2i.ZERO and on_touch():
		# i18n: ability tutorial line (training maze, touch, the aim is up: push the joystick that way, then JUMP fires), max 192px, wraps (HUD.show_training_line), 2 lines; {way} = coach.way.*, {jump} = the JUMP button's word (touch.jump)
		return Loc.t("coach.aim_touch_way", "AIM {way}, THEN PRESS {jump}", {way = way_word(way), jump = jump_word()})
	if way != Vector2i.ZERO:
		# i18n: ability tutorial line (training maze, aim mode is up), max 192px, wraps (HUD.show_training_line), 2 lines; {way} = coach.way.*, {key} = the leap key (SPACE, A)
		return Loc.t("coach.aim_way", "AIM {way}, THEN {key} TO FIRE", {way = way_word(way), key = key_text("jump")})
	if on_touch():
		# i18n: ability tutorial line (touch, the aim is up: the joystick aims, JUMP blinks gold and fires it), max 192px, wraps (HUD.show_training_line), 2 lines; {jump} = the JUMP button's word (touch.jump)
		return Loc.t("coach.aim_touch", "AIM WITH THE STICK, THEN PRESS {jump}", {jump = jump_word()})
	# i18n: ability tutorial line (aim mode is up), max 192px, wraps (HUD.show_training_line), 2 lines; {key} = the leap key (SPACE, A)
	return Loc.t("coach.aim", "AIM, THEN {key} TO FIRE", {key = key_text("jump")})


## A grid direction as a word (the training maze's aim lines).
static func way_word(way: Vector2i) -> String:
	match way:
		Vector2i.UP:
			return Loc.t("coach.way.up", "UP")  # i18n: a direction in the ability tutorial's aim line, max 54px (the whole aim line must still fit 192px)
		Vector2i.DOWN:
			return Loc.t("coach.way.down", "DOWN")  # i18n: a direction in the ability tutorial's aim line, max 54px (the whole aim line must still fit 192px)
		Vector2i.LEFT:
			return Loc.t("coach.way.left", "LEFT")  # i18n: a direction in the ability tutorial's aim line, max 54px (the whole aim line must still fit 192px)
	return Loc.t("coach.way.right", "RIGHT")  # i18n: a direction in the ability tutorial's aim line, max 54px (the whole aim line must still fit 192px)


## The closing line.
static func done_line() -> String:
	# i18n: ability tutorial's last line, max 192px, wraps (HUD.show_training_line), 2 lines
	return Loc.t("coach.done", "THAT'S EVERY ABILITY, GOOD LUCK")


func _ready() -> void:
	_build_skip()


## The training maze's beats (game.gd training_cue).
func _on_cue(beat: String) -> void:
	beats[beat] = true


## True while a line is up (it holds the slime and owns the training line pod).
func showing() -> bool:
	return is_physics_processing() and (current != "" or _done_left >= 0.0 or _restart_left >= 0.0)


## True when ability `id` still has its line to come.
func has_step(id: String) -> bool:
	return is_physics_processing() and (current == id or steps.has(id))


## The training maze: the next line may come up (its spot was reached); always true elsewhere.
func _gate_open() -> bool:
	if not gated or steps.is_empty():
		return true
	if not beats.has(Training.lesson_beat(steps[0])):
		return false
	return _on_spot(steps[0])


## The training maze: the slime has landed (not mid-leap, bouncing or stunned) on the lesson's spot or within
## Training.LESSON_SNAP_TILES of it (a leap into the spot bounces off the wall behind it; _next sets it back).
func _on_spot(id: String) -> bool:
	var slime: Slime = game.slime
	if slime.state != Slime.State.GLIDE or slime.knocked_back:
		return false
	var spot := Training.lesson_spot(id)
	if spot.x < 0:
		return true
	var off := Vector2i((slime.position / Slime.TILE).floor()) - spot
	return maxi(absi(off.x), absi(off.y)) <= Training.LESSON_SNAP_TILES


func _physics_process(delta: float) -> void:
	if game.finished:
		_stop()
		return
	if game.get("preview_card_up") == true:
		return
	if _restart_left >= 0.0:
		_restart_left -= delta
		if _restart_left <= 0.0:
			_restart_left = -1.0
			set_physics_process(false)
			game.restart_after_tutorial()
		return
	game.hud.training_slime_rect = game._slime_screen_rect()
	game.hud.training_buttons_rect = game.touch_controls.ability_row_rect()
	_refresh_skip()
	if _done_left >= 0.0:
		_done_left -= delta
		if _done_left <= 0.0 and game.get("preview") == true:
			_done_left = -1.0
			_begin_restart()
		elif _done_left <= 0.0:
			_stop()
		return
	if current == "":
		_wait -= delta
		if _wait <= 0.0 and _gate_open():
			_next()
		return
	game.touch_controls.step_coach(delta)
	if _interact_pressed():
		skip()
		return
	if int(runner.charges.get(current, 0)) < _charges_at:
		_finish_step()
		return
	var want := ""
	var way := _lesson_way()
	if runner.aiming == current and _aim_text == "" and way != Vector2i.ZERO:
		runner.aim_dir = way  # (the training maze: the aim starts on the way that shows something)
		game.slime.facing = Vector2(way)
		runner.queue_redraw()
	if runner.aiming == current:
		want = cancel_line() if game.touch_controls.cancel_shown() else aim_line(way)
	var ready := _ready_to_fire(way)
	if ready != _ready_shown:
		_ready_shown = ready
		runner.set_locked(current if ready else "")  # (its key does nothing until it would fire)
		game.touch_controls.set_coach(current if ready else "")  # (its button blinks only then)
	if not ready:
		want = turn_line(way)
	if want != _aim_text:
		_aim_text = want
		game.hud.show_training_line(want if want != "" else line(current))  # ("": the aim was cancelled, back to the ability's line)


func _next() -> void:
	if steps.is_empty():
		runner.set_locked("", true)  # (every line shown: all of them work)
		if game.get("preview") == true:
			_done_left = DONE_TIME
			game.slime.hold = true  # (the run starts over after this line: nothing to play meanwhile)
			game.hud.show_training_line(done_line())
		else:
			_stop()
		return
	current = steps.pop_front()
	if gated and Training.lesson_spot(current).x >= 0:
		# (back onto the lesson's tile after a bounce: the shot, lob or dash from beside it shows nothing)
		game.slime.position = (Vector2(Training.lesson_spot(current)) + Vector2(0.5, 0.5)) * Slime.TILE
		game.slime.velocity = Vector2.ZERO
	if gated and Training.lesson_face(current) != Vector2.ZERO:
		game.slime.facing = Training.lesson_face(current)  # (the aim starts on the way that shows something)
	runner.set_locked(current)
	_ready_shown = true
	_charges_at = int(runner.charges.get(current, 0))
	_aim_text = ""
	game.slime.hold = true
	game.touch_controls.set_coach(current)
	game.hud.show_training_line(line(current))


func _finish_step() -> void:
	var done := current
	game.progress.mark_tutorial_seen(bit(current))
	current = ""
	runner.set_locked("")  # (between lines: none)
	_wait = GAP
	game.slime.hold = false
	game.touch_controls.set_coach("")
	game.hud.hide_training_line()
	if gated:
		game.lesson_done(done, _next_waits_here())


## True when the current ability's key would do what its line says now. SLIMAKAZE (the one unaimed ability that
## can be refused) needs room ahead to dash: in the training maze the lesson's way, elsewhere any way off a wall
## (owner playtest 2026-11-11: the 3 prompt showed while the held direction key had turned the slime to the wall).
func _ready_to_fire(way: Vector2i) -> bool:
	if current != "kaze":
		return true
	var dir := Abilities.aim(game.slime.facing)
	if way != Vector2i.ZERO:
		return dir == way
	var tile := Vector2i((game.slime.position / Abilities.TILE).floor())
	return Abilities.dash_tile(game.maze, tile, dir) != tile


## The line while the slime faces a way its ability won't fire (_ready_to_fire): turn `way` (ZERO: off the wall).
static func turn_line(way: Vector2i) -> String:
	if way != Vector2i.ZERO and on_touch():
		# i18n: ability tutorial line (training maze, touch: the slime faces the wrong way to dash; push the joystick that way), max 192px, wraps (HUD.show_training_line), 2 lines; {way} = coach.way.*
		return Loc.t("coach.turn_touch_way", "PUSH THE STICK {way} TO TURN", {way = way_word(way)})
	if way != Vector2i.ZERO:
		# i18n: ability tutorial line (training maze: the slime faces the wrong way to dash; press that direction key to turn), max 192px, wraps (HUD.show_training_line), 2 lines; {key} = that direction's key (D, RIGHT, a pad button), {way} = coach.way.*
		return Loc.t("coach.turn_way", "{key} TO TURN {way}", {key = key_text(_move_action(way)), way = way_word(way)})
	# i18n: ability tutorial line (the slime faces a wall, so SLIMAKAZE can't dash; turn to an open way first), max 192px, wraps (HUD.show_training_line), 2 lines
	return Loc.t("coach.turn_open", "TURN AWAY FROM THE WALL FIRST")


## The move action of grid direction `way`.
static func _move_action(way: Vector2i) -> String:
	match way:
		Vector2i.UP:
			return "move_up"
		Vector2i.DOWN:
			return "move_down"
		Vector2i.LEFT:
			return "move_left"
	return "move_right"


## The training maze: the way the current lesson is about (ZERO elsewhere, or for a lesson without one).
func _lesson_way() -> Vector2i:
	return Vector2i(Training.lesson_face(current)) if gated else Vector2i.ZERO


## The training maze: the next line comes at this same spot (SLIME SENSE right after SLIMAKAZE).
func _next_waits_here() -> bool:
	return not steps.is_empty() and _gate_open()


## SKIP: the rest of the tutorial goes (every line left is marked seen) and the slime is free.
func skip() -> void:
	if current == "" and steps.is_empty():
		return
	skipped = true
	if current != "":
		steps.push_front(current)
	for id in steps:
		game.progress.mark_tutorial_seen(bit(id))
	steps.clear()
	current = ""
	if game.get("preview") == true:
		_begin_restart()
	else:
		_stop()


## The preview's tutorial is over (done or SKIPped): NOW FOR REAL!, then the run starts over (game.restart_after_tutorial)
## without the tutorial (its bit is set in memory: the preview writes no save; Progress.end_demo_preview saves it).
func _begin_restart() -> void:
	runner.cancel_aim()
	runner.set_locked("", true)
	game.progress.story_seen |= game.progress.STORY_DEMO_PREVIEW_COACHED
	game.touch_controls.set_coach("")
	game.slime.hold = true
	if skip_pod:
		skip_pod.visible = false
	current = ""
	game.hud.show_training_line(restart_line())
	_restart_left = RESTART_TIME


## The line before the preview starts over after its tutorial.
static func restart_line() -> String:
	# i18n: ability tutorial (preview): the run starts over now, the tutorial is done; max 192px, wraps (HUD.show_training_line), 2 lines
	return Loc.t("coach.for_real", "NOW FOR REAL!")


func _stop() -> void:
	runner.cancel_aim()  # (SKIP or the run's end: the joystick moves again)
	runner.set_locked("", true)
	game.slime.hold = false
	game.touch_controls.set_coach("")
	game.hud.hide_training_line()
	if skip_pod:
		skip_pod.visible = false
	set_physics_process(false)
	if game.get("training") == true:
		game.ability_lines_done()


# ---------------------------------------------------------------- the SKIP pod

func _build_skip() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 3
	add_child(_layer)
	var root := Control.new()
	root.theme = UIKit.make_theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	skip_pod = PanelContainer.new()
	skip_pod.add_theme_stylebox_override("panel", UIKit.panel_style(true))
	skip_pod.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skip_pod.custom_minimum_size.y = UIKit.pod_h()
	skip_pod.visible = false
	root.add_child(skip_pod)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	skip_pod.add_child(row)
	row.add_child(UIKit.make_label(Loc.t("hub.tour.skip", "SKIP"), 8, UIKit.TEXT))
	skip_key = UIKit.make_label("", 8, UIKit.TEXT_DIM)
	row.add_child(skip_key)


## Shows the pod while a line holds the slime, with the key the player uses now (none on touch: tap it).
## Its spot: under the top right pods (top left right-to-left), clear of the touch pause button.
func _refresh_skip() -> void:
	var show := current != ""
	skip_pod.visible = show
	if not show:
		return
	var key := "" if on_touch() else key_text("interact")
	if skip_key.text != key:
		skip_key.text = key
		skip_key.visible = key != ""
		skip_pod.reset_size()
	var size := skip_pod.get_combined_minimum_size()
	skip_pod.size = size
	var edge := UIKit.hud_edge()
	var y: float = edge.y + UIKit.pod_h() + UIKit.GAP_XS
	# UI-01: under the lowest visible pod of the SKIP pod's own side (the attempt pod sits in that column)
	if game.hud:
		for pod: Rect2 in game.hud.pod_rects():
			var same_side: bool = (pod.get_center().x < UIKit.SCREEN.x / 2.0) == UIKit.rtl() and absf(pod.get_center().x - UIKit.SCREEN.x / 2.0) > 20.0
			if same_side:
				y = maxf(y, pod.end.y + UIKit.GAP_XS)
	if game.touch_controls.visible:
		y = maxf(y, game.touch_controls.pause_rect.end.y + UIKit.GAP_XS)
	skip_pod.position = Vector2(edge.x if UIKit.rtl() else UIKit.SCREEN.x - edge.x - size.x, y)


## The pod's touch area: at least UIKit.TOUCH_MIN each way round it.
func skip_rect() -> Rect2:
	var rect := Rect2(skip_pod.position, skip_pod.size)
	var grow := Vector2(maxf(0.0, (UIKit.TOUCH_MIN - rect.size.x) / 2.0), maxf(0.0, (UIKit.TOUCH_MIN - rect.size.y) / 2.0))
	return rect.grow_individual(grow.x, grow.y, grow.x, grow.y)


## A tap or a left click on the SKIP pod skips (seen before the touch controls, which would take a tap for a JUMP).
func _input(event: InputEvent) -> void:
	if skip_pod == null or not skip_pod.visible:
		return
	var touch: bool = event is InputEventScreenTouch and event.pressed
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if (touch or click) and skip_rect().has_point(event.position):
		get_viewport().set_input_as_handled()
		skip()


## F pressed this frame, unless it was spent wearing a toast's item (Transition.interact_free).
func _interact_pressed() -> bool:
	var transition := get_node_or_null("/root/Transition")
	if transition != null:
		return transition.interact_free()
	return Input.is_action_just_pressed("interact")
