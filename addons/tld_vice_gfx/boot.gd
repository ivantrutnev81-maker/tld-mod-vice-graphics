extends Node
## TLD Vice / GTA 6 Ultra Graphics Mod (Godot 4.8)
## Non-destructive, fully reversible next-gen graphics overhaul with live F8 configurator and F6 split compare.

const MOD_ID := "tld_vice_gfx"
const VERSION := "1.1.0"
const CFG_PATH := "user://tld_vice_gfx/config.json"
const CHECK_PERIOD_US := 250000
const CAR_SCAN_PERIOD := 2.5
const R_MAIN_ONLY := 1 << 17

const DEFAULTS := {
	"cfg_version": 2,
	"enabled": true,
	"preset": "gta6_vice",
	"fps_badge": false,
	"split_compare": false,
	"split_pos": 0.5,

	# Lighting & Engine
	"tonemap": 1,               # 0 = Filmic, 1 = AgX, 2 = ACES
	"exposure": 1.00,
	"sun_boost": 1.12,
	"sky_ambient": 0.38,
	"shadow_quality": 2,        # 0 = Vanilla, 1 = 2K Soft, 2 = 4K Ultra Soft, 3 = 8K Cinema
	"shadow_distance": 350.0,
	"ssao": true,
	"ssao_strength": 1.85,
	"ssil": true,
	"ssil_strength": 1.10,
	"ssr": true,
	"ssr_steps": 64,
	"volumetric_fog": true,
	"volumetric_density": 0.0016,
	"volumetric_anisotropy": 0.58,
	"car_gloss": 0.65,
	"debanding": true,

	# Sky & Atmosphere
	"custom_sky": true,
	"vice_vibrance": 0.85,
	"sunset_warmth": 0.95,
	"cirrus_amount": 0.62,
	"milky_way": 0.78,
	"sun_corona": 0.72,
	"godrays": 0.48,
	"horizon_haze": 0.30,

	# Camera & Color Grading
	"bloom": 0.46,
	"sharpen": 0.68,
	"clarity": 0.38,
	"vibrance": 0.22,
	"saturation": 1.07,
	"contrast": 1.07,
	"warmth": 0.10,
	"shadow_teal": 0.20,
	"highlight_gold": 0.16,
	"vice_magenta": 0.10,
	"anamorphic": 0.24,
	"chroma_aberration": 0.12,
	"vignette": 0.22,
	"film_grain": 0.07,
	"letterbox": false,
}

const PRESET_ORDER := ["gta6_vice", "photoreal", "neon_miami", "desert_cinema", "performance"]

const PRESET_TITLES := {
	"gta6_vice": "GTA 6: Vice Sunset",
	"photoreal": "Фотореализм Ultra",
	"neon_miami": "Неон Майами",
	"desert_cinema": "Пустынное Кино",
	"performance": "Баланс / FPS+",
	"custom": "Свой профиль",
}

const PRESETS := {
	"gta6_vice": {
		"tonemap": 1, "exposure": 1.00, "sun_boost": 1.12, "sky_ambient": 0.38,
		"shadow_quality": 2, "shadow_distance": 350.0,
		"ssao": true, "ssao_strength": 1.85, "ssil": true, "ssil_strength": 1.10,
		"ssr": true, "ssr_steps": 64, "volumetric_fog": true,
		"volumetric_density": 0.0016, "volumetric_anisotropy": 0.58, "car_gloss": 0.65,
		"custom_sky": true, "vice_vibrance": 0.85, "sunset_warmth": 0.95,
		"cirrus_amount": 0.62, "milky_way": 0.78, "sun_corona": 0.72,
		"godrays": 0.48, "horizon_haze": 0.30,
		"bloom": 0.46, "sharpen": 0.68, "clarity": 0.38, "vibrance": 0.22, "saturation": 1.07,
		"contrast": 1.07, "warmth": 0.10, "shadow_teal": 0.20, "highlight_gold": 0.16,
		"vice_magenta": 0.10, "anamorphic": 0.24, "chroma_aberration": 0.12,
		"vignette": 0.22, "film_grain": 0.07, "letterbox": false,
	},
	"photoreal": {
		"tonemap": 1, "exposure": 0.98, "sun_boost": 1.08, "sky_ambient": 0.35,
		"shadow_quality": 2, "shadow_distance": 400.0,
		"ssao": true, "ssao_strength": 1.65, "ssil": true, "ssil_strength": 1.00,
		"ssr": true, "ssr_steps": 64, "volumetric_fog": true,
		"volumetric_density": 0.0013, "volumetric_anisotropy": 0.52, "car_gloss": 0.45,
		"custom_sky": true, "vice_vibrance": 0.42, "sunset_warmth": 0.78,
		"cirrus_amount": 0.50, "milky_way": 0.60, "sun_corona": 0.58,
		"godrays": 0.34, "horizon_haze": 0.24,
		"bloom": 0.34, "sharpen": 0.76, "clarity": 0.44, "vibrance": 0.12, "saturation": 1.02,
		"contrast": 1.06, "warmth": 0.03, "shadow_teal": 0.08, "highlight_gold": 0.08,
		"vice_magenta": 0.02, "anamorphic": 0.10, "chroma_aberration": 0.05,
		"vignette": 0.14, "film_grain": 0.03, "letterbox": false,
	},
	"neon_miami": {
		"tonemap": 1, "exposure": 1.02, "sun_boost": 1.15, "sky_ambient": 0.44,
		"shadow_quality": 2, "shadow_distance": 320.0,
		"ssao": true, "ssao_strength": 1.95, "ssil": true, "ssil_strength": 1.25,
		"ssr": true, "ssr_steps": 64, "volumetric_fog": true,
		"volumetric_density": 0.0020, "volumetric_anisotropy": 0.62, "car_gloss": 0.85,
		"custom_sky": true, "vice_vibrance": 1.00, "sunset_warmth": 1.10,
		"cirrus_amount": 0.72, "milky_way": 0.95, "sun_corona": 0.85,
		"godrays": 0.58, "horizon_haze": 0.36,
		"bloom": 0.64, "sharpen": 0.66, "clarity": 0.36, "vibrance": 0.32, "saturation": 1.12,
		"contrast": 1.10, "warmth": 0.10, "shadow_teal": 0.34, "highlight_gold": 0.20,
		"vice_magenta": 0.22, "anamorphic": 0.42, "chroma_aberration": 0.20,
		"vignette": 0.28, "film_grain": 0.09, "letterbox": false,
	},
	"desert_cinema": {
		"tonemap": 2, "exposure": 0.98, "sun_boost": 1.18, "sky_ambient": 0.34,
		"shadow_quality": 2, "shadow_distance": 420.0,
		"ssao": true, "ssao_strength": 2.00, "ssil": true, "ssil_strength": 1.05,
		"ssr": true, "ssr_steps": 48, "volumetric_fog": true,
		"volumetric_density": 0.0018, "volumetric_anisotropy": 0.60, "car_gloss": 0.35,
		"custom_sky": true, "vice_vibrance": 0.62, "sunset_warmth": 1.05,
		"cirrus_amount": 0.42, "milky_way": 0.82, "sun_corona": 0.78,
		"godrays": 0.56, "horizon_haze": 0.40,
		"bloom": 0.42, "sharpen": 0.72, "clarity": 0.46, "vibrance": 0.18, "saturation": 1.06,
		"contrast": 1.14, "warmth": 0.20, "shadow_teal": 0.30, "highlight_gold": 0.22,
		"vice_magenta": 0.04, "anamorphic": 0.28, "chroma_aberration": 0.14,
		"vignette": 0.32, "film_grain": 0.12, "letterbox": true,
	},
	"performance": {
		"tonemap": 1, "exposure": 1.00, "sun_boost": 1.10, "sky_ambient": 0.36,
		"shadow_quality": 1, "shadow_distance": 180.0,
		"ssao": true, "ssao_strength": 1.45, "ssil": false, "ssil_strength": 0.0,
		"ssr": false, "ssr_steps": 32, "volumetric_fog": false,
		"volumetric_density": 0.0012, "volumetric_anisotropy": 0.50, "car_gloss": 0.45,
		"custom_sky": true, "vice_vibrance": 0.80, "sunset_warmth": 0.92,
		"cirrus_amount": 0.55, "milky_way": 0.70, "sun_corona": 0.68,
		"godrays": 0.40, "horizon_haze": 0.24,
		"bloom": 0.40, "sharpen": 0.72, "clarity": 0.36, "vibrance": 0.20, "saturation": 1.07,
		"contrast": 1.07, "warmth": 0.09, "shadow_teal": 0.16, "highlight_gold": 0.14,
		"vice_magenta": 0.09, "anamorphic": 0.16, "chroma_aberration": 0.06,
		"vignette": 0.18, "film_grain": 0.04, "letterbox": false,
	},
}

