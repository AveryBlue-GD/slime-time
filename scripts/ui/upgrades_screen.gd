extends Control

## The cauldron: tabs COINS | TICKETS (upgrades v2, docs/design/upgrades-v2.md C.3 and "Abilities v1").
## COINS: the upgrade tree, one line per upgrade (owner: no explanations, just let them be): its name,
## its level as one uniform bar of fat pips (7 / 4 / 3), - / + to take a coin level back out or put
## one in at any time, and the next level's cost (MAX when maxed). No row is recommended or marked
## (owner, D12: the game never nudges toward an upgrade). Buying BRIGHTNESS flashes a 1 s light-ring picture
## (no text). Dev-only upgrades (wall power) only appear in dev mode. Tracks: Economy.COIN_TRACKS.
## TICKETS (Economy.ABILITIES_ENABLED): the three ABILITIES (Abilities), a row each with its icon,
## name, a 2-3 word tag, level pips, + and the price with the ticket icon (not refundable: a BUY /
## BACK confirm); locked (EARN TICKETS IN THE RANDOMIZER) until the player has ever had a ticket.
## The old WORKSHOP (Workshop, Economy.WORKSHOP; five 3-level tracks with effect lines) is switched
## off (Economy.WORKSHOP_ENABLED); with the test hook on it comes back on a TOOLS tab (page "tickets",
## its legacy name) and the title makes room for the third tab.
## The pod top right shows coins or tickets, following the tab. Esc / B / BACK leave the screen
## from either tab (a tab is not an overlay, so nothing stacks).

## COINS rows: one line each, centered in a panel ROW_HEIGHT - 3 tall.
const ROW_TOP := 28
const ROW_HEIGHT := 26
## The ABILITIES rows (icon, name over tag), ABILITY_ROW_HEIGHT apart.
const ABILITY_ROW_TOP := 28
const ABILITY_ROW_HEIGHT := 30
## The workshop's five rows (two lines each: name, effect) from TICKET_ROW_TOP, TICKET_ROW_HEIGHT apart
## (panels 2 px shorter): 24 + 5 x 25 = 149, leaving one hint line above the bottom buttons. (The
## spec's 26 + 5 x 24 put the effect line on the goo band of its panel.)
const TICKET_ROW_TOP := 24
const TICKET_ROW_HEIGHT := 25
## Every level bar has the same total width BAR_WIDTH (so MORE SLIME 7, SPEED 4, BRIGHTNESS 3 and the
## workshop's 3 line up), split into one whole-pixel segment per level with BAR_GAP px between them:
## 83 = 7 x 11 + 6 = 4 x 20 + 3 = 3 x 27 + 2. The bars end at PIPS_RIGHT (against the - button at 226).
const BAR_WIDTH := 83
const BAR_HEIGHT := 6
const PIP_GAP := 1
const PIPS_RIGHT := 222
## A row's controls, GAP_M (4) apart: bar | - | + | cost (- at 226, so the two 16 px buttons keep
## a 4 px gap for touch: their grown hit areas split it).
const MINUS_X := 226
const PLUS_X := 246
const COST_X := 266
## The ABILITIES page's hint: its keys (read from the bindings; the pad buttons after pad input, the on-screen
## buttons on touch) and where they work (randomizer mazes and Descent only). See ability_hint.
## Presses of a buy closer together than this are ignored (a double tap). Timed on the engine's
## clock (a SceneTreeTimer), so it plays out the same in fixed-fps runs on a loaded machine.
const BUY_GUARD_TIME := 0.3
const PREVIEW_TIME := 1.0
## Row layouts per locale (docs/ui-rules.md section 10), from _plan_coins / _plan_abilities: the
## English numbers (panel 23 / 27 tall, 26 / 30 apart from row 26) unless a taller script needs the
## room: the panels hug their buttons closer (insets down to GAP_XS), the ABILITIES hint moves onto
## the bottom row beside BACK, and only then a smaller crisp font (Devanagari 12 px).
var _coin_plan := {}
var _ability_plan := {}
## ABILITIES paged (a script whose rows don't fit one page: Arabic): each row's nodes, the page shown, the
## page button (BACK's mirror on the bottom row, 1/2). Empty / null on one page (English and most locales).
var _ability_row_nodes: Array[Array] = []
var _ability_page_index := 0
var ability_page_button: Button
## Insets tried from the panel's edge to its buttons / text, roomiest first (5 = English COINS).
const INSETS := [5, 4, 3, 2]
## The tab the next opening shows ("coins", "abilities" or, with the workshop on, "tickets"), for that one opening (demos and tests set
## it); the hub's cauldron always opens on COINS.
static var open_tab := "coins"

## The coin rows (by track id) and the workshop rows.
var rows := {}
var ticket_rows := {}
## The ABILITIES rows by id: {icon, name, tag, pips, plus, cost, ticket}.
var ability_rows := {}
var abilities_tab: Button
var ability_page: Control
var coin_label: Label
var pod_icon: TextureRect
var skin_text: SkinText
## "coins", "abilities" or "tickets" (the workshop).
var page := "coins"
var coins_tab: Button
var tickets_tab: Button
var coin_page: Control
var ticket_page: Control
var hint: Label
var back: Button
var _rows_bottom := {}
## The TICKETS tab's BUY / BACK confirm (like the SHOP's): the workshop is not refundable.
var confirm: Control
var confirm_label: Label
var confirm_price: Label
var confirm_buy: Button
var confirm_back: Button
var _blocker: ColorRect
var _confirm_id := ""
## What the confirm buys: "ability" or "workshop".
var _confirm_kind := ""
var _confirm_lock := {}
## True for BUY_GUARD_TIME s after a buy.
var _buy_guarded := false
## The dim tag on the MORE SLIME row (shown until it is maxed) and the 1 s BRIGHTNESS light-ring
## preview (null when not showing).
var preview: Control


