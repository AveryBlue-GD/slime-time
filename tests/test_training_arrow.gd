extends "res://tests/suite_base.gd"

## SPLASHDOWN's way-finder arrow (scripts/training_arrow.gd; owner playtest, 2026-11-09): it leads to the practice
## coin, then to the chalice; it stays hidden before the first move and while the slime makes progress, shows after
## standing still for STALL_TIME or going STRAY_TILES the wrong way, points along the way (the step closer to the
## target), shows for a moment after nudge(), never while the slime is held or the run is over; its drawing turns
## the hub tour's arrow on whole pixels for every way; and no other mode has one.
## Run: ./tools/godot.sh --path . --headless --fixed-fps 60 --quit-after 300000 -s res://tests/test_training_arrow.gd

const MAIN := preload("res://scenes/main.tscn")
var progress: Node


class Recorder:
	var rects: Array[Rect2] = []

	func draw_rect(rect: Rect2, _color: Color) -> void:
		rects.append(rect)


func _initialize() -> void:
	await process_frame
	progress = root.get_node("Progress")
	progress.save_path = throwaway_save()
	progress.saving_enabled = false
	progress.dev_tools = false
	Story.launched = true
	Economy.tutorial_force = 1
	_shapes()
	await _in_maze()
	await _story_has_none()
	Economy.tutorial_force = -1
	progress.reset_progress()
	_result()
	quit(1 if failures > 0 else 0)


# --- The drawing: the up arrow turned to each way, its tip at the origin, the body behind it
func _shapes() -> void:
	for way: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var rec := Recorder.new()
		TrainingArrow.draw_arrow(rec, way)
		var box := Rect2()
		for r in rec.rects:
			_check(r.position == r.position.round() and r.size == r.size.round(), "%s: whole pixels" % way)
			box = r if not box.has_area() else box.merge(r)
		var tip_side := Vector2(way)
		var body := box.get_center()
		_check(body.dot(tip_side) < 0.0, "%s: the body is behind the tip (centre %s)" % [way, body])
		var across := Vector2(absf(tip_side.y), absf(tip_side.x))
		_check(absf(box.size.dot(across)) == float(2 * TrainingArrow.HALF + 3), "%s: %d px wide with its outline" % [way, 2 * TrainingArrow.HALF + 3])


func _in_maze() -> void:
	progress.reset_progress()
	progress.prepare_training(false)
	Training.coin_taken = false
	var game: Node2D = MAIN.instantiate()
	root.add_child(game)
	current_scene = game
	await _physics_frames(3)
	var arrow: TrainingArrow = game.training_arrow
	_check(arrow != null and arrow.get_parent() == game, "the training maze has the arrow")
	if arrow == null:
		return
	var maze: Dictionary = game.maze
	_check(arrow.target == maze.coin * 2 + Vector2i.ONE, "it leads to the practice coin first")
	await _physics_frames(int(TrainingArrow.STALL_TIME * 60) + 30)
	_check(arrow.alpha == 0.0, "nothing before the first move (the move glyph has that moment)")
	# Glide out of the pocket, then stop: it shows after STALL_TIME, pointing the way on.
	await _go(game, Vector2i.RIGHT, 30)
	_check(arrow.moved and arrow.alpha == 0.0, "moving on the way: hidden")
	await _physics_frames(int(TrainingArrow.STALL_TIME * 60) + 20)
	var tile := arrow._tile()
	_check(arrow.alpha > 0.5, "standing still for %.1f s: it shows" % TrainingArrow.STALL_TIME)
	_check(arrow.dir == arrow.way_from(tile) and int(arrow.dist[tile + arrow.dir]) < int(arrow.dist[tile]), "...pointing one step closer (%s)" % arrow.dir)
	await _go(game, arrow.dir, 20)
	_check(arrow.alpha_target() == 0.0, "progress again: it goes")
	# Back into the pocket: STRAY_TILES further than the best so far shows it, pointing back.
	await _go(game, Vector2i.LEFT, 45)
	_check(arrow.alpha_target() > 0.0 and arrow.dir == Vector2i.RIGHT, "going the wrong way: it shows, pointing back (%s)" % arrow.dir)
	# Held (a lesson's line) or nudged.
	game.slime.hold = true
	await _physics_frames(2)
	_check(arrow.alpha_target() == 0.0, "never while the slime is held")
	game.slime.hold = false
	await _go(game, Vector2i.RIGHT, 30)
	arrow.nudge()
	await _physics_frames(2)
	_check(arrow.alpha_target() > 0.0, "nudge(): it shows for a moment")
	await _physics_frames(int(TrainingArrow.NUDGE_TIME * 60) + 2)
	_check(arrow.nudge_left == 0.0, "...for NUDGE_TIME")
	# The coin taken: the chalice.
	Training.coin_taken = true
	await _physics_frames(2)
	_check(arrow.target == maze.goal * 2 + Vector2i.ONE, "the coin taken: it leads to the chalice")
	game.finished = true
	await _physics_frames(2)
	_check(arrow.alpha_target() == 0.0, "never once the run is over")
	Training.coin_taken = false
	game.queue_free()
	await process_frame


func _story_has_none() -> void:
	progress.reset_progress()
	progress.mode = progress.MODE_STORY
	progress.current_level = 1
	var game: Node2D = MAIN.instantiate()
	root.add_child(game)
	current_scene = game
	await _physics_frames(3)
	_check(game.training_arrow == null and game.get_node_or_null(TrainingArrow.NODE_NAME) == null, "a story level has no arrow")
	game.queue_free()
	await process_frame


## Holds the move action for `way` for `frames` physics frames, then lets go and waits for the slime to settle.
func _go(game: Node2D, way: Vector2i, frames: int) -> void:
	var action: String = {Vector2i.RIGHT: "move_right", Vector2i.LEFT: "move_left", Vector2i.UP: "move_up", Vector2i.DOWN: "move_down"}[way]
	Input.action_press(action)
	await _physics_frames(frames)
	Input.action_release(action)
	await _physics_frames(12)