var cfg: Dictionary = DEFAULTS.duplicate(true)
var supported := false
var is_forward_plus := false
var renderer_method := ""
var driver_name := ""
var active := false
var read_only := false
var pending_save := false

var world: Node
var env: Environment
var sun: DirectionalLight3D
var daynight: Node
var core_node: Node
var net_node: Node

var _base_dir := ""
var _sky_shader: Shader
var _world_post_shader: Shader
var _cinematic_shader: Shader

var _vice_sky_mat: ShaderMaterial
var _orig_sky_mat: Material
var _orig_dn_sky: Variant = null
var _sky_hooked := false

var _world_post_mesh: MeshInstance3D
var _world_post_mat: ShaderMaterial

var _post_layer: CanvasLayer
var _post_rect: ColorRect
var _cinematic_mat: ShaderMaterial
var _split_overlay: Control

var _ui: CanvasLayer

# Reversible snapshots
var _saved_env: Dictionary = {}
var _saved_sun: Dictionary = {}
var _saved_vp: Dictionary = {}
var _saved_car_mats: Dictionary = {}
var _applied_shadow_quality := -1

var _next_check_us := 0
var _car_scan_t := 0.0

# FPS / Frametime telemetry
var _last_us := 0
var _last_disp_us := 0
var _frames := 0
var _dt_sum := 0.0
var fps := 0.0
var frame_ms := 0.0

var _is_duplicate := false

func _ready() -> void:
	if get_tree().root.has_meta(&"tld_vice_gfx_loaded"):
		_is_duplicate = true
		push_warning("[TLD Vice GFX] Duplicate instance detected (e.g. standalone + TLD Library); skipping second copy.")
		set_process(false)
		queue_free()
		return
	get_tree().root.set_meta(&"tld_vice_gfx_loaded", true)
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 120
	var ver := Engine.get_version_info()
	supported = ver.major == 4 and ver.minor == 8
	renderer_method = RenderingServer.get_current_rendering_method()
	is_forward_plus = renderer_method == "forward_plus"
	driver_name = RenderingServer.get_current_rendering_driver_name().to_upper()
	core_node = get_node_or_null("/root/Core")
	net_node = get_node_or_null("/root/Net")

	_base_dir = get_script().resource_path.get_base_dir() + "/"
	_load_config()
	_load_shaders()
	_setup_cinematic_layer()
	_setup_ui()

	if not supported:
		push_warning("[TLD Vice GFX] Godot 4.8 required; mod paused.")
		return

	get_tree().scene_changed.connect(_on_scene_changed)
	print("[TLD Vice GFX] ", VERSION, " online renderer=", renderer_method, " driver=", driver_name, " preset=", cfg.preset)
	_check_world()

func _exit_tree() -> void:
	if _is_duplicate:
		return
	if get_tree() and get_tree().root and get_tree().root.has_meta(&"tld_vice_gfx_loaded"):
		get_tree().root.remove_meta(&"tld_vice_gfx_loaded")
	_detach()
	if pending_save:
		_save_config()
	if is_instance_valid(_ui) and _ui.has_method("release_cursor"):
		_ui.call("release_cursor")

func _on_scene_changed() -> void:
	_detach()

