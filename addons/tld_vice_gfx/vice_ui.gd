extends CanvasLayer
## GTA 6 / Vice-themed Live In-Game Graphics Configurator (F8 menu, F6 split compare)

var controller: Node

var _panel: PanelContainer
var _fps_badge: Label
var _status_lbl: Label
var _time_lbl: Label
var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _preset_buttons: Dictionary = {}
var _sliders: Dictionary = {}
var _toggles: Dictionary = {}
var _option_btns: Dictionary = {}
var _active_tab := 0
var _syncing := false
var _mouse_unlocked := false

const COL_BG := Color("0f111af0")
const COL_CARD := Color("181c2ae8")
const COL_BORDER := Color("ff6596aa")
const COL_PINK := Color("ff5e8a")
const COL_GOLD := Color("ffb85c")
const COL_CYAN := Color("5be3f5")
const COL_TEXT := Color("f0f3f9")
const COL_DIM := Color("9aa6ba")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 112
	_build_ui()
	_sync_from_cfg()

func _exit_tree() -> void:
	release_cursor()

func release_cursor() -> void:
	if not _mouse_unlocked:
		return
	_mouse_unlocked = false
	var core := get_node_or_null("/root/Core")
	if is_instance_valid(core) and core.has_method("release_free_mouse"):
		core.call("release_free_mouse", self)

func _set_open(open: bool) -> void:
	if not is_instance_valid(_panel):
		return
	_panel.visible = open
	var core := get_node_or_null("/root/Core")
	if open:
		if not _mouse_unlocked:
			_mouse_unlocked = true
			if is_instance_valid(core) and core.has_method("request_free_mouse"):
				core.call("request_free_mouse", self)
			else:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_sync_from_cfg()
		refresh_telemetry()
	else:
		release_cursor()
	_update_badge()

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey):
		return
	var ke := e as InputEventKey
	if not ke.pressed or ke.echo:
		return
	var fo := get_viewport().gui_get_focus_owner()
	if fo is LineEdit or fo is TextEdit:
		return
	if ke.alt_pressed or ke.ctrl_pressed or ke.meta_pressed:
		return
	var code: int = ke.keycode if ke.keycode != KEY_NONE else ke.physical_keycode
	if code == KEY_F8:
		_set_open(not _panel.visible)
		get_viewport().set_input_as_handled()
	elif code == KEY_F6:
		if is_instance_valid(controller) and controller.has_method("toggle_split_compare"):
			controller.call("toggle_split_compare")
			_sync_from_cfg()
		get_viewport().set_input_as_handled()
	elif code == KEY_ESCAPE and _panel.visible:
		_set_open(false)
		get_viewport().set_input_as_handled()

# ---------------- UI Construction ----------------