func _ready() -> void:
	var workshop_on := Economy.workshop_on()
	var abilities_on := Economy.abilities_on()
	# (three tabs need the title's room)
	skin_text = UIKit.setup_screen(self, "" if workshop_on and abilities_on else Loc.t("upgrades.title", "UPGRADES"))  # i18n: title max 200px, 16 px font
	var coin_pod := PanelContainer.new()
	coin_pod.add_theme_stylebox_override("panel", UIKit.panel_style(true))
	add_child(coin_pod)
	# Top-right corner, as far from the edges as BACK is in its corner.
	coin_pod.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	coin_pod.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	coin_pod.offset_left = -UIKit.EDGE
	coin_pod.offset_right = -UIKit.EDGE
	coin_pod.offset_top = UIKit.EDGE
	coin_pod.custom_minimum_size.y = UIKit.pod_h()
	var coin_row := HBoxContainer.new()
	coin_row.add_theme_constant_override("separation", UIKit.GAP_S)
	coin_pod.add_child(coin_row)
	pod_icon = UIKit.make_icon("coin", Color.WHITE)
	coin_row.add_child(pod_icon)
	# Sized to its text (the pod grows leftward from the edge): the content pads stay 4 / 4.
	coin_label = UIKit.make_label("", UIKit.FONT, UIKit.TEXT)
	coin_row.add_child(coin_label)

	# The tabs, top left (mirroring the pod), GAP_XS apart: COINS 40 and TICKETS 52 wide in English,
	# each wider for a longer translation (UIKit.tab_widths).
	var tabs: Array[Button] = []
	var tab_min: Array[int] = []
	if workshop_on or abilities_on:  # (one page only with both switched off: no tab bar)
		# i18n: tab, max 32px (40 wide, 4 px margins), grows to 48px (tab_widths; the title steps down beside the tabs), 1 line
		coins_tab = UIKit.make_button(Loc.t("upgrades.tab_coins", "COINS"), func() -> void: show_page("coins"), Vector2(40, UIKit.tab_h()))
		add_child(coins_tab)  # (each added as it is made: the goo lumps' seeds follow that order)
		tabs.append(coins_tab)
		tab_min.append(40)
	if abilities_on:
		# i18n: tab, max 44px (52 wide, 4 px margins), grows to 56px (tab_widths; the title steps down beside the tabs), 1 line
		abilities_tab = UIKit.make_button(Loc.t("upgrades.tab_tickets", "TICKETS"), func() -> void: show_page("abilities"), Vector2(52, UIKit.tab_h()))
		add_child(abilities_tab)
		tabs.append(abilities_tab)
		tab_min.append(52)
	if workshop_on:
		# i18n: tab, TOOLS max 32px (40 wide) or TICKETS max 44px (52 wide), grows to 56px (tab_widths), 1 line
		tickets_tab = UIKit.make_button(Loc.t("upgrades.tab_tools", "TOOLS") if abilities_on else Loc.t("upgrades.tab_tickets", "TICKETS"), func() -> void: show_page("tickets"),
			Vector2(40 if abilities_on else 52, UIKit.tab_h()))
		add_child(tickets_tab)
		tabs.append(tickets_tab)
		tab_min.append(40 if abilities_on else 52)
	if not tabs.is_empty():
		# (equal = false: the English tabs already differ, 40 / 52; each grows to its own text, which
		# leaves the title the most room)
		var row := UIKit.layout_row(tabs, UIKit.tab_widths(tabs.map(func(b: Button) -> String: return b.text), tab_min, false),
			UIKit.EDGE, UIKit.EDGE, UIKit.GAP_XS)
		for i in tabs.size():
			UIKit.note_text_w(tabs[i], [tabs[i].text], tab_min[i])
		if workshop_on and abilities_on:  # (the third tab keeps its English place, 100)
			tickets_tab.position.x = maxf(tickets_tab.position.x, 100)
		_fit_title(row.end.x + UIKit.GAP_M)

	coin_page = _make_page()
	var coin_list := Upgrades.LIST.filter(func(u: Dictionary) -> bool: return not u.get("dev", false) or Progress.dev_tools)
	_plan_coins(coin_list.size())
	var y: int = _coin_plan.top + 2  # (ROW_TOP in English: the row's "y" is 2 under its panel's top)
	for upgrade: Dictionary in coin_list:
		_make_row(coin_page, upgrade, y)
		y += _coin_plan.pitch
	_rows_bottom["coins"] = y - 2 - UIKit.GAP_S

	if workshop_on:
		ticket_page = _make_page()
		y = TICKET_ROW_TOP
		for item: Dictionary in Workshop.LIST:
			_make_ticket_row(item, y)
			y += TICKET_ROW_HEIGHT
		_rows_bottom["tickets"] = y - 4

	if abilities_on:
		ability_page = _make_page()
		_plan_abilities(Abilities.LIST.size())
		y = _ability_plan.top + 2  # (ABILITY_ROW_TOP in English)
		var per_page: int = _ability_plan.get("per_page", Abilities.LIST.size())
		for i in Abilities.LIST.size():
			var before := ability_page.get_child_count()
			_make_ability_row(Abilities.LIST[i], _ability_plan.top + 2 + (i % per_page) * _ability_plan.pitch)
			if _ability_plan.has("pages"):
				_ability_row_nodes.append(ability_page.get_children().slice(before))
		_rows_bottom["abilities"] = _ability_plan.top + mini(per_page, Abilities.LIST.size()) * _ability_plan.pitch - int(_ability_plan.gap)

	hint = UIKit.make_label("", UIKit.FONT, UIKit.TEXT_DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	back = UIKit.add_back_button(self)
	if Progress.return_to_game:  # came here from a dry-up: go straight back into the level
		back.text = Loc.t("upgrades.play", "PLAY")  # i18n: replaces BACK, max 32px, 1 line
		back.pressed.disconnect(back.pressed.get_connections()[-1].callable)
		back.pressed.connect(_leave)
	if _ability_plan.get("pages", 1) > 1:
		ability_page_button = UIKit.make_button(_ability_page_text(), func() -> void: _show_ability_page(_ability_page_index + 1),
			back.custom_minimum_size)
		UIKit.note_text_w(ability_page_button, [back.text], int(UIKit.BACK_SIZE.x))  # (BACK's mirror)
		add_child(ability_page_button)
		ability_page_button.size = ability_page_button.custom_minimum_size
		UIKit.place_bottom_row(ability_page_button, 1)
		_show_ability_page(0, false)
	if workshop_on or abilities_on:
		_build_confirm()
	show_page(open_tab)
	open_tab = "coins"  # (one opening only)


## Plans the COINS rows: `count` panels from the content area's top, each a button_h() row with
## the largest inset (INSETS) that leaves room for the two-line hint under them; failing all, the
## tightest rows and the hint in the smaller font (UIKit.fit_text, _place_hint).
func _plan_coins(count: int) -> void:
	var area := UIKit.content_rect()
	var hint_h := _hint_h(2)
	for inset: int in INSETS:
		var panel_h := UIKit.button_h() + 2 * inset
		_coin_plan = {top = int(area.position.y), inset = inset, panel_h = panel_h, pitch = panel_h + UIKit.GAP_S, hint_small = false}
		if count * panel_h + (count - 1) * UIKit.GAP_S + UIKit.GAP_M + hint_h <= area.size.y:
			return
	_coin_plan.hint_small = true


## Plans the ABILITIES rows (icon, name over tag, pips, +), the first that fits (fix pass F3a: the lines
## placed by their ink, Language ink_top / ink_bottom, so none touches the panel's goo): the name's ink
## from row PANEL_INK_TOP (6, under the band's lumps) and the tag's last ink one row over the bottom
## lumps (panel_v_margins + 1: English 6 / 6, a 30 px panel; it was 27, the name on the lump row and the
## tag's drips on the bottom lumps); then the hint on the bottom row (centred, clear of BACK); then the
## rows GAP_XS apart (one scale step closer); then the tag's last ink on the h - PANEL_INK_BOTTOM row
## (panel_style's own rule); then the name's ink from row 5, the first under the lumps (Thai); then the
## old compact 2 / 2 insets; then the name and tag in the script's
## smaller crisp font (by its ink, measured on the rows' texts); then the clean rows on pages. The line
## boxes never overlap (the tag a dense_pitch() under the name).
func _plan_abilities(count: int) -> void:
	var area := UIKit.content_rect()
	var back_room := UIKit.SCREEN.x - 2.0 * (UIKit.EDGE + UIKit.back_size().x + UIKit.GAP_M)
	var hint_fits_row := maxf(UIKit.text_w(ability_hint()), UIKit.text_w(tickets_locked_text())) <= back_room
	var small: Font = null
	var language := get_node_or_null("/root/Language")
	if language and language.has_method("small_font"):
		small = language.small_font(UIKit.locale())
	var m := UIKit.metrics()
	var margins := UIKit.panel_v_margins()  # (one line's ink from PANEL_INK_TOP to h - PANEL_INK_BOTTOM)
	var above := int(m.ink_above)
	var below := int(m.ink_below)
	# {top, bottom (insets), row (the hint on the bottom row), gap (between the rows), small (font)}
	var steps: Array[Dictionary] = [
		{top = margins.x, bottom = margins.y + 1, row = false, gap = UIKit.GAP_S},
		{top = margins.x, bottom = margins.y + 1, row = true, gap = UIKit.GAP_S},
		{top = margins.x, bottom = margins.y + 1, row = true, gap = UIKit.GAP_XS},
		{top = margins.x, bottom = margins.y, row = true, gap = UIKit.GAP_S},
		{top = margins.x, bottom = margins.y, row = true, gap = UIKit.GAP_XS},
		{top = margins.x - 1, bottom = margins.y, row = true, gap = UIKit.GAP_XS},  # (ink from row 5, right under the lumps: Thai)
		{top = 2 + above, bottom = 2 + below, row = true, gap = UIKit.GAP_S},
	]
	if small:  # (its line box, the ink measured on the rows' own texts: Devanagari 12 px 0 .. 12 of 16)
		var texts: Array[String] = []
		for item: Dictionary in Abilities.LIST:
			texts.append(Abilities.display_name(item.id))
			texts.append(Abilities.tag(item.id))
		var ink := UIKit.ink_rows(texts, small)
		var line := int(small.get_height(UIKit.FONT))
		var top := UIKit.PANEL_INK_TOP - ink.x
		var bottom := maxi(0, UIKit.PANEL_INK_BOTTOM + ink.y - line)  # (the tag's last ink on h - 4)
		for gap: int in [UIKit.GAP_S, UIKit.GAP_XS]:
			steps.append({top = top, bottom = bottom + 1, row = true, gap = gap, small = true})
			steps.append({top = top, bottom = bottom, row = true, gap = gap, small = true})
	for step: Dictionary in steps:
		if step.row and not hint_fits_row:
			continue
		var on_small: bool = step.get("small", false)
		var line := int(small.get_height(UIKit.FONT)) if on_small else UIKit.line_h()
		var tag_pitch := line if on_small else UIKit.dense_pitch()
		var block_h := line + tag_pitch  # name + tag: 7 + 11 = 18 in English
		var panel_h: int = block_h + step.top + step.bottom
		_ability_plan = {top = int(area.position.y), inset_top = step.top, panel_h = panel_h, pitch = panel_h + step.gap, gap = step.gap,
			block_h = block_h, tag_pitch = tag_pitch, small_font = small if on_small else null, hint_in_row = step.row}
		var need: int = count * panel_h + (count - 1) * step.gap + (0 if step.row else UIKit.GAP_M + _hint_h(1))
		if need <= area.size.y:
			return
	# None fits (a tall script with no smaller size: Arabic): the clean rows on pages (docs/ui-rules.md
	# section 10.1, per-locale paging), the hint under each page's rows, a page button on the bottom row.
	var panel_h := margins.x + UIKit.line_h() + UIKit.dense_pitch() + margins.y + 1
	var per_page := UIKit.row_budget(area.size.y - UIKit.GAP_M - _hint_h(1), panel_h, UIKit.GAP_S)
	_ability_plan = {top = int(area.position.y), inset_top = margins.x, panel_h = panel_h, pitch = panel_h + UIKit.GAP_S, gap = UIKit.GAP_S,
		block_h = UIKit.line_h() + UIKit.dense_pitch(), tag_pitch = UIKit.dense_pitch(), small_font = null, hint_in_row = false,
		per_page = maxi(1, per_page), pages = ceili(count / float(maxi(1, per_page)))}


## Height of `lines` hint lines with the marks drawn outside their line boxes.
func _hint_h(lines: int) -> int:
	return UIKit.text_block_h(lines) + int(UIKit.metrics().ink_above) + int(UIKit.metrics().ink_below)


## The level bar's top under a button's top: centred on it (3 in English).
func _bar_offset() -> int:
	return floori((UIKit.button_h() - BAR_HEIGHT) / 2.0)


## The title centred between the tab row and its mirror on the right (the balance pod is narrower):
## a translation wider than that room steps down to the 8 px font on the tabs' text line.
func _fit_title(left: float) -> void:
	var title: Label = null
	for child in get_children():
		if child is Label and child.get_theme_font_size("font_size") == UIKit.FONT_BIG:
			title = child
	if title == null:
		return
	var room := Rect2(left, UIKit.title_top(), UIKit.SCREEN.x - 2.0 * left, UIKit.title_h())
	var w := UIKit.text_w(title.text, UIKit.FONT_BIG)
	if w <= room.size.x:
		return
	# Wider than the room centred between the tabs and their mirror: the 16 px title keeps its size,
	# moved off the centre just enough to clear the tabs, up to GAP_M from the balance pod (as wide as its
	# count with one digit more; fix pass F3a: AMÉLIORATIONS, POTENZIAMENTI, ULEPSZENIA, GELİŞTİRMELER,
	# УЛУЧШЕНИЯ dropped to the 8 px font)
	var style := UIKit.panel_style(true)
	var digits := maxi(UIKit.text_w(str(maxi(Progress.coins(), 0))), UIKit.text_w(str(maxi(Progress.tickets, 0)))) + UIKit.text_w("0")
	var pod_w := style.get_margin(SIDE_LEFT) + style.get_margin(SIDE_RIGHT) + 8 + UIKit.GAP_S + digits
	var to := UIKit.SCREEN.x - UIKit.EDGE - pod_w - UIKit.GAP_M
	for from: float in [left - UIKit.GAP_M + UIKit.GAP_L, left]:  # (GAP_L from the tabs where it fits, else GAP_M)
		if w <= to - from:
			title.position.x = clampf(UIKit.center_x(w), from, to - w)
			title.size.x = w
			return
	var fit := UIKit.fit_text(title, room, Vector2.ZERO, 1)
	if fit.font_size == UIKit.FONT:
		title.position.y = UIKit.EDGE + UIKit.button_v_margins().x
		title.size.y = UIKit.line_h()


## The hint under the page's rows, centred between their last panel and the bottom row (two lines
## on COINS, one on TICKETS / ABILITIES), or on the bottom row itself (_ability_plan.hint_in_row).
func _place_hint() -> void:
	hint.remove_theme_font_override("font")
	if page == "abilities" and _ability_plan.get("hint_in_row", false):
		hint.offset_top = UIKit.bottom_row_y() + UIKit.button_v_margins().x
		hint.offset_bottom = hint.offset_top + UIKit.line_h() + 2
		return
	var lines := 1 if page != "coins" else 2
	# A translated line wider than the text column (EDGE in from each side) breaks onto two at the space
	# that balances them (fix pass R3: the autowrap left one word alone on the second line, pseudo's
	# COINS note); a line with no such space (CJK, Thai) wraps inside the column.
	var column := UIKit.SCREEN.x - 2.0 * UIKit.EDGE
	if UIKit.text_w(hint.text) > column:
		var broken: Array[String] = []
		for line in hint.text.split("\n"):
			broken.append(UIKit.break_line(line, int(column)) if UIKit.text_w(line) > column else line)
		hint.text = "\n".join(broken)
	var wide := UIKit.text_w(hint.text) > column
	hint.autowrap_mode = UIKit.autowrap_mode() if wide else TextServer.AUTOWRAP_OFF
	hint.offset_left = UIKit.EDGE if wide else 0.0
	hint.offset_right = -UIKit.EDGE if wide else 0.0
	if wide:
		lines = UIKit.wrapped_lines(hint.text, column)
	else:
		lines = maxi(lines, hint.text.count("\n") + 1)
	var hint_height := UIKit.text_block_h(lines)  # 7 / 7 + LINE_SPACING + 7 in English
	var font: Font = UIKit.font_for()
	var line_h := UIKit.line_h()
	if page == "coins" and _coin_plan.get("hint_small", false):
		var small: Font = get_node("/root/Language").small_font(UIKit.locale())
		if small:
			hint.add_theme_font_override("font", small)
			font = small
			line_h = int(small.get_height(UIKit.FONT))
			hint_height = lines * line_h + (lines - 1) * UIKit.line_spacing()
	var rows_bottom: int = _rows_bottom[page]
	hint.offset_top = rows_bottom + floori((UIKit.bottom_row_y() - rows_bottom - hint_height) / 2.0)
	if page == "coins" and UIKit.tall_script():
		_clear_hint_of_rows(font, line_h, lines, rows_bottom)
	hint.offset_bottom = hint.offset_top + hint_height + 2


## A taller script's COINS hint, centred by its line boxes, can start its ink right under the last row's
## drips (Devanagari's upper matras: 1 clear row, then 0 with the 22 px rows of fix pass R2): it moves down
## until its first ink is GAP_XS clear rows under the drips (the panel's outline on row `rows_bottom`, its
## drips on the next), as far as its last ink stays GAP_XS clear over the bottom row (fix pass R3).
func _clear_hint_of_rows(font: Font, line_h: int, lines: int, rows_bottom: int) -> void:
	var texts := hint.text.split("\n")
	if texts.size() != lines:  # (wrapped by the label: no line of its own to measure)
		return
	var first := int(hint.offset_top) + UIKit.ink_rows([texts[0]], font).x
	var last := int(hint.offset_top) + (lines - 1) * (line_h + UIKit.line_spacing()) + UIKit.ink_rows([texts[-1]], font).y
	var want := rows_bottom + 2 + UIKit.GAP_XS
	var room := (UIKit.bottom_row_y() - 1 - UIKit.GAP_XS) - last
	if first < want:
		hint.offset_top += clampi(want - first, 0, maxi(room, 0))


## ABILITIES on pages (_plan_abilities): shows page `index` (wrapping) and its rows only, the page button's
## n/m, and focuses the page's first + (unless `focus` is off).
func _show_ability_page(index: int, focus := true) -> void:
	var pages: int = _ability_plan.get("pages", 1)
	_ability_page_index = posmod(index, pages)
	for i in _ability_row_nodes.size():
		for node: CanvasItem in _ability_row_nodes[i]:
			node.visible = i / int(_ability_plan.per_page) == _ability_page_index
	ability_page_button.text = _ability_page_text()
	if focus:
		var first: Button = ability_rows[Abilities.LIST[_ability_page_index * int(_ability_plan.per_page)].id].plus
		(first if Progress.abilities_open() and first.focus_mode != Control.FOCUS_NONE else ability_page_button).grab_focus()


func _ability_page_text() -> String:
	return "%d/%d" % [_ability_page_index + 1, int(_ability_plan.get("pages", 1))]


func _make_page() -> Control:
	var page_root := Control.new()
	page_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page_root)
	page_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return page_root