func _load_shaders() -> void:
	_sky_shader = _load_shader_file("vice_sky.gdshader")
	_world_post_shader = _load_shader_file("vice_world_post.gdshader")
	_cinematic_shader = _load_shader_file("vice_cinematic.gdshader")

func _load_shader_file(fname: String) -> Shader:
	var p := _base_dir + fname
	if FileAccess.file_exists(p):
		var sh := Shader.new()
		sh.code = FileAccess.get_file_as_string(p)
		return sh
	if ResourceLoader.exists(p):
		var res := load(p)
		if res is Shader:
			return res
	push_warning("[TLD Vice GFX] Missing shader: " + p)
	return null

func _setup_cinematic_layer() -> void:
	_post_layer = CanvasLayer.new()
	_post_layer.name = "ViceCinematicLayer"
	_post_layer.layer = -5
	add_child(_post_layer)

	_post_rect = ColorRect.new()
	_post_rect.name = "CinematicQuad"
	_post_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_post_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post_rect.color = Color(1, 1, 1, 1)
	if _cinematic_shader != null:
		_cinematic_mat = ShaderMaterial.new()
		_cinematic_mat.shader = _cinematic_shader
		_post_rect.material = _cinematic_mat
	_post_rect.visible = false
	_post_layer.add_child(_post_rect)

	_split_overlay = Control.new()
	_split_overlay.name = "SplitLabels"
	_split_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_split_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_split_overlay.draw.connect(_draw_split_labels)
	_split_overlay.visible = false
	_post_layer.add_child(_split_overlay)

func _draw_split_labels() -> void:
	if not bool(cfg.split_compare) or not active or not bool(cfg.enabled):
		return
	var sz := _split_overlay.size
	var x := sz.x * clampf(float(cfg.split_pos), 0.05, 0.95)
	var font := ThemeDB.fallback_font
	if font == null:
		return
	var y := 34.0
	_split_overlay.draw_rect(Rect2(x - 132.0, y - 20.0, 120.0, 26.0), Color(0.06, 0.08, 0.12, 0.72), true)
	_split_overlay.draw_string(font, Vector2(x - 120.0, y - 2.0), "ОРИГИНАЛ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.84, 0.88, 0.92, 0.95))
	_split_overlay.draw_rect(Rect2(x + 12.0, y - 20.0, 146.0, 26.0), Color(0.14, 0.06, 0.14, 0.78), true)
	_split_overlay.draw_string(font, Vector2(x + 24.0, y - 2.0), "GTA 6 VICE", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.72, 0.45, 1.0))

func _setup_ui() -> void:
	var ui_path := _base_dir + "vice_ui.gd"
	var ui_script: GDScript = null
	if FileAccess.file_exists(ui_path):
		ui_script = GDScript.new()
		ui_script.source_code = FileAccess.get_file_as_string(ui_path)
		if ui_script.reload() != OK:
			push_warning("[TLD Vice GFX] Failed to compile vice_ui.gd")
			ui_script = null
	elif ResourceLoader.exists(ui_path):
		ui_script = load(ui_path) as GDScript

	if ui_script != null:
		_ui = CanvasLayer.new()
		_ui.name = "ViceConfigUI"
		_ui.set_script(ui_script)
		_ui.set("controller", self)
		add_child(_ui)

# ---------------- Config Persistence ----------------

func _load_config() -> void:
	cfg = DEFAULTS.duplicate(true)
	if not FileAccess.file_exists(CFG_PATH):
		return
	var raw := FileAccess.get_file_as_string(CFG_PATH)
	var parser := JSON.new()
	if parser.parse(raw) != OK or not (parser.data is Dictionary):
		read_only = true
		return
	var data: Dictionary = parser.data
	for k in DEFAULTS:
		if not data.has(k):
			continue
		var def_v: Variant = DEFAULTS[k]
		var v: Variant = data[k]
		if def_v is bool and v is bool:
			cfg[k] = v
		elif def_v is int and (v is int or v is float):
			cfg[k] = int(v)
		elif def_v is float and (v is int or v is float):
			cfg[k] = float(v)
		elif def_v is String and v is String:
			cfg[k] = v
	_sanitize_config()
	if int(data.get("cfg_version", 1)) < 2:
		var keep_preset := str(cfg.preset)
		if PRESETS.has(keep_preset):
			var p: Dictionary = PRESETS[keep_preset]
			for pk in p:
				cfg[pk] = p[pk]
		cfg.cfg_version = 2
		pending_save = true