func _make_box(bg: Color, border: Color, radius: int = 8, pad: int = 12, bw: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s

func _style_btn(b: Button, bg: Color, hover: Color, border: Color, text_col: Color = COL_TEXT, radius: int = 6) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", COL_GOLD)
	b.add_theme_stylebox_override("normal", _make_box(bg, border, radius, 7, 1))
	b.add_theme_stylebox_override("hover", _make_box(hover, COL_GOLD, radius, 7, 1))
	b.add_theme_stylebox_override("pressed", _make_box(bg.darkened(0.2), COL_PINK, radius, 7, 1))

func _lbl(parent: Node, text: String, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _build_ui() -> void:
	# Corner FPS badge
	_fps_badge = Label.new()
	_fps_badge.position = Vector2(18, 42)
	_fps_badge.add_theme_font_size_override("font_size", 14)
	_fps_badge.add_theme_color_override("font_color", COL_GOLD)
	_fps_badge.add_theme_constant_override("outline_size", 4)
	_fps_badge.add_theme_color_override("font_outline_color", Color("0b0d14e0"))
	_fps_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fps_badge.visible = false
	add_child(_fps_badge)

	# Main floating configurator panel
	_panel = PanelContainer.new()
	_panel.position = Vector2(22, 22)
	_panel.custom_minimum_size = Vector2(510, 620)
	_panel.add_theme_stylebox_override("panel", _make_box(COL_BG, COL_BORDER, 12, 16, 2))
	_panel.visible = false
	add_child(_panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	_panel.add_child(root_v)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_v.add_child(hdr)

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_v)
	_lbl(title_v, "THE LONG DRIVE  •  GODOT 4.8  •  v1.1", 11, COL_PINK)
	_lbl(title_v, "VICE / GTA 6 ULTRA GRAPHICS", 19, COL_GOLD)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(34, 34)
	_style_btn(close_btn, Color("251a2e"), Color("422248"), COL_PINK, COL_TEXT, 8)
	close_btn.pressed.connect(func() -> void: _set_open(false))
	hdr.add_child(close_btn)

	_status_lbl = _lbl(root_v, "Инициализация...", 12, COL_CYAN)

	# Top master toggle + split compare quick bar
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	root_v.add_child(top_bar)
	_add_inline_toggle(top_bar, "enabled", "Графика GTA 6")
	_add_inline_toggle(top_bar, "split_compare", "Сравнение (F6)")
	_add_inline_toggle(top_bar, "fps_badge", "FPS HUD")

	# Tab strip
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 6)
	root_v.add_child(tab_row)
	var tab_names := ["Пресеты", "Свет и Мир", "Небо и Лучи", "Камера и Цвет"]
	for i in tab_names.size():
		var tb := Button.new()
		tb.text = tab_names[i]
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.add_theme_font_size_override("font_size", 13)
		tb.pressed.connect(_select_tab.bind(i))
		tab_row.add_child(tb)
		_tab_buttons.append(tb)

	# Scrollable tab body
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(474, 370)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(scroll)

	var page_holder := VBoxContainer.new()
	page_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page_holder)

	_tab_pages.append(_build_presets_page(page_holder))
	_tab_pages.append(_build_lighting_page(page_holder))
	_tab_pages.append(_build_sky_page(page_holder))
	_tab_pages.append(_build_camera_page(page_holder))
	_select_tab(0)

	# Footer
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	root_v.add_child(foot)

	var reset_btn := Button.new()
	reset_btn.text = "Сбросить настройки"
	reset_btn.add_theme_font_size_override("font_size", 12)
	_style_btn(reset_btn, Color("202436"), Color("332944"), Color("556078"), COL_TEXT)
	reset_btn.pressed.connect(func() -> void:
		if is_instance_valid(controller) and controller.has_method("reset_defaults"):
			controller.call("reset_defaults")
			_sync_from_cfg())
	foot.add_child(reset_btn)

	var hint := _lbl(foot, "F8 — меню   •   F6 — до/после   •   Esc — закрыть", 11, COL_DIM)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func _make_page(parent: Node) -> VBoxContainer:
	var p := VBoxContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_constant_override("separation", 8)
	parent.add_child(p)
	return p

func _add_section(parent: Node, title: String) -> void:
	var l := _lbl(parent, title, 12, COL_PINK)
	l.add_theme_color_override("font_color", COL_PINK)

func _add_inline_toggle(parent: Node, key: String, title: String) -> void:
	var cb := CheckButton.new()
	cb.text = title
	cb.focus_mode = Control.FOCUS_NONE
	cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cb.add_theme_font_size_override("font_size", 12)
	cb.add_theme_color_override("font_color", COL_TEXT)
	cb.toggled.connect(func(v: bool) -> void:
		if _syncing or not is_instance_valid(controller):
			return
		controller.call("set_option", key, v, false)
		_update_badge())
	parent.add_child(cb)
	_toggles[key] = cb