## Shows the COINS or TICKETS tab and focuses its first + (or the TICKETS tab, while the workshop
## is still shut).
func show_page(which: String) -> void:
	UIKit.relayout(self)  # (right-to-left: lay out in LTR coordinates, mirrored at the frame's end)
	if which == "tickets" and ticket_page == null or which == "abilities" and ability_page == null \
			or not which in ["coins", "tickets", "abilities"]:
		which = "coins"
	page = which
	var tickets := page != "coins"
	coin_page.visible = page == "coins"
	if ticket_page != null:
		ticket_page.visible = page == "tickets"
	if ability_page != null:
		ability_page.visible = page == "abilities"
	for pair: Array in [[coins_tab, "coins"], [tickets_tab, "tickets"], [abilities_tab, "abilities"]]:
		if pair[0] != null:
			UIKit.set_selected(pair[0], page == pair[1])
	pod_icon.texture = load(UIKit.UI_DIR + ("icon_ticket.png" if tickets else "icon_coin.png"))
	if ability_page_button != null:
		ability_page_button.visible = page == "abilities"
	_refresh()
	var first: Button = null
	if page == "abilities":
		var shown := _ability_page_index * int(_ability_plan.get("per_page", 0))
		first = ability_rows[Abilities.LIST[shown].id].plus if Progress.abilities_open() else abilities_tab
	elif tickets:
		first = ticket_rows[Workshop.LIST[0].id].plus if Progress.workshop_open() else tickets_tab
	elif not rows.is_empty():
		first = rows[Upgrades.LIST[0].id].plus
	if first:
		first.grab_focus()
	skin_text.recolor.call_deferred()