func _sanitize_config() -> void:
	cfg.tonemap = clampi(int(cfg.tonemap), 0, 2)
	cfg.shadow_quality = clampi(int(cfg.shadow_quality), 0, 3)
	cfg.shadow_distance = clampf(float(cfg.shadow_distance), 75.0, 600.0)
	cfg.exposure = clampf(float(cfg.exposure), 0.70, 1.45)
	cfg.sun_boost = clampf(float(cfg.sun_boost), 0.70, 1.80)
	cfg.sky_ambient = clampf(float(cfg.sky_ambient), 0.15, 0.85)
	cfg.ssao_strength = clampf(float(cfg.ssao_strength), 0.4, 3.0)
	cfg.ssil_strength = clampf(float(cfg.ssil_strength), 0.0, 2.5)
	cfg.ssr_steps = clampi(int(cfg.ssr_steps), 16, 96)
	cfg.volumetric_density = clampf(float(cfg.volumetric_density), 0.0004, 0.008)
	cfg.volumetric_anisotropy = clampf(float(cfg.volumetric_anisotropy), 0.1, 0.92)
	cfg.car_gloss = clampf(float(cfg.car_gloss), 0.0, 1.0)
	cfg.vice_vibrance = clampf(float(cfg.vice_vibrance), 0.0, 1.2)
	cfg.sunset_warmth = clampf(float(cfg.sunset_warmth), 0.3, 1.6)
	cfg.cirrus_amount = clampf(float(cfg.cirrus_amount), 0.0, 1.0)
	cfg.milky_way = clampf(float(cfg.milky_way), 0.0, 1.3)
	cfg.sun_corona = clampf(float(cfg.sun_corona), 0.0, 1.6)
	cfg.godrays = clampf(float(cfg.godrays), 0.0, 1.2)
	cfg.horizon_haze = clampf(float(cfg.horizon_haze), 0.0, 1.0)
	cfg.bloom = clampf(float(cfg.bloom), 0.0, 1.5)
	cfg.sharpen = clampf(float(cfg.sharpen), 0.0, 1.0)
	cfg.clarity = clampf(float(cfg.clarity), 0.0, 1.0)
	cfg.vibrance = clampf(float(cfg.vibrance), -0.3, 0.6)
	cfg.saturation = clampf(float(cfg.saturation), 0.6, 1.5)
	cfg.contrast = clampf(float(cfg.contrast), 0.85, 1.35)
	cfg.warmth = clampf(float(cfg.warmth), -0.4, 0.5)
	cfg.shadow_teal = clampf(float(cfg.shadow_teal), 0.0, 0.6)
	cfg.highlight_gold = clampf(float(cfg.highlight_gold), 0.0, 0.6)
	cfg.vice_magenta = clampf(float(cfg.vice_magenta), 0.0, 0.5)
	cfg.anamorphic = clampf(float(cfg.anamorphic), 0.0, 1.0)
	cfg.chroma_aberration = clampf(float(cfg.chroma_aberration), 0.0, 0.6)
	cfg.vignette = clampf(float(cfg.vignette), 0.0, 0.8)
	cfg.film_grain = clampf(float(cfg.film_grain), 0.0, 0.4)
	cfg.split_pos = clampf(float(cfg.split_pos), 0.05, 0.95)

func _save_config() -> void:
	pending_save = false
	if read_only:
		return
	var dir_path := ProjectSettings.globalize_path("user://tld_vice_gfx")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var tmp := CFG_PATH + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		read_only = true
		return
	var wrote := f.store_string(JSON.stringify(cfg, "\t") + "\n")
	f.flush()
	var ok := wrote and f.get_error() == OK
	f.close()
	if not ok or DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(CFG_PATH)) != OK:
		read_only = true
		push_warning("[TLD Vice GFX] Could not save config.json")

# ---------------- Public Config API (called by vice_ui.gd & tests) ----------------

func set_option(key: String, value: Variant, mark_custom: bool = true) -> void:
	if not cfg.has(key):
		return
	cfg[key] = value
	if mark_custom and key not in ["enabled", "preset", "fps_badge", "split_compare", "split_pos"]:
		cfg.preset = "custom"
	_sanitize_config()
	pending_save = true
	if key == "enabled" and not bool(cfg.enabled):
		_restore_all()
	elif key == "custom_sky" and not bool(cfg.custom_sky):
		_restore_sky()
	elif key == "car_gloss" and float(cfg.car_gloss) <= 0.01:
		_restore_car_materials()
	elif key == "shadow_quality":
		_applied_shadow_quality = -1
	if active and bool(cfg.enabled):
		_apply_static_settings()
		_apply_dynamic_frame()
	if is_instance_valid(_split_overlay):
		_split_overlay.visible = active and bool(cfg.enabled) and bool(cfg.split_compare)
		_split_overlay.queue_redraw()

func apply_preset(preset_id: String) -> void:
	if not PRESETS.has(preset_id):
		return
	var p: Dictionary = PRESETS[preset_id]
	for k in p:
		cfg[k] = p[k]
	cfg.preset = preset_id
	cfg.enabled = true
	_applied_shadow_quality = -1
	_sanitize_config()
	pending_save = true
	if active:
		_apply_static_settings()
		_apply_dynamic_frame()

func reset_defaults() -> void:
	var keep_badge := bool(cfg.fps_badge)
	cfg = DEFAULTS.duplicate(true)
	cfg.fps_badge = keep_badge
	_applied_shadow_quality = -1
	pending_save = true
	if active:
		_apply_static_settings()
		_apply_dynamic_frame()

func toggle_split_compare() -> void:
	set_option("split_compare", not bool(cfg.split_compare), false)

func set_time_preset(kind: String) -> bool:
	if not active or not is_instance_valid(daynight) or not ("minutes" in daynight):
		return false
	if is_instance_valid(net_node) and net_node.has_method("is_online") and bool(net_node.call("is_online")):
		if net_node.has_method("is_server") and not bool(net_node.call("is_server")):
			return false
	# DayNight: DAY_MINUTES = 20.0 (6:00 -> 20:00), NIGHT_MINUTES = 6.0 (20:00 -> 6:00)
	match kind:
		"sunrise":
			daynight.set("minutes", 0.9)
		"midday":
			daynight.set("minutes", 10.0)
		"sunset":
			daynight.set("minutes", 18.75)
		"dusk":
			daynight.set("minutes", 19.85)
		"night":
			daynight.set("minutes", 23.0)
		"freeze":
			if "frozen" in daynight:
				daynight.set("frozen", not bool(daynight.get("frozen")))
		"live":
			if "frozen" in daynight:
				daynight.set("frozen", false)
		_:
			return false
	return true

func is_time_frozen() -> bool:
	return is_instance_valid(daynight) and ("frozen" in daynight) and bool(daynight.get("frozen"))

func get_time_label() -> String:
	if not is_instance_valid(daynight) or not daynight.has_method("hour"):
		return "--:--"
	var h: float = float(daynight.call("hour"))
	var hh := int(floor(h)) % 24
	var mm := int(floor((h - floor(h)) * 60.0)) % 60
	return "%02d:%02d%s" % [hh, mm, " (пауза)" if is_time_frozen() else ""]

func snapshot() -> Dictionary:
	return {
		"version": VERSION,
		"supported": supported,
		"active": active,
		"renderer": renderer_method,
		"driver": driver_name,
		"sky_hooked": _sky_hooked,
		"world_post_active": is_instance_valid(_world_post_mesh) and _world_post_mesh.visible,
		"cinematic_active": is_instance_valid(_post_rect) and _post_rect.visible,
		"car_mats_enhanced": _saved_car_mats.size(),
		"preset": cfg.preset,
		"enabled": cfg.enabled,
		"fps": fps,
		"frame_ms": frame_ms,
	}