func _add_toggle(parent: Node, key: String, title: String) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := _lbl(row, title, 13, COL_TEXT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cb := CheckButton.new()
	cb.focus_mode = Control.FOCUS_NONE
	cb.toggled.connect(func(v: bool) -> void:
		if _syncing or not is_instance_valid(controller):
			return
		controller.call("set_option", key, v, true)
		_refresh_preset_highlight())
	row.add_child(cb)
	_toggles[key] = cb

func _add_slider(parent: Node, key: String, title: String, mn: float, mx: float, step: float, fmt: String = "%.2f") -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	parent.add_child(box)

	var top := HBoxContainer.new()
	box.add_child(top)
	var name_lbl := _lbl(top, title, 13, COL_TEXT)
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var val_lbl := _lbl(top, "", 12, COL_GOLD)

	var sl := HSlider.new()
	sl.min_value = mn
	sl.max_value = mx
	sl.step = step
	sl.focus_mode = Control.FOCUS_NONE
	sl.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	sl.value_changed.connect(func(v: float) -> void:
		if key == "split_pos":
			val_lbl.text = "%.0f%%" % (v * 100.0)
		else:
			val_lbl.text = fmt % v
		if _syncing or not is_instance_valid(controller):
			return
		var mark_custom := key != "split_pos"
		controller.call("set_option", key, int(round(v)) if step >= 1.0 and key in ["ssr_steps"] else v, mark_custom)
		if mark_custom:
			_refresh_preset_highlight())
	box.add_child(sl)
	_sliders[key] = {"slider": sl, "label": val_lbl, "fmt": fmt}

func _add_selector(parent: Node, key: String, title: String, options: Array) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := _lbl(row, title, 13, COL_TEXT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ob := OptionButton.new()
	ob.focus_mode = Control.FOCUS_NONE
	ob.custom_minimum_size = Vector2(185, 28)
	for opt in options:
		ob.add_item(str(opt))
	ob.item_selected.connect(func(idx: int) -> void:
		if _syncing or not is_instance_valid(controller):
			return
		controller.call("set_option", key, idx, true)
		_refresh_preset_highlight())
	row.add_child(ob)
	_option_btns[key] = ob

# ---------------- Tab Pages ----------------

func _build_presets_page(parent: Node) -> Control:
	var p := _make_page(parent)
	_add_section(p, "ПРОФИЛИ ГРАФИКИ (1 КЛИК)")

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	p.add_child(grid)

	var preset_meta := [
		["gta6_vice", "GTA 6: Vice Sunset", "Тёплый закат, SSIL GI, лучи, AgX"],
		["photoreal", "Фотореализм Ultra", "Естественный цвет, чёткий рельеф"],
		["neon_miami", "Неон Майами", "Яркий блум, анаморфик, сумерки"],
		["desert_cinema", "Пустынное Кино", "Контраст 2.35:1, золотая дымка"],
		["performance", "Баланс / FPS+", "Небо и цвет GTA 6 без нагрузки"],
	]
	for item in preset_meta:
		var pid: String = item[0]
		var btn := Button.new()
		btn.text = "%s\n%s" % [item[1], item[2]]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(func() -> void:
			if is_instance_valid(controller) and controller.has_method("apply_preset"):
				controller.call("apply_preset", pid)
				_sync_from_cfg())
		grid.add_child(btn)
		_preset_buttons[pid] = btn

	p.add_child(HSeparator.new())
	_add_section(p, "СРАВНЕНИЕ ДО / ПОСЛЕ (КЛАВИША F6)")
	_add_slider(p, "split_pos", "Позиция разделителя (Оригинал | GTA 6)", 0.05, 0.95, 0.01, "%.0f%%")

	p.add_child(HSeparator.new())
	_add_section(p, "БЫСТРЫЙ ПРОСМОТР ВРЕМЕНИ СУТОК (ОДИНОЧНАЯ ИГРА)")
	_time_lbl = _lbl(p, "Время в мире: --:--", 12, COL_CYAN)

	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 6)
	p.add_child(trow)
	for tp in [["sunrise", "Рассвет"], ["midday", "Полдень"], ["sunset", "Закат GTA 6"], ["dusk", "Сумерки"], ["night", "Ночь"]]:
		var b := Button.new()
		b.text = tp[1]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 12)
		_style_btn(b, Color("1c2033"), Color("342442"), Color("4a5678"), COL_TEXT)
		var kind: String = tp[0]
		b.pressed.connect(func() -> void:
			if is_instance_valid(controller) and controller.has_method("set_time_preset"):
				controller.call("set_time_preset", kind)
				refresh_telemetry())
		trow.add_child(b)

	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", 6)
	p.add_child(frow)
	var freeze_b := Button.new()
	freeze_b.text = "Пауза / Продолжить время"
	freeze_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	freeze_b.add_theme_font_size_override("font_size", 12)
	_style_btn(freeze_b, Color("1a2230"), Color("283448"), Color("465872"), COL_TEXT)
	freeze_b.pressed.connect(func() -> void:
		if is_instance_valid(controller):
			controller.call("set_time_preset", "freeze")
			refresh_telemetry())
	frow.add_child(freeze_b)

	return p

