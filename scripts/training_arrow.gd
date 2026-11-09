class_name TrainingArrow
extends Node2D

## SPLASHDOWN's way-finder (owner playtest, 2026-11-09; docs/tutorial/design.md section 17): a small gold arrow
## beside the slime pointing along the way to the practice coin while it waits, then to the chalice. It shows only
## when the player seems lost: standing still for STALL_TIME, or STRAY_TILES further from the target than the
## closest they have been; and for NUDGE_TIME after an ability lesson (game.gd nudge()). It fades as soon as the
## slime makes progress again. Never before the first move (the move glyph has that moment), never while the slime
## is held (a lesson's line), an ability aims, a SLIME SENSE peek is up, or the run is over.
## The training maze only: game.gd (_setup_training) adds it as a child of the game.

const NODE_NAME := "TrainingArrow"
## Seconds standing still before it shows.
const STALL_TIME := 1.5
## Tiles further from the target than the best so far before it shows (going the wrong way).
const STRAY_TILES := 2
## Seconds it shows after a lesson (nudge).
const NUDGE_TIME := 2.5
## Its tip this far (px) from the slime's centre, bobbing ARROW_BOB px towards the way at ARROW_BOB_SPEED.
const DISTANCE := 14.0
const ARROW_BOB := 1.0
const ARROW_BOB_SPEED := 4.0
## The head's half width (the hub tour's arrow: 7 px wide, a 3 px stem).
const HALF := 3
const FADE_SPEED := 4.0
const OUTLINE := Color8(44, 22, 14)

var game: Node
## The tile the arrow leads to now (the coin's, then the chalice's) and the steps to it from every floor tile.
var target := Vector2i(-1, -1)
var dist := {}
## The fewest steps to the target the slime has been at since the target was set.
var best := -1
var dir := Vector2i.ZERO
var alpha := 0.0
var drawn_alpha := 0.0
var still := 0.0
var nudge_left := 0.0
var moved := false
var _last := Vector2.ZERO
var _time := 0.0
var _primed := false


func setup(game_node: Node) -> void:
	game = game_node
	name = NODE_NAME
	z_index = 13  # over the fog (z 10) and the slime's light, like the coin labels


## Shows the arrow for NUDGE_TIME now (after a lesson: the way on), whatever the slime does.
func nudge() -> void:
	nudge_left = NUDGE_TIME


## The tile of the target now: the coin's while it waits, else the chalice's.
func target_tile() -> Vector2i:
	var maze: Dictionary = game.maze
	var cell: Vector2i = maze.goal if Training.coin_taken or not maze.has("coin") else maze.coin
	return cell * MazeGenerator.CELL_SPAN + Vector2i.ONE


## Steps from every floor tile to `to` (4-way, through floor only).
static func distances(maze: Dictionary, to: Vector2i) -> Dictionary:
	var out := {to: 0}
	var queue: Array[Vector2i] = [to]
	var i := 0
	while i < queue.size():
		var at := queue[i]
		i += 1
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var next := at + step
			if not out.has(next) and not MazeGenerator.is_wall(maze, next):
				out[next] = int(out[at]) + 1
				queue.append(next)
	return out


## The way from `tile` towards the target: the neighbour one step closer (ZERO at the target or off the map).
func way_from(tile: Vector2i) -> Vector2i:
	if not dist.has(tile) or int(dist[tile]) == 0:
		return Vector2i.ZERO
	for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		if int(dist.get(tile + step, 1 << 20)) < int(dist[tile]):
			return step
	return Vector2i.ZERO


## True while the arrow should be showing (see the class notes).
func wanted() -> bool:
	return alpha_target() > 0.0


func alpha_target() -> float:
	var slime: Slime = game.slime
	if game.finished or slime.hold or not moved or dir == Vector2i.ZERO:
		return 0.0
	var runner: Node = game.get("abilities")
	if (runner != null and runner.get("aiming") != "") or game.get("random_map_view") != null:
		return 0.0
	var here := int(dist.get(_tile(), best))
	if nudge_left > 0.0 or still >= STALL_TIME or (best >= 0 and here >= best + STRAY_TILES):
		return 1.0
	return 0.0


func _tile() -> Vector2i:
	return Vector2i((game.slime.position / float(game.TILE)).floor())


func _physics_process(delta: float) -> void:
	if game == null:
		return
	_time += delta
	var want_target := target_tile()
	if want_target != target:
		target = want_target
		dist = distances(game.maze, target)
		best = -1
	var slime: Slime = game.slime
	if not _primed:  # (game.gd puts the slime on its start after making this node)
		_primed = true
		_last = slime.position
	var moved_px := slime.position.distance_to(_last)
	_last = slime.position
	if moved_px > 0.2:
		moved = true
		still = 0.0
	elif not slime.hold:
		still += delta
	nudge_left = maxf(nudge_left - delta, 0.0)
	var tile := _tile()
	var here := int(dist.get(tile, -1))
	if here >= 0 and (best < 0 or here < best):
		best = here
		if moved_px > 0.2:
			nudge_left = 0.0  # (progress: the nudge has done its job)
	var way := way_from(tile)
	if way != Vector2i.ZERO:
		dir = way
	var fade := minf(delta, 1.0 / 30.0) * FADE_SPEED
	alpha = move_toward(alpha, alpha_target(), fade)
	if alpha > 0.0 or drawn_alpha > 0.0:
		var calm: bool = game.progress != null and game.progress.reduce_motion
		var bob := 0.0 if calm else roundf(ARROW_BOB * (0.5 + 0.5 * sin(_time * ARROW_BOB_SPEED)))
		position = (slime.position + Vector2(dir) * (DISTANCE + bob)).round()
		queue_redraw()


func _draw() -> void:
	drawn_alpha = alpha
	if alpha > 0.0:
		draw_arrow(self, dir, alpha)


## A pixel arrow pointing along `way` (one of the four grid directions), its tip at the canvas's origin, outlined
## in the dark shadow so it reads on the floor and in the fog (the hub tour's archway arrow, turned).
## `canvas`: anything with CanvasItem.draw_rect (this node, or a test's recorder).
static func draw_arrow(canvas: Variant, way: Vector2i, a := 1.0) -> void:
	for outline in [true, false]:
		var color: Color = Color(OUTLINE, a) if outline else Color(UIKit.GOLD, a)
		var grow := 1 if outline else 0
		for row in HALF + 1:  # the head: row r is 2r + 1 px wide, r px back from the tip
			_rect(canvas, way, Rect2(-row - grow, row - grow, 2 * row + 1 + 2 * grow, 1 + 2 * grow), color)
		_rect(canvas, way, Rect2(-1 - grow, HALF + 1 - grow, 3 + 2 * grow, 3 + 2 * grow), color)  # the stem


## Draws `rect` (laid out for an arrow pointing up: x across, y back from the tip) turned to point along `way`,
## on whole pixels.
static func _rect(canvas: Variant, way: Vector2i, rect: Rect2, color: Color) -> void:
	var r := rect
	match way:
		Vector2i.DOWN:
			r = Rect2(rect.position.x, -rect.end.y, rect.size.x, rect.size.y)
		Vector2i.LEFT:
			r = Rect2(rect.position.y, rect.position.x, rect.size.y, rect.size.x)
		Vector2i.RIGHT:
			r = Rect2(-rect.end.y, rect.position.x, rect.size.y, rect.size.x)
	canvas.draw_rect(r, color)