# ---------------- World Binding & Reversible Rollback ----------------

func _check_world() -> void:
	if not supported:
		return
	var scene := get_tree().current_scene
	var is_game_world: bool = (
		is_instance_valid(scene)
		and ("player" in scene)
		and is_instance_valid(scene.get("player"))
		and scene.get("menu_mode") != true
	)
	if not is_game_world:
		if active:
			_detach()
		return

	if not active or world != scene:
		_detach()
		_bind_world(scene)

	if bool(cfg.enabled):
		_apply_static_settings()
	else:
		_restore_all()

func _bind_world(scene: Node) -> void:
	world = scene
	active = true
	sun = scene.get_node_or_null("Sun") as DirectionalLight3D
	daynight = scene.get_node_or_null("DayNight")
	var we := scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if is_instance_valid(we) and we.environment != null:
		env = we.environment
	else:
		var vp := get_viewport()
		if is_instance_valid(vp) and vp.world_3d != null:
			env = vp.world_3d.environment
	if not is_instance_valid(sun):
		var g := scene.get_node_or_null("Graphics")
		if is_instance_valid(g) and "sun" in g:
			sun = g.get("sun") as DirectionalLight3D
		if env == null and is_instance_valid(g) and "env" in g:
			env = g.get("env") as Environment

	_capture_originals()
	_spawn_world_post()
	_applied_shadow_quality = -1
	_car_scan_t = 0.2
	if bool(cfg.enabled):
		_apply_static_settings()
	print("[TLD Vice GFX] bound to ", scene.name, " env=", is_instance_valid(env), " sun=", is_instance_valid(sun), " dn=", is_instance_valid(daynight))

func _detach() -> void:
	_restore_all()
	if is_instance_valid(_world_post_mesh):
		_world_post_mesh.queue_free()
	_world_post_mesh = null
	_world_post_mat = null
	_vice_sky_mat = null
	_orig_sky_mat = null
	_orig_dn_sky = null
	_sky_hooked = false
	_saved_env.clear()
	_saved_sun.clear()
	_saved_vp.clear()
	_applied_shadow_quality = -1
	world = null
	env = null
	sun = null
	daynight = null
	active = false
	if is_instance_valid(_post_rect):
		_post_rect.visible = false
	if is_instance_valid(_split_overlay):
		_split_overlay.visible = false

func _capture_originals() -> void:
	_saved_env.clear()
	_saved_sun.clear()
	_saved_vp.clear()
	if is_instance_valid(env):
		var env_props := [
			"tonemap_mode", "tonemap_exposure", "tonemap_white",
			"glow_enabled", "glow_normalized", "glow_intensity", "glow_strength",
			"glow_bloom", "glow_hdr_threshold", "glow_hdr_luminance_cap", "glow_blend_mode",
			"glow_levels/1", "glow_levels/2", "glow_levels/3", "glow_levels/4", "glow_levels/5",
			"adjustment_enabled", "adjustment_brightness", "adjustment_contrast", "adjustment_saturation",
			"ambient_light_source", "ambient_light_sky_contribution", "reflected_light_source",
			"ssao_enabled", "ssao_radius", "ssao_intensity", "ssao_power", "ssao_detail", "ssao_light_affect",
			"ssil_enabled", "ssil_radius", "ssil_intensity", "ssil_sharpness", "ssil_normal_rejection",
			"ssr_enabled", "ssr_max_steps", "ssr_fade_in", "ssr_fade_out", "ssr_depth_tolerance",
			"volumetric_fog_enabled", "volumetric_fog_density", "volumetric_fog_albedo",
			"volumetric_fog_length", "volumetric_fog_anisotropy", "volumetric_fog_sky_affect",
			"fog_depth_begin", "fog_depth_end", "fog_depth_curve", "fog_aerial_perspective", "fog_sun_scatter",
		]
		for p in env_props:
			_saved_env[p] = env.get(p)
		if env.sky != null:
			_orig_sky_mat = env.sky.sky_material
	if is_instance_valid(daynight) and "_sky" in daynight:
		_orig_dn_sky = daynight.get("_sky")
	if is_instance_valid(sun):
		var sun_props := [
			"light_volumetric_fog_energy", "directional_shadow_mode",
			"directional_shadow_max_distance", "directional_shadow_split_1",
			"directional_shadow_split_2", "directional_shadow_split_3",
			"directional_shadow_blend_splits", "shadow_blur", "shadow_normal_bias",
		]
		for p in sun_props:
			_saved_sun[p] = sun.get(p)
	var vp := get_viewport()
	if is_instance_valid(vp):
		_saved_vp["use_debanding"] = vp.use_debanding
		_saved_vp["mesh_lod_threshold"] = vp.mesh_lod_threshold

func _restore_all() -> void:
	_restore_sky()
	_restore_car_materials()
	if is_instance_valid(env):
		for p in _saved_env:
			env.set(p, _saved_env[p])
	if is_instance_valid(sun):
		for p in _saved_sun:
			sun.set(p, _saved_sun[p])
	var vp := get_viewport()
	if is_instance_valid(vp):
		for p in _saved_vp:
			vp.set(p, _saved_vp[p])
	if is_instance_valid(_world_post_mesh):
		_world_post_mesh.visible = false
	if is_instance_valid(_post_rect):
		_post_rect.visible = false
	if is_instance_valid(_split_overlay):
		_split_overlay.visible = false
	_applied_shadow_quality = -1

func _restore_sky() -> void:
	if not _sky_hooked:
		return
	if is_instance_valid(env) and env.sky != null and is_instance_valid(_orig_sky_mat):
		env.sky.sky_material = _orig_sky_mat
	if is_instance_valid(daynight) and "_sky" in daynight and is_instance_valid(_orig_dn_sky):
		daynight.set("_sky", _orig_dn_sky)
	_sky_hooked = false