func _build_lighting_page(parent: Node) -> Control:
	var p := _make_page(parent)
	_add_section(p, "ОСВЕЩЕНИЕ И ТОНМАППИНГ")
	_add_selector(p, "tonemap", "Тонмаппинг HDR", ["Filmic", "AgX (GTA 6)", "ACES Cinema"])
	_add_slider(p, "exposure", "Экспозиция", 0.75, 1.40, 0.01)
	_add_slider(p, "sun_boost", "Яркость солнца", 0.75, 1.75, 0.02)
	_add_slider(p, "sky_ambient", "Отражённый свет неба", 0.15, 0.80, 0.02)

	p.add_child(HSeparator.new())
	_add_section(p, "ТЕНИ, ОТРАЖЕНИЯ И GLOBAL ILLUMINATION (FORWARD+)")
	_add_selector(p, "shadow_quality", "Качество теней солнца", ["Штатно", "2K Мягкие", "4K Ультра", "8K Кино"])
	_add_slider(p, "shadow_distance", "Дальность теней (м)", 100.0, 550.0, 10.0, "%.0f м")
	_add_toggle(p, "ssao", "SSAO (глубина контактных теней)")
	_add_slider(p, "ssao_strength", "Сила SSAO", 0.5, 2.8, 0.05)
	_add_toggle(p, "ssil", "SSIL (глобальное отражённое освещение GI)")
	_add_slider(p, "ssil_strength", "Сила SSIL GI", 0.2, 2.2, 0.05)
	_add_toggle(p, "ssr", "SSR (отражения в реальном времени)")
	_add_slider(p, "ssr_steps", "Качество шагов SSR", 24.0, 96.0, 8.0, "%.0f")
	_add_toggle(p, "volumetric_fog", "Объёмный туман и свет (Volumetric Fog)")
	_add_slider(p, "volumetric_density", "Плотность объёмного тумана", 0.0005, 0.006, 0.0002, "%.4f")
	_add_slider(p, "volumetric_anisotropy", "Направленность лучей в тумане", 0.2, 0.90, 0.02)
	_add_slider(p, "car_gloss", "Лак и блеск кузова авто (Clearcoat)", 0.0, 1.0, 0.05)
	_add_toggle(p, "debanding", "Устранение ступенек цвета (Debanding)")
	return p

func _build_sky_page(parent: Node) -> Control:
	var p := _make_page(parent)
	_add_section(p, "ФИЗИЧЕСКОЕ НЕБО VICE / LEONIDA")
	_add_toggle(p, "custom_sky", "Ультра-небо GTA 6 (перистые облака, Млечный путь)")
	_add_slider(p, "vice_vibrance", "Насыщенность палитры Vice", 0.0, 1.2, 0.02)
	_add_slider(p, "sunset_warmth", "Теплота закатов и рассветов", 0.4, 1.5, 0.02)
	_add_slider(p, "cirrus_amount", "Высотные перистые облака", 0.0, 1.0, 0.02)
	_add_slider(p, "milky_way", "Млечный путь и звёзды ночью", 0.0, 1.2, 0.02)
	_add_slider(p, "sun_corona", "Солнечная корона и ореол", 0.0, 1.5, 0.02)

	p.add_child(HSeparator.new())
	_add_section(p, "ЛУЧИ СОЛНЦА И АТМОСФЕРА")
	_add_slider(p, "godrays", "Объёмные лучи солнца (God-Rays)", 0.0, 1.2, 0.02)
	_add_slider(p, "horizon_haze", "Золотая дымка горизонта", 0.0, 1.0, 0.02)
	return p

func _build_camera_page(parent: Node) -> Control:
	var p := _make_page(parent)
	_add_section(p, "ЦВЕТОКОРРЕКЦИЯ И ЧЁТКОСТЬ")
	_add_slider(p, "bloom", "HDR Свечение (Bloom)", 0.0, 1.4, 0.02)
	_add_slider(p, "sharpen", "Резкость деталей (AMD CAS 8-tap)", 0.0, 1.0, 0.02)
	_add_slider(p, "clarity", "Чёткость текстур и рельефа (Clarity)", 0.0, 1.0, 0.02)
	_add_slider(p, "vibrance", "Умная сочность (Vibrance)", -0.2, 0.55, 0.01)
	_add_slider(p, "saturation", "Насыщенность (Saturation)", 0.75, 1.40, 0.01)
	_add_slider(p, "contrast", "Киноконтраст", 0.90, 1.30, 0.01)
	_add_slider(p, "warmth", "Температура (Тепло / Холод)", -0.35, 0.45, 0.01)
	_add_slider(p, "shadow_teal", "Холодный тон теней (Teal)", 0.0, 0.55, 0.01)
	_add_slider(p, "highlight_gold", "Золотой тон светов (Gold)", 0.0, 0.55, 0.01)
	_add_slider(p, "vice_magenta", "Оттенок заката Vice (Magenta)", 0.0, 0.45, 0.01)

	p.add_child(HSeparator.new())
	_add_section(p, "КИНООПТИКА КАМЕРЫ")
	_add_slider(p, "anamorphic", "Анаморфные блики фар и солнца", 0.0, 1.0, 0.02)
	_add_slider(p, "chroma_aberration", "Хроматическая аберрация краёв", 0.0, 0.55, 0.01)
	_add_slider(p, "vignette", "Виньетка объектива", 0.0, 0.75, 0.01)
	_add_slider(p, "film_grain", "Кинозерно 35мм", 0.0, 0.35, 0.01)
	_add_toggle(p, "letterbox", "Широкоэкранные кино-полосы 2.35:1")
	return p