## A COINS row on one line, everything centered on the panel's middle (y + 9.5): name, bar, - / +,
## cost. Every row looks the same (no tag on any track, D12).
func _make_row(parent: Control, upgrade: Dictionary, y: int) -> void:
	var inset: int = _coin_plan.inset
	UIKit.add_panel(parent, Rect2(10, y - 2, 300, _coin_plan.panel_h))
	var button_y := y - 2 + inset  # (y + 3 in English)
	var text_y := button_y + UIKit.button_v_margins().x  # the buttons' text line (y + 6 in English)
	var name_label := UIKit.make_label(Upgrades.display_name(upgrade.id), UIKit.FONT, UIKit.GOLD if upgrade.get("dev", false) else UIKit.TEXT)
	name_label.position = Vector2(18, text_y)
	parent.add_child(name_label)
	var pips := _make_pips(parent, Upgrades.max_level(upgrade.id), button_y + _bar_offset() - 3)
	var minus := UIKit.make_button("-", func() -> void: _change(upgrade.id, false), Vector2(16, UIKit.button_h()))
	minus.position = Vector2(MINUS_X, button_y)
	parent.add_child(minus)
	var plus := UIKit.make_button("+", func() -> void: _change(upgrade.id, true), Vector2(16, UIKit.button_h()))
	plus.position = Vector2(PLUS_X, button_y)
	parent.add_child(plus)
	var cost := UIKit.make_label("", UIKit.FONT, UIKit.TEXT_DIM)
	cost.position = Vector2(COST_X, text_y)
	parent.add_child(cost)
	rows[upgrade.id] = {pips = pips, minus = minus, plus = plus, cost = cost, name = name_label, y = y}