func _spawn_world_post() -> void:
	if not is_instance_valid(world) or _world_post_shader == null:
		return
	var mi := MeshInstance3D.new()
	mi.name = "ViceWorldPost"
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	mi.mesh = q
	var mat := ShaderMaterial.new()
	mat.shader = _world_post_shader
	mat.render_priority = 64
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = R_MAIN_ONLY
	mi.custom_aabb = AABB(Vector3.ONE * -1000000.0, Vector3.ONE * 2000000.0)
	mi.ignore_occlusion_culling = true
	mi.top_level = true
	mi.visible = false
	world.add_child(mi)
	_world_post_mesh = mi
	_world_post_mat = mat

# ---------------- Apply Engine Graphics ----------------

func _apply_static_settings() -> void:
	if not active or not bool(cfg.enabled):
		return

	# 1) Custom Physical Vice Sky Hook
	if bool(cfg.custom_sky) and _sky_shader != null and is_instance_valid(env) and env.sky != null:
		if not _sky_hooked:
			if _orig_sky_mat == null:
				_orig_sky_mat = env.sky.sky_material
			if _vice_sky_mat == null:
				_vice_sky_mat = ShaderMaterial.new()
				_vice_sky_mat.shader = _sky_shader
			env.sky.sky_material = _vice_sky_mat
			if is_instance_valid(daynight) and "_sky" in daynight:
				if _orig_dn_sky == null:
					_orig_dn_sky = daynight.get("_sky")
				daynight.set("_sky", _vice_sky_mat)
			_sky_hooked = true
		if is_instance_valid(_vice_sky_mat):
			_vice_sky_mat.set_shader_parameter(&"vice_vibrance", float(cfg.vice_vibrance))
			_vice_sky_mat.set_shader_parameter(&"sunset_warmth", float(cfg.sunset_warmth))
			_vice_sky_mat.set_shader_parameter(&"cirrus_amount", float(cfg.cirrus_amount))
			_vice_sky_mat.set_shader_parameter(&"milky_way", float(cfg.milky_way))
			_vice_sky_mat.set_shader_parameter(&"sun_corona", float(cfg.sun_corona))
			_vice_sky_mat.set_shader_parameter(&"turbidity", lerpf(1.05, 1.55, float(cfg.horizon_haze)))
	elif _sky_hooked:
		_restore_sky()

	# 2) WorldEnvironment PBR, GI, Reflections, Bloom & Fog
	if is_instance_valid(env):
		match int(cfg.tonemap):
			0:
				env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
				env.tonemap_white = 8.0
			1:
				env.tonemap_mode = Environment.TONE_MAPPER_AGX
				env.tonemap_white = 14.0
			2:
				env.tonemap_mode = Environment.TONE_MAPPER_ACES
				env.tonemap_white = 10.0
		env.tonemap_exposure = float(cfg.exposure)

		var b := float(cfg.bloom)
		env.glow_enabled = b > 0.01
		if env.glow_enabled:
			var bn := clampf(b, 0.0, 1.5) / 1.5
			env.glow_normalized = true
			env.glow_intensity = lerpf(0.14, 0.56, bn)
			env.glow_strength = lerpf(0.65, 1.00, bn)
			env.glow_bloom = lerpf(0.006, 0.042, bn)
			# High HDR threshold so sunset sky never blooms into whiteout!
			env.glow_hdr_threshold = lerpf(1.90, 1.38, bn)
			env.glow_hdr_luminance_cap = 2.2
			env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
			env.set("glow_levels/1", 0.20)
			env.set("glow_levels/2", 0.55)
			env.set("glow_levels/3", 0.65)
			env.set("glow_levels/4", 0.22)
			env.set("glow_levels/5", 0.06)

		# We handle fine grading in our cinematic shader so keep env adjustment clean
		env.adjustment_enabled = false

		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_sky_contribution = float(cfg.sky_ambient)
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

		# Aerial perspective & controlled sun scatter (no blinding whiteout fog)
		env.fog_depth_begin = 320.0
		env.fog_depth_end = 11500.0
		env.fog_depth_curve = 1.30
		env.fog_sun_scatter = lerpf(0.06, 0.22, float(cfg.horizon_haze))

		# Forward+ Next-Gen Effects (SSAO, SSIL Global Illumination, SSR, Volumetric Fog)
		env.ssao_enabled = is_forward_plus and bool(cfg.ssao)
		if env.ssao_enabled:
			env.ssao_radius = 1.45
			env.ssao_intensity = float(cfg.ssao_strength)
			env.ssao_power = 1.65
			env.ssao_detail = 0.65
			env.ssao_light_affect = 0.18

		env.ssil_enabled = is_forward_plus and bool(cfg.ssil)
		if env.ssil_enabled:
			env.ssil_radius = 6.5
			env.ssil_intensity = float(cfg.ssil_strength)
			env.ssil_sharpness = 0.94
			env.ssil_normal_rejection = 1.0

		env.ssr_enabled = is_forward_plus and bool(cfg.ssr)
		if env.ssr_enabled:
			env.ssr_max_steps = int(cfg.ssr_steps)
			env.ssr_fade_in = 0.12
			env.ssr_fade_out = 1.8
			env.ssr_depth_tolerance = 0.28

		env.volumetric_fog_enabled = is_forward_plus and bool(cfg.volumetric_fog)
		if env.volumetric_fog_enabled:
			env.volumetric_fog_density = float(cfg.volumetric_density)
			env.volumetric_fog_length = 180.0
			env.volumetric_fog_anisotropy = float(cfg.volumetric_anisotropy)
			env.volumetric_fog_sky_affect = 0.35

	# 3) Directional Sun Shadows
	if is_instance_valid(sun):
		sun.light_volumetric_fog_energy = lerpf(0.65, 1.35, clampf(float(cfg.godrays), 0.0, 1.2))
		var sq := int(cfg.shadow_quality)
		if sq > 0:
			var far := float(cfg.shadow_distance)
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			sun.directional_shadow_max_distance = far
			sun.directional_shadow_split_1 = clampf(10.0 / far, 0.02, 0.18)
			sun.directional_shadow_split_2 = clampf(48.0 / far, 0.12, 0.42)
			sun.directional_shadow_split_3 = clampf(165.0 / far, 0.35, 0.78)
			sun.directional_shadow_blend_splits = true
			sun.shadow_blur = 0.80 if sq == 1 else (0.62 if sq == 2 else 0.48)
			sun.shadow_normal_bias = 1.35
			if sq != _applied_shadow_quality:
				_applied_shadow_quality = sq
				var atlas := 2048 if sq == 1 else (4096 if sq == 2 else 8192)
				RenderingServer.directional_shadow_atlas_set_size(atlas, true)
				var filt := RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if sq == 1 else (
					RenderingServer.SHADOW_QUALITY_SOFT_HIGH if sq == 2 else RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)
				RenderingServer.directional_soft_shadow_filter_set_quality(filt)

	var vp := get_viewport()
	if is_instance_valid(vp):
		vp.use_debanding = is_forward_plus and bool(cfg.debanding)
		vp.mesh_lod_threshold = 0.5 if float(cfg.sharpen) >= 0.4 else 1.0

