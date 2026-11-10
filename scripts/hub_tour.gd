extends Node

## SPLASHDOWN's hub tour, the first visit to the hub after the training maze (docs/tutorial/design.md
## section 5, chunk D). hub.gd adds it when Progress.hub_tour_due() and puts the slime next to the wheel.
## The player turns the room (the hub never turns itself): each time the room comes to rest, the station
## now at the back is lit and one short line about it shows in the hub's own prompt box (where ROTATE
## would be), with the use key after it. Once (from the second turn on, after HINT_DELAY seconds) the line
## says how to turn the room back. A full turn of the room ends back at the archway: THE WAY UP  WALK IN
## (no key; walk to the archway, which opens the level select on level 1 as always) and the tour is done.
## The first visit is GUIDED (owner, 2026-10-27: no skipping it by accident, walk the player all the way to
## the archway): no SKIP pod, Esc / B open the hub's own MENU as anywhere else, the other stations answer
## AFTER THE TOUR until the room has come round, then the room holds still with the archway lit, an arrow
## on the floor in front of it and THE WAY UP  WALK IN on screen wherever the slime is, until the archway
## is used (only then is TUTORIAL_HUB saved, so leaving the hub before that brings the tour back).
## A SETTINGS replay is the old free tour: never blocking, skippable at any time with Esc / B (the hub
## asks the tour before it goes to the title), the touch pause button (it presses `menu`) or a tap on the
## SKIP pod top right; skipping, finishing at the archway or using any station ends it.

## Where the slime starts: beside the wheel (from hub.rotor.position), well inside USE_GAP of it.
const SPAWN_FROM_WHEEL := Vector2(0, 8)
## Seconds a station line stays before the turn-back hint takes its place (once, from the second turn on).
const HINT_DELAY := 3.0
## The guided tour's arrow on the floor in front of the archway: px below the archway's foot, its size, and
## how far (px) and how fast it bobs towards the archway.
const ARROW_BELOW := 6.0
const ARROW_HALF := 3  # (the head 7 px wide: 2 x 3 + 1)
const ARROW_BOB := 1.0
const ARROW_BOB_SPEED := 4.0

## The first-time tour (not a SETTINGS replay): nothing skips it and it walks the player to the archway.
var guided := false

var hub: Node2D
## The station at the back of the room now.
var back_id := ""
## Every station that has been at the back during the tour (the archway from the start).
var seen := {}
## Turns of the room taken during the tour.
var turns := 0
## The archway came back round after every station: the tour is done (finish_hub_tour called); the last
## line stays by the wheel until the room turns again or a station is used.
var done := false
## Nothing more to show (skipped, a station used, or the room turned on past the end).
var over := false
var skipped := false
## Seconds since the tour began.
var time := 0.0
var hint_shown := false
var hint_on := false
var _hint_t := 0.0
var _layer: CanvasLayer
var skip_pod: PanelContainer
var skip_label: Label
var skip_key: Label
## The guided tour's arrow to the archway (made at the end of the turn; null before and on a replay).
var arrow: Node2D
var _arrow_t := 0.0


func setup(the_hub: Node2D) -> void:
	hub = the_hub
	guided = not Progress.tour_replay
	back_id = hub.back_station().id
	seen[back_id] = true
	hub.room_turned.connect(_on_room_turned)
	if not guided:
		_build_skip()


## The SKIP pod in the top right corner (top left right-to-left: the ticket pod's mirror; a HUD pod like it, HUD edge from the corner): SKIP and
## the key that skips (ESC, B on a pad, none on touch: tap it).
func _build_skip() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 2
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
	root.add_child(skip_pod)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	skip_pod.add_child(row)
	# i18n: the hub tour's SKIP pod (top right), max 40px, 1 line
	skip_label = UIKit.make_label(Loc.t("hub.tour.skip", "SKIP"), 8, UIKit.TEXT)
	row.add_child(skip_label)
	skip_key = UIKit.make_label("", 8, UIKit.TEXT_DIM)
	row.add_child(skip_key)
	_layout_skip()


func _skip_key_text() -> String:
	if hub._touch():
		return ""  # (tap the pod)
	return Platform.prompt_for("ui_cancel", "ESC")  # i18n: ignore (key name)


func _layout_skip() -> void:
	skip_key.text = _skip_key_text()
	skip_key.visible = skip_key.text != ""
	skip_pod.reset_size()
	var size := skip_pod.get_combined_minimum_size()
	skip_pod.size = size
	var edge := UIKit.hud_edge()
	# (the ticket pod's mirror: top right, or top left in a right-to-left language, where the hub's own UI
	# puts the ticket pod top right)
	skip_pod.position = Vector2(edge.x if UIKit.rtl() else 320 - edge.x - size.x, edge.y)


## The pod's touch area: at least UIKit.TOUCH_MIN each way round it.
func skip_rect() -> Rect2:
	var rect := Rect2(skip_pod.position, skip_pod.size)
	return rect.grow_individual(maxf(0.0, (UIKit.TOUCH_MIN - rect.size.x) / 2.0), maxf(0.0, (UIKit.TOUCH_MIN - rect.size.y) / 2.0),
		maxf(0.0, (UIKit.TOUCH_MIN - rect.size.x) / 2.0), maxf(0.0, (UIKit.TOUCH_MIN - rect.size.y) / 2.0))