## A taller script's tag whose own ink (a slimy digit's drips under it: zh_TW `3X3爆破`, hi `बम 3X3`)
## comes nearer the panel's bottom lumps than one clear row (its last ink over row h - PANEL_INK_BOTTOM - 1)
## goes up by the rows it is over, as far as its line box's empty top rows allow (2 clear rows kept
## under the name's ink): the plan places lines by the script's ink, these digits drip 1-2 rows past it.
static func _lift_tag(tag: Label, name_label: Label, panel_end: int, font: Font) -> void:
	var f: Font = font if font else UIKit.font_for()
	var texts: Array[String] = [tag.text]
	var tag_ink := UIKit.ink_rows(texts, f, UIKit.FONT, true)
	var over := int(tag.position.y) + tag_ink.y - (panel_end - UIKit.PANEL_INK_BOTTOM - 1)
	if over <= 0:
		return
	texts = [name_label.text]
	var name_ink := UIKit.ink_rows(texts, f, UIKit.FONT, true)
	var room := (int(tag.position.y) + tag_ink.x - 1) - (int(name_label.position.y) + name_ink.y) - 3
	tag.position.y -= clampi(over, 0, maxi(room, 0))


## An ABILITIES row: the icon (2x), name over its short tag, 3 pips, + and the price with the ticket
## icon.
func _make_ability_row(item: Dictionary, y: int) -> void:
	var plan := _ability_plan
	UIKit.add_panel(ability_page, Rect2(10, y - 2, 300, plan.panel_h))
	var name_y: int = y - 2 + plan.inset_top  # the name over its tag (y + 2 in English), the block's middle row:
	var block_h: int = plan.block_h
	var icon := Abilities.make_icon(item.id, 2)
	icon.position = Vector2(17, name_y + floori((block_h - 16) / 2.0))  # (y + 3)
	ability_page.add_child(icon)
	var name_label := UIKit.make_label(Abilities.display_name(item.id), UIKit.FONT, UIKit.TEXT)
	name_label.position = Vector2(40, name_y)
	ability_page.add_child(name_label)
	var tag := UIKit.make_label(Abilities.tag(item.id), UIKit.FONT, UIKit.TEXT_DIM)
	tag.position = Vector2(40, name_y + plan.tag_pitch)  # (y + 13)
	ability_page.add_child(tag)
	if plan.small_font != null:  # (Devanagari's smaller crisp size: the rows fit the page)
		for label: Label in [name_label, tag]:
			label.add_theme_font_override("font", plan.small_font)
	if UIKit.tall_script():
		_lift_tag(tag, name_label, y - 2 + int(plan.panel_h), plan.small_font)
	var button_y := name_y + ceili((block_h - UIKit.button_h()) / 2.0)  # (y + 5)
	var pips := _make_pips(ability_page, Abilities.max_level(item.id), button_y + _bar_offset() - 3)
	var plus := UIKit.make_button("+", func() -> void: _buy_ability(item.id), Vector2(16, UIKit.button_h()))
	plus.position = Vector2(PLUS_X, button_y)
	ability_page.add_child(plus)
	var price := HBoxContainer.new()
	price.add_theme_constant_override("separation", 2)
	price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price.position = Vector2(COST_X, button_y + UIKit.button_v_margins().x)  # the price text on the + button's text row (y + 8)
	ability_page.add_child(price)
	var cost := UIKit.make_label("", UIKit.FONT, UIKit.TEXT_DIM)
	price.add_child(cost)
	var ticket := UIKit.make_icon("ticket", Color.WHITE)
	price.add_child(ticket)
	ability_rows[item.id] = {icon = icon, name = name_label, tag = tag, pips = pips, plus = plus, cost = cost, ticket = ticket}