func _apply_dynamic_frame() -> void:
	if not active or not bool(cfg.enabled):
		return

	var daylight := 1.0
	var overcast := 0.0
	var sun_dir := Vector3(0.3, 0.7, -0.5).normalized()

	if is_instance_valid(daynight):
		if "daylight" in daynight:
			daylight = clampf(float(daynight.get("daylight")), 0.0, 1.0)
		if "overcast" in daynight:
			overcast = clampf(float(daynight.get("overcast")), 0.0, 1.0)
	if is_instance_valid(_vice_sky_mat) and _sky_hooked:
		var sd: Variant = _vice_sky_mat.get_shader_parameter(&"sun_dir")
		if sd is Vector3 and (sd as Vector3).length_squared() > 0.001:
			sun_dir = (sd as Vector3).normalized()
	elif is_instance_valid(sun):
		sun_dir = sun.global_basis.z.normalized()

	var elev := sun_dir.y
	var sunset_f := clampf(1.0 - absf(elev - 0.06) / 0.28, 0.0, 1.0) * smoothstep(-0.14, 0.02, elev) * (1.0 - overcast * 0.8)

	# Enhance Sun, Sunset Auto-Exposure & Volumetric Fog AFTER DayNight._process()
	if is_instance_valid(sun) and daylight > 0.02:
		var boost := float(cfg.sun_boost)
		if absf(boost - 1.0) > 0.005:
			# Ease sun boost during low sunset so sunlight never blows out highlights
			sun.light_energy *= lerpf(1.0, boost, daylight * (1.0 - sunset_f * 0.50))
		if sunset_f > 0.01:
			var vice_sun := Color(1.0, 0.62, 0.36)
			sun.light_color = sun.light_color.lerp(vice_sun, sunset_f * 0.24 * clampf(float(cfg.sunset_warmth), 0.0, 1.4))

	if is_instance_valid(env):
		# Gentle sunset exposure adaptation keeps skies deep orange-pink instead of white
		env.tonemap_exposure = float(cfg.exposure) * (1.0 - sunset_f * 0.09)
		if env.volumetric_fog_enabled:
			var day_albedo := Color(0.92, 0.87, 0.78)
			var sunset_albedo := Color(0.90, 0.56, 0.44).lerp(Color(0.88, 0.48, 0.58), float(cfg.vice_vibrance) * 0.30)
			var night_albedo := Color(0.18, 0.26, 0.48)
			var fog_col := night_albedo.lerp(day_albedo.lerp(sunset_albedo, sunset_f), daylight)
			env.volumetric_fog_albedo = fog_col.lerp(Color(0.55, 0.58, 0.64), overcast * 0.75)
			env.volumetric_fog_anisotropy = minf(float(cfg.volumetric_anisotropy), 0.65) * (1.0 - sunset_f * 0.20)

	# Update 3D Linear-HDR Volumetric God-Rays & Horizon Haze Pass
	var split_val := float(cfg.split_pos) if bool(cfg.split_compare) else 0.0
	if is_instance_valid(_world_post_mesh) and is_instance_valid(_world_post_mat):
		var cam := get_viewport().get_camera_3d()
		var want_world_post := is_instance_valid(cam) and (float(cfg.godrays) > 0.01 or float(cfg.horizon_haze) > 0.01)
		_world_post_mesh.visible = want_world_post
		if want_world_post:
			_world_post_mesh.global_position = cam.global_position
			var cam_fwd := -cam.global_basis.z.normalized()
			var facing := clampf(cam_fwd.dot(sun_dir), 0.0, 1.0)
			var sun_world := cam.global_position + sun_dir * 1000.0
			var vp_size := get_viewport().get_visible_rect().size
			var sun_uv := Vector2(0.5, 0.25)
			if vp_size.x > 1.0 and vp_size.y > 1.0 and not cam.is_position_behind(sun_world):
				sun_uv = cam.unproject_position(sun_world) / vp_size
			else:
				facing = 0.0
			var ray_col := Color(1.0, 0.88, 0.68).lerp(Color(1.0, 0.52, 0.34), sunset_f)
			var haze_col := Color(0.86, 0.80, 0.72).lerp(Color(1.0, 0.56, 0.52), sunset_f)
			_world_post_mat.set_shader_parameter(&"sun_screen_uv", sun_uv)
			_world_post_mat.set_shader_parameter(&"sun_facing", pow(facing, 1.6))
			_world_post_mat.set_shader_parameter(&"sun_elevation", elev)
			_world_post_mat.set_shader_parameter(&"ray_color", ray_col)
			_world_post_mat.set_shader_parameter(&"godrays_strength", float(cfg.godrays))
			_world_post_mat.set_shader_parameter(&"horizon_haze", float(cfg.horizon_haze))
			_world_post_mat.set_shader_parameter(&"haze_color", haze_col)
			_world_post_mat.set_shader_parameter(&"overcast", overcast)
			_world_post_mat.set_shader_parameter(&"split_x", split_val)

	# Update Post-Tonemap Cinematic Camera Pass (before HUD!)
	if is_instance_valid(_post_rect) and is_instance_valid(_cinematic_mat):
		_post_rect.visible = true
		_cinematic_mat.set_shader_parameter(&"sharpen", float(cfg.sharpen))
		_cinematic_mat.set_shader_parameter(&"clarity", float(cfg.clarity))
		_cinematic_mat.set_shader_parameter(&"vibrance", float(cfg.vibrance))
		_cinematic_mat.set_shader_parameter(&"saturation", float(cfg.saturation))
		_cinematic_mat.set_shader_parameter(&"contrast", float(cfg.contrast))
		_cinematic_mat.set_shader_parameter(&"warmth", float(cfg.warmth))
		_cinematic_mat.set_shader_parameter(&"shadow_teal", float(cfg.shadow_teal))
		_cinematic_mat.set_shader_parameter(&"highlight_gold", float(cfg.highlight_gold))
		_cinematic_mat.set_shader_parameter(&"vice_magenta", float(cfg.vice_magenta))
		_cinematic_mat.set_shader_parameter(&"anamorphic", float(cfg.anamorphic))
		_cinematic_mat.set_shader_parameter(&"chroma_aberration", float(cfg.chroma_aberration))
		_cinematic_mat.set_shader_parameter(&"vignette", float(cfg.vignette))
		_cinematic_mat.set_shader_parameter(&"film_grain", float(cfg.film_grain))
		_cinematic_mat.set_shader_parameter(&"letterbox", 1.0 if bool(cfg.letterbox) else 0.0)
		_cinematic_mat.set_shader_parameter(&"sunset_factor", sunset_f)
		_cinematic_mat.set_shader_parameter(&"split_x", split_val)
	if is_instance_valid(_split_overlay):
		var want_lbl := bool(cfg.split_compare)
		if _split_overlay.visible != want_lbl:
			_split_overlay.visible = want_lbl
			_split_overlay.queue_redraw()