# ---------------- State Sync ----------------

func _select_tab(idx: int) -> void:
	_active_tab = clampi(idx, 0, _tab_pages.size() - 1)
	for i in _tab_pages.size():
		_tab_pages[i].visible = (i == _active_tab)
		var is_cur := (i == _active_tab)
		_style_btn(
			_tab_buttons[i],
			Color("3a1f3c") if is_cur else Color("171b28"),
			Color("4c264e") if is_cur else Color("23293d"),
			COL_GOLD if is_cur else Color("343d54"),
			COL_GOLD if is_cur else COL_DIM,
			6
		)

func _sync_from_cfg() -> void:
	if not is_instance_valid(controller):
		return
	_syncing = true
	var c: Dictionary = controller.get("cfg")
	for k in _toggles:
		if c.has(k):
			(_toggles[k] as CheckButton).button_pressed = bool(c[k])
	for k in _sliders:
		if c.has(k):
			var info: Dictionary = _sliders[k]
			var sl := info.slider as HSlider
			var lbl := info.label as Label
			var v := float(c[k])
			sl.value = v
			if k == "split_pos":
				lbl.text = "%.0f%%" % (v * 100.0)
			else:
				lbl.text = str(info.fmt) % v
	for k in _option_btns:
		if c.has(k):
			var ob := _option_btns[k] as OptionButton
			ob.selected = clampi(int(c[k]), 0, ob.item_count - 1)
	_syncing = false
	_refresh_preset_highlight()
	_update_badge()

func _refresh_preset_highlight() -> void:
	if not is_instance_valid(controller):
		return
	var cur := str(controller.get("cfg").get("preset", ""))
	for pid in _preset_buttons:
		var b := _preset_buttons[pid] as Button
		var sel: bool = (str(pid) == cur)
		_style_btn(
			b,
			Color("391d3b") if sel else COL_CARD,
			Color("4a244c") if sel else Color("242940"),
			COL_GOLD if sel else Color("38405c"),
			COL_GOLD if sel else COL_TEXT,
			8
		)

func _update_badge() -> void:
	if not is_instance_valid(controller) or not is_instance_valid(_fps_badge):
		return
	var want := bool(controller.get("cfg").get("fps_badge", false)) and not _panel.visible
	_fps_badge.visible = want

func refresh_telemetry() -> void:
	if not is_instance_valid(controller):
		return
	var fps_v := float(controller.get("fps"))
	var ms_v := float(controller.get("frame_ms"))
	var act := bool(controller.get("active"))
	var en := bool(controller.get("cfg").get("enabled", true))
	var rend := "Forward+" if bool(controller.get("is_forward_plus")) else "Compatibility"
	var drv := str(controller.get("driver_name"))
	var pname: String = controller.PRESET_TITLES.get(str(controller.get("cfg").get("preset", "")), "Свой")
	if is_instance_valid(_status_lbl):
		var world_st := "В мире" if act else "Меню"
		var on_st := pname if en else "Выкл."
		_status_lbl.text = "%s • %s (%s) • %s • %.0f FPS (%.1f мс)" % [world_st, rend, drv, on_st, fps_v, ms_v]
	if is_instance_valid(_time_lbl) and controller.has_method("get_time_label"):
		_time_lbl.text = "Время в мире: " + str(controller.call("get_time_label"))
	if is_instance_valid(_fps_badge) and _fps_badge.visible:
		_fps_badge.text = "GTA 6 VICE  •  %.0f FPS (%.1f мс)" % [fps_v, ms_v]