## A workshop row: name, effect now -> next, 3 pips, + and the price with the ticket icon.
func _make_ticket_row(item: Dictionary, y: int) -> void:
	UIKit.add_panel(ticket_page, Rect2(10, y - 2, 300, TICKET_ROW_HEIGHT - 2))
	var name_label := UIKit.make_label(Workshop.display_name(item.id), UIKit.FONT, UIKit.TEXT)
	name_label.position = Vector2(18, y + 1)
	ticket_page.add_child(name_label)
	var about := UIKit.make_label("", UIKit.FONT, UIKit.TEXT_DIM)
	about.position = Vector2(18, y + 11)
	ticket_page.add_child(about)
	var pips := _make_pips(ticket_page, Workshop.max_level(item.id), y)
	var plus := UIKit.make_button("+", func() -> void: _buy_workshop(item.id), Vector2(16, UIKit.BUTTON_H))
	plus.position = Vector2(PLUS_X, y)
	ticket_page.add_child(plus)
	var price := HBoxContainer.new()
	price.add_theme_constant_override("separation", 2)
	price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price.position = Vector2(COST_X, y + 2)
	ticket_page.add_child(price)
	var cost := UIKit.make_label("", UIKit.FONT, UIKit.TEXT_DIM)
	price.add_child(cost)
	var icon := UIKit.make_icon("ticket", Color.WHITE)
	price.add_child(icon)
	ticket_rows[item.id] = {pips = pips, plus = plus, cost = cost, icon = icon, about = about}


func _make_pips(parent: Control, count: int, y: int) -> Array[ColorRect]:
	var pips: Array[ColorRect] = []
	var left := PIPS_RIGHT - BAR_WIDTH
	for i in count:
		var edge_a := left + (BAR_WIDTH + PIP_GAP) * i / count  # whole pixels; equal when count divides 83 + 1 - ...
		var edge_b := left + (BAR_WIDTH + PIP_GAP) * (i + 1) / count - PIP_GAP
		var pip := ColorRect.new()
		pip.position = Vector2(edge_a, y + 3)
		pip.size = Vector2(edge_b - edge_a, BAR_HEIGHT)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(pip)
		pips.append(pip)
	return pips


func _change(id: String, up: bool) -> void:
	var before: int = Progress.upgrade_level(id)
	var changed: bool = Progress.buy_upgrade(id) if up else Progress.refund_upgrade(id)
	if changed and up and id == "brightness":
		_show_preview(Upgrades.reveal_radius(before), Upgrades.reveal_radius(before + 1))
	if changed and up:
		_upgrade_sound(Progress.upgrade_level(id), Upgrades.max_level(id), rows[id].pips)
	elif changed:
		_play("refund", -6.0)
	_refresh()


## The row's + opens the confirm (nothing is spent yet).
func _buy_workshop(id: String) -> void:
	if confirm.visible or _buy_guarded:
		return
	if not Progress.can_buy_workshop(id):
		return
	_confirm_id = id
	_confirm_kind = "workshop"
	var next_level: int = Progress.workshop_level(id) + 1
	# i18n: {name} = an upgrade name, {level} = the level being bought; max 140px, 1 line
	confirm_label.text = Loc.t("upgrades.buy_confirm", "BUY {name} {level}?", {name = Workshop.display_name(id), level = next_level})
	confirm_price.text = str(Progress.workshop_cost(id))
	confirm.visible = true
	_blocker.visible = true
	if _confirm_lock.is_empty():
		_confirm_lock = UIKit.lock_focus(self, confirm)
	confirm_back.grab_focus()


## An ABILITIES row's + opens the confirm (nothing is spent yet): BUY SLIME RIFLE 2? / price.
func _buy_ability(id: String) -> void:
	if confirm.visible or _buy_guarded:
		return
	if not Progress.can_buy_ability(id):
		return
	_confirm_id = id
	_confirm_kind = "ability"
	# i18n: {name} = an ability name, {level} = the level being bought; max 140px, 1 line
	confirm_label.text = Loc.t("upgrades.buy_confirm", "BUY {name} {level}?", {name = Abilities.display_name(id), level = Progress.ability_level(id) + 1})
	confirm_price.text = str(Progress.ability_cost(id))
	confirm.visible = true
	_blocker.visible = true
	if _confirm_lock.is_empty():
		_confirm_lock = UIKit.lock_focus(self, confirm)
	confirm_back.grab_focus()


func _end_buy_guard() -> void:
	_buy_guarded = false