func _process(delta: float) -> void:
	if over:
		return
	if not done:
		time += delta
		if skip_key != null and _skip_key_text() != skip_key.text:
			_layout_skip()  # (keyboard / pad / touch: the key the player uses now)
		if not hint_shown and turns >= 2 and not hub.turning and hub.near.get("id", "") == "rotor":
			_hint_t += delta
			if _hint_t >= HINT_DELAY:
				hint_shown = true
				hint_on = true
				hub._show_prompt()
	if hub.near.get("id", "") == "rotor" and hub.prompt_key.text != key_text() and not hub.prompt_name.text.is_empty():
		hub._show_prompt()  # (the use key for the device in use now)
	if arrow != null:
		_arrow_t += delta
		var bob := 0.0 if Progress.reduce_motion else roundf(ARROW_BOB * (0.5 + 0.5 * sin(_arrow_t * ARROW_BOB_SPEED)))
		arrow.position = _arrow_at() - Vector2(0, bob)


## A tap or a left click on the SKIP pod skips (seen before the touch controls, which would take a tap
## for a JUMP).
func _input(event: InputEvent) -> void:
	if over or done or skip_pod == null:
		return
	var touch: bool = event is InputEventScreenTouch and event.pressed
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not touch and not click:
		return
	if skip_rect().has_point(event.position):
		hub._sfx("click", 0.8)
		skip()
		get_viewport().set_input_as_handled()


func _on_room_turned(id: String, direction: int) -> void:
	if over:
		return
	if done:
		over = true  # (turned on past the end: the last line goes)
		return
	turns += 1
	back_id = id
	seen[id] = true
	hint_on = false
	_hint_t = 0.0
	if direction < 0:
		hint_shown = true  # (they found it themselves)
	if id == "story" and seen.size() >= hub.stations.size():
		_finish()


func _finish() -> void:
	done = true
	if _layer != null:
		_layer.visible = false
	if guided:
		_make_arrow()  # (saved once the archway is used: station_used)
	else:
		Progress.finish_hub_tour()


## Esc / B from the hub: true when it skipped the tour (the hub then stays; the press is used up). The
## guided tour never skips: false, and the hub opens its MENU as usual (the tour stays as it is).
func back_pressed() -> bool:
	if guided and not over:
		return false
	if over or done:
		over = true
		return false
	skip()
	return true


## True while the guided tour keeps the player from using `id`: every station until the room has come
## round, then everything but the archway.
func blocks(id: String) -> bool:
	return guided and not over and (not done or id != "story")


## The note by a station blocks() keeps shut (in the prompt box, after its name).
func wait_note() -> String:
	# i18n: hub prompt during the first hub tour (a station that opens once the tour is done), max 110px, 1 line
	return Loc.t("hub.tour.after", "AFTER THE TOUR")


## True when the guided tour is done and waits at the archway: the room holds still (the wheel, a leap
## into it) so the archway stays at the back.
func holds_room() -> bool:
	return guided and done and not over


## The guided tour's line for the prompt box with nothing next to the slime ("" = none, the box hides).
func guide_line() -> String:
	return line_for("") if holds_room() else ""


## Ends the tour at once (Esc / B / SKIP): saved as seen, the prompt by the wheel says ROTATE again.
func skip() -> void:
	if over:
		return
	skipped = true
	if not done:
		_finish()
	over = true
	hub._show_prompt()


## A station was used: the tour ends quietly (saved as seen). In the guided tour that is only ever the
## archway at the end (blocks() keeps the rest shut): the walk is over and TUTORIAL_HUB is saved now.
func station_used(_id: String) -> void:
	if not done:
		_finish()
	if guided:
		Progress.finish_hub_tour()
	over = true
	if arrow != null:
		arrow.queue_free()
		arrow = null


## The guided tour's end: a gold arrow on the floor in front of the archway, pointing into it.
func _make_arrow() -> void:
	arrow = Node2D.new()
	arrow.z_index = -1  # on the floor (over the stations' pools, under the slime and the station sprites)
	arrow.draw.connect(_draw_arrow)
	hub.add_child(arrow)
	arrow.position = _arrow_at()
	arrow.queue_redraw()


func _arrow_at() -> Vector2:
	return (hub._station("story").sprite.position + Vector2(0, ARROW_BELOW)).round()


## An upward pixel arrow (2 ARROW_HALF + 1 wide, a 3 px stem), its tip at the node's origin, outlined in the
## dark shadow so it reads on the floor.
func _draw_arrow() -> void:
	var half := ARROW_HALF
	for outline in [true, false]:
		var color: Color = Color8(44, 22, 14) if outline else UIKit.GOLD
		var grow := 1 if outline else 0
		for row in half + 1:  # the head: row r is 2r + 1 px wide
			arrow.draw_rect(Rect2(-row - grow, row - grow, 2 * row + 1 + 2 * grow, 1 + 2 * grow), color)
		arrow.draw_rect(Rect2(-1 - grow, half + 1 - grow, 3 + 2 * grow, 3 + 2 * grow), color)  # the stem