# ---------------- Reversible Car Clearcoat & Gloss Polish ----------------

func _enhance_car_materials() -> void:
	if not active or not bool(cfg.enabled):
		return
	var gloss := float(cfg.car_gloss)
	if gloss <= 0.01:
		if not _saved_car_mats.is_empty():
			_restore_car_materials()
		return
	var cars := get_tree().get_nodes_in_group(&"tld_cars")
	for c in cars:
		if not is_instance_valid(c) or not (c is Node3D):
			continue
		if is_instance_valid(world) and not world.is_ancestor_of(c):
			continue
		for mi in c.find_children("*", "MeshInstance3D", true, false):
			var mesh_inst := mi as MeshInstance3D
			if mesh_inst == null or mesh_inst.mesh == null:
				continue
			if mesh_inst.material_override is StandardMaterial3D:
				_polish_material(mesh_inst.material_override as StandardMaterial3D, gloss)
			for s in mesh_inst.mesh.get_surface_count():
				var mat := mesh_inst.get_active_material(s)
				if mat is StandardMaterial3D:
					_polish_material(mat as StandardMaterial3D, gloss)

func _polish_material(mat: StandardMaterial3D, gloss: float) -> void:
	if mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return
	if mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
		return
	var id := mat.get_instance_id()
	if not _saved_car_mats.has(id):
		# Only enhance painted/metallic body parts (skip ultra-matte rubber tyres/rust >= 0.78)
		if mat.roughness >= 0.78:
			return
		_saved_car_mats[id] = {
			"ref": weakref(mat),
			"roughness": mat.roughness,
			"clearcoat_enabled": mat.clearcoat_enabled,
			"clearcoat": mat.clearcoat,
			"clearcoat_roughness": mat.clearcoat_roughness,
			"metallic_specular": mat.metallic_specular,
		}
	var orig: Dictionary = _saved_car_mats[id]
	mat.roughness = clampf(float(orig.roughness) * lerpf(1.0, 0.72, gloss), 0.08, 0.85)
	mat.clearcoat_enabled = true
	mat.clearcoat = maxf(float(orig.clearcoat), 0.55 * gloss)
	mat.clearcoat_roughness = lerpf(0.28, 0.08, gloss)
	mat.metallic_specular = maxf(float(orig.metallic_specular), 0.5 + 0.35 * gloss)

func _restore_car_materials() -> void:
	for entry in _saved_car_mats.values():
		var mat: Variant = entry.ref.get_ref()
		if not is_instance_valid(mat):
			continue
		var sm := mat as StandardMaterial3D
		sm.roughness = float(entry.roughness)
		sm.clearcoat_enabled = bool(entry.clearcoat_enabled)
		sm.clearcoat = float(entry.clearcoat)
		sm.clearcoat_roughness = float(entry.clearcoat_roughness)
		sm.metallic_specular = float(entry.metallic_specular)
	_saved_car_mats.clear()

# ---------------- Main Loop ----------------

func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	if now >= _next_check_us:
		_next_check_us = now + CHECK_PERIOD_US
		_check_world()
		if pending_save:
			_save_config()

	if active and bool(cfg.enabled):
		_apply_dynamic_frame()
		_car_scan_t -= delta
		if _car_scan_t <= 0.0:
			_car_scan_t = CAR_SCAN_PERIOD
			_enhance_car_materials()

	# Telemetry update
	if _last_us > 0 and now - _last_us < 2000000:
		_dt_sum += float(now - _last_us) * 0.001
		_frames += 1
	_last_us = now
	if now - _last_disp_us >= 500000 and _frames > 0:
		frame_ms = _dt_sum / float(_frames)
		fps = 1000.0 / maxf(frame_ms, 0.01)
		_frames = 0
		_dt_sum = 0.0
		_last_disp_us = now
		if is_instance_valid(_ui) and _ui.has_method("refresh_telemetry"):
			_ui.call("refresh_telemetry")