func _buy_confirmed() -> void:
	var id := _confirm_id
	var kind := _confirm_kind
	if id == "" or _buy_guarded:
		return
	_buy_guarded = true
	get_tree().create_timer(BUY_GUARD_TIME, true, false, true).timeout.connect(_end_buy_guard)
	_close_confirm(false)
	if kind == "ability":
		if Progress.buy_ability(id):
			_upgrade_sound(Progress.ability_level(id), Abilities.max_level(id), ability_rows[id].pips)
	elif Progress.buy_workshop(id):
		_upgrade_sound(Progress.workshop_level(id), Workshop.max_level(id), ticket_rows[id].pips)
	_refresh()
	var focus_rows := ability_rows if kind == "ability" else ticket_rows
	if focus_rows.has(id):
		(focus_rows[id].plus as Button).grab_focus()


func close_confirm() -> void:
	_close_confirm(true)


func _close_confirm(refocus: bool) -> void:
	if not confirm.visible:
		return
	confirm.visible = false
	_blocker.visible = false
	UIKit.unlock_focus(_confirm_lock)
	var id := _confirm_id
	var focus_rows := ability_rows if _confirm_kind == "ability" else ticket_rows
	_confirm_id = ""
	_confirm_kind = ""
	if refocus and focus_rows.has(id):
		(focus_rows[id].plus as Button).grab_focus()


func _build_confirm() -> void:
	var parts := UIKit.add_ticket_confirm(self, _buy_confirmed, close_confirm, UIKit.TEXT)
	_blocker = parts.blocker
	confirm = parts.panel
	confirm_label = parts.label
	confirm_price = parts.price
	confirm_buy = parts.buy
	confirm_back = parts.back


## BRIGHTNESS bought: for 1 s the hint area shows a disc at the old light radius and a ring at the
## new one (to scale), so the jump is seen (a picture only, no text). Centered on the screen.
func _show_preview(old_radius: float, new_radius: float) -> void:
	if preview != null:
		preview.queue_free()
	var rows_bottom: int = _rows_bottom["coins"]
	var top := rows_bottom + 2
	var bottom := 162
	var scale := minf(0.7, float(bottom - top) / 2.0 / new_radius)
	var center := Vector2(160, (top + bottom) / 2.0)
	var skin := Progress.skin_color()
	var canvas := Control.new()  # (the draw lambda keeps its own reference: `preview` is cleared later)
	preview = canvas
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(func() -> void:
		canvas.draw_circle(center, new_radius * scale, Color(skin, 0.14))
		canvas.draw_circle(center, old_radius * scale, Color(skin, 0.42))
		canvas.draw_arc(center, new_radius * scale, 0.0, TAU, 48, skin, 1.0, false))
	canvas.queue_redraw()
	hint.visible = false
	var timer := Timer.new()  # a child of the preview: replaced or freed with it
	timer.one_shot = true
	timer.wait_time = PREVIEW_TIME
	timer.timeout.connect(_end_preview)
	canvas.add_child(timer)
	timer.start()


func _end_preview() -> void:
	if preview != null:
		preview.queue_free()
		preview = null
	hint.visible = true


## The power-up (a rising arpeggio and lock-in blip, a little higher for each level; the track's last level
## adds a run of sparkles) and a gold pulse over the bar's pips (none with Reduce Motion). `last_played`
## says which sound it was (tests).
var last_played := ""