## The station the hub lights up for the tour ("" = none): the one at the back while the room is still.
func lit_id() -> String:
	return "" if over or hub.turning else back_id


## The key after the line in the prompt: the use key (the wheel turns the room), none on the last line.
## None on touch either, as the hub's own touch prompts: the JUMP button is on screen, and a line + TAP JUMP
## (up to 254 px) would run into the joystick and JUMP (docs/ui-rules.md, Tutorial UI).
func key_text() -> String:
	return "" if done or hub._touch() else hub._use_key()


## The tour's line in the prompt box for the station or wheel next to the slime ("" = the hub's own prompt).
func line_for(near_id: String) -> String:
	if over:
		return ""
	if holds_room() and near_id != "story":
		return _end_line()  # (the guided end: wherever the slime is, until the archway)
	if near_id != "rotor":
		return ""
	if done:
		return _end_line()
	if hint_on:
		return Loc.t("hub.tour.turn_back", "HOLD {left} TO TURN IT BACK", {left = _left_name()})  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line; {left} = the left key (A), or LEFT on a pad / touch
	return station_line(back_id)


func _end_line() -> String:
	return Loc.t("hub.tour.end", "THE WAY UP  WALK IN")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line; the two spaces are spacing (owner, 2026-11-01: no stop between the two parts)


## The line for the station at the back of the room.
func station_line(id: String) -> String:
	match id:
		"story":
			return Loc.t("hub.tour.story", "HOME  IT TURNS, HIT THE WHEEL")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
		"maps":
			return Loc.t("hub.tour.maps", "MAPS OF EVERY LEVEL YOU SMEARED")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
		"upgrades":
			return Loc.t("hub.tour.upgrades", "COINS GO IN, STRONGER GOO COMES OUT")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
		"quit":
			return Loc.t("hub.tour.quit", "THE TRAPDOOR, FOR BEDTIME")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
		"coins":
			if not Progress.training_coin:
				return Loc.t("hub.tour.coins", "COINS STILL HIDING IN EACH LEVEL")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
			return Loc.t("hub.tour.coins_practice", "THE PRACTICE COIN WAS FAKE  SORRY")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line (the training's coin is never saved)
		"random":
			if Demo.on() and not Demo.randomizer_open():
				return Demo.full_game_text()  # (the web demo: no randomizer)
			if Progress.is_randomizer_unlocked() and (Progress.demo_preview_due() or Progress.demo_preview_replay()):
				# i18n: hub tour line (demo build: the portal plays the FULL GAME PREVIEW maze) in the hub prompt box (the use key follows), max 192px, 1 line
				return Loc.t("hub.tour.random_preview", "A TASTE OF THE FULL GAME")
			if Progress.is_randomizer_unlocked():
				return Loc.t("hub.tour.random", "A NEW MAZE EVERY TIME, NO MERCY")
			if Demo.on():
				# i18n: hub tour line (demo build) in the hub prompt box (the use key follows), max 192px, 1 line; {count} = the demo's levels (4)
				return Loc.t("hub.tour.random_locked_demo", "LOCKED: BEAT {count} LEVELS FIRST", {count = Demo.levels()})
			return Loc.t("hub.tour.random_locked", "LOCKED: BEAT ALL {count} LEVELS FIRST", {count = Levels.COUNT})  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line; {count} = 10
		"settings":
			if Platform.is_touch_device():
				# i18n: hub tour line on phones / tablets (SETTINGS has no key rebinding there) in the hub prompt box (the use key follows), max 192px, 1 line
				return Loc.t("hub.tour.settings_touch", "SOUND AND FOG  THE BORING SIGN")
			return Loc.t("hub.tour.settings", "SOUND, KEYS, FOG  THE BORING SIGN")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
		"wheel":
			if not Demo.hat_wheel_open():
				return Demo.full_game_text()  # (the web demo: no hat wheel)
			if Progress.demo_wheel_block() != "":
				return Demo.wheel_block_text(Progress.demo_wheel_block())  # (the demo: not open yet / hats used up)
			if Progress.spin_cost() == 0:
				return Loc.t("hub.tour.wheel_free", "SPIN FOR PRIZES, THE FIRST IS FREE")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
			return Loc.t("hub.tour.wheel", "SPIN FOR PRIZES, BRING TICKETS")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
		"wardrobe":
			return Loc.t("hub.tour.wardrobe", "SKINS, HATS, TRAILS  DRY UP IN STYLE")  # i18n: hub tour line in the hub prompt box (the use key follows), max 192px, 1 line
	return ""


func _left_name() -> String:
	if hub._touch() or Platform.using_pad():
		return Loc.t("hub.tour.left", "LEFT")  # i18n: the stick / joystick held left, max 54px (the whole line must still fit 192px)
	return Progress.key_name(Progress.bindings.move_left)