func _upgrade_sound(level: int, top_level: int, pips: Array = []) -> void:
	var top := maxi(top_level - 1, 1)
	_play("upgrade_max" if level >= top_level else "upgrade", -4.0, 1.0 + 0.3 * (level - 1) / top)
	if not Progress.reduce_motion and not pips.is_empty():
		var tween := create_tween().set_parallel(true)
		for pip: ColorRect in pips:
			pip.modulate = Color(2.2, 1.8, 0.9)
			tween.tween_property(pip, "modulate", Color.WHITE, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _play(sound: String, volume_db := 0.0, pitch := 1.0) -> void:
	last_played = sound
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play(sound, volume_db, pitch)


## A COINS row's cost: gold FULL in the demo, kept out of the skin recolor (SkinText's group) so the deferred recolor
## doesn't repaint it dim (cleanup audit D1-01); otherwise the skin's dim text colour, back in the group.
func _color_cost(cost: Label, capped: bool, skin: Color) -> void:
	if capped:
		cost.remove_from_group(SkinText.GROUP)
		cost.add_theme_color_override("font_color", UIKit.GOLD)
	else:
		cost.add_to_group(SkinText.GROUP)
		cost.add_theme_color_override("font_color", SkinText.color_for(SkinText.ROLE_DIM, skin))


func _refresh() -> void:
	var tickets := page != "coins"
	coin_label.text = str(maxi(Progress.tickets if tickets else Progress.coins(), 0))  # never negative
	var skin := Progress.skin_color()
	for id: String in rows:
		var row: Dictionary = rows[id]
		var level: int = Progress.upgrade_level(id)
		var cap := Demo.upgrade_cap(id)  # (max_level in the full game)
		_color_pips(row.pips, level, skin, cap)
		var maxed := level >= Upgrades.max_level(id)
		var capped := not maxed and level >= cap  # the demo: the next level is in the full game
		row.cost.text = Loc.t("upgrades.max", "MAX") if maxed else (demo_full_text() if capped else "%d" % Upgrades.cost(id, level))
		_color_cost(row.cost, capped, skin)
		row.plus.disabled = maxed or capped or Progress.coins() < Upgrades.cost(id, level)
		row.minus.disabled = level <= 0
	var open: bool = Progress.workshop_open()
	for id: String in ticket_rows:  # (empty while the workshop is switched off)
		var row: Dictionary = ticket_rows[id]
		var level: int = Progress.workshop_level(id)
		_color_pips(row.pips, level, skin)
		var maxed := level >= Workshop.max_level(id)
		row.cost.text = Loc.t("upgrades.max", "MAX") if maxed else "%d" % Progress.workshop_cost(id)
		row.icon.visible = not maxed
		row.plus.disabled = not Progress.can_buy_workshop(id)
		row.about.text = Workshop.effect_text(id, level)
		row.about.modulate = Color.WHITE if open else Color(1, 1, 1, 0.5)
	var abilities_open: bool = Progress.abilities_open()
	for id: String in ability_rows:
		var row: Dictionary = ability_rows[id]
		var level: int = Progress.ability_level(id)
		_color_pips(row.pips, level, skin)
		var maxed := level >= Abilities.max_level(id)
		var full := not Demo.ability_open(id)  # the demo: only its abilities
		row.cost.text = Loc.t("upgrades.max", "MAX") if maxed else (demo_full_text() if full else "%d" % Progress.ability_cost(id))
		row.ticket.visible = not maxed and not full
		row.plus.disabled = not Progress.can_buy_ability(id)
		var shade := Color.WHITE if abilities_open else Color(1, 1, 1, 0.5)
		row.icon.modulate = shade
		row.tag.modulate = shade
	if page == "abilities":
		hint.text = ability_hint() if abilities_open else tickets_locked_text()
	elif tickets:
		hint.text = tickets_hint_text() if open else tickets_locked_text()
	else:
		# i18n: two lines, each max 300px
		hint.text = Loc.lines([
			Loc.t("upgrades.hint_coins.1", "COINS HIDE AT DEAD ENDS IN THE STORY MAZES"),
			# i18n: demo build (each upgrade stops at its own demo cap), max 300px, 1 line
			Loc.t("upgrades.demo_caps", "MORE UPGRADE LEVELS IN THE FULL GAME") if Demo.on()
				else Loc.t("upgrades.hint_coins.2", "TAKE COINS BACK OUT ANY TIME"),
		])
	_place_hint()


static func tickets_hint_text() -> String:
	if Playtest.tickets_locked():
		return tickets_locked_text()
	# i18n: bottom hint, max 300px; wraps onto 2 lines past that (inside the 312 px column), lines 2
	return Loc.t("upgrades.hint_tickets", "TICKETS FROM THE RANDOMIZER - OFF IN HARD MODE")


static func tickets_locked_text() -> String:
	if Playtest.tickets_locked():
		# i18n: bottom hint (playtest build), max 300px, 1 line
		return Loc.t("upgrades.hint_tickets_full_game", "TICKETS AND ABILITY UPGRADES: FULL GAME")
	# i18n: bottom hint, max 300px, 1 line
	return Loc.t("upgrades.hint_tickets_locked", "EARN TICKETS IN THE RANDOMIZER FIRST")


## The ABILITIES hint for the device in use (Platform.last_input): keys, pad buttons or the touch buttons.
static func ability_hint() -> String:
	var keys := []
	for id in Abilities.ids():
		var action := Abilities.action(id)
		keys.append(Platform.prompt_for(action, Progress.key_name(Progress.bindings.get(action, 0))))
	if Platform.using_pad():
		# i18n: {a} {b} {c} {d} = four pad button names (LB, Y, RB, LS...), not translated; bottom hint, max 300px, 1 line
		return Loc.t("upgrades.hint_pad", "PAD {a} {b} {c} {d} - RANDOM MAZES", {a = keys[0], b = keys[1], c = keys[2], d = keys[3]})
	if UIKit.touch_active() or Platform.is_mobile_native():
		# i18n: bottom hint, max 300px, 1 line
		return Loc.t("upgrades.hint_touch", "TAP THEIR BUTTONS - RANDOM MAZES")
	# i18n: {a} {b} {c} {d} = four key names (1, 2, 3, M ...), not translated; bottom hint, max 300px, 1 line
	return Loc.t("upgrades.hint_keys", "KEYS {a} {b} {c} {d} - RANDOM MAZES", {a = keys[0], b = keys[1], c = keys[2], d = keys[3]})


## The demo's lock on a cost: FULL (the next level / the ability is in the full game).
static func demo_full_text() -> String:
	# i18n: upgrade row cost column (demo build), max 40px, 1 line
	return Loc.t("upgrades.demo_full", "FULL")


func _color_pips(pips: Array, level: int, skin: Color, cap := 99) -> void:
	for i in pips.size():
		var pip := pips[i] as ColorRect
		var on: bool = i < level
		# UI-32, the HUD meter's segment style: a filled pip is the skin's goo with a 1 px lit top row; an empty one is
		# the sunken track inside a hollow 1 px outline (past the demo's cap: a darker, locked outline).
		pip.color = skin if on else HudTrack.COLOR
		var seg := pip.get_node_or_null("Seg") as Control
		if seg == null:
			seg = HudTrack.new()
			seg.name = "Seg"
			seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pip.add_child(seg)
		seg.position = Vector2.ZERO
		seg.size = pip.size
		seg.set("filled", on)
		seg.set("outline", Color(skin, 0.55) if i < cap else Color8(60, 56, 78))
		seg.queue_redraw()


## One upgrade pip's overlay (UI-32): the lit top row of a filled pip, the hollow outline of an empty one.
class HudTrack extends Control:
	const COLOR := Color8(40, 34, 52)  # (the HUD meter's sunken track)
	var filled := false
	var outline := Color.WHITE

	func _draw() -> void:
		if filled:
			draw_rect(Rect2(0, 0, size.x, 1), Color(1, 1, 1, 0.35))
		else:
			draw_rect(Rect2(Vector2.ZERO, size), outline, false, 1.0)


## Leaves: back into the level after a dry-up, otherwise to the hub.
func _leave() -> void:
	var to_game: bool = Progress.return_to_game
	Progress.return_to_game = false
	if to_game:
		DevLog.route(get_tree(), "UPGRADES return")
	UIKit.go(get_tree(), UIKit.GAME_SCENE if to_game else UIKit.HUB_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if confirm != null and confirm.visible and (event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel")):
		close_confirm()  # Esc closes the confirm first, then the screen
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
		_leave()
	elif (event.is_action_pressed("tab_next") or event.is_action_pressed("tab_prev")) and (confirm == null or not confirm.visible):
		var tabs := _tab_pages()  # LB / RB on a gamepad: the previous / next tab
		if tabs.size() > 1:
			# (RB = the tab to the right: in a right-to-left layout the tabs are mirrored, so that is the previous one)
			var step := (1 if event.is_action_pressed("tab_next") else -1) * UIKit.reading_dir()
			show_page(tabs[(tabs.find(page) + step + tabs.size()) % tabs.size()])
			get_viewport().set_input_as_handled()


## The tabs shown, left to right (page names).
func _tab_pages() -> Array[String]:
	var out: Array[String] = []
	for pair: Array in [[coins_tab, "coins"], [abilities_tab, "abilities"], [tickets_tab, "tickets"]]:
		if pair[0] != null:
			out.append(pair[1])
	return out
