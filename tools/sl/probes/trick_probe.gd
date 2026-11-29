extends Node
## SL prototype probe (TRICKS_PLAN.md P10, P11): runs ui/main.tscn and adds, over its road, the
## warp's band on the first straight ahead that fits one, and the mirage's layer at the first decoy
## ahead. Run it with Movie Maker (docs/agents/checks.md §2), passing main's user arguments, such as
## `-- --autopilot --area=desert --seed=1 --hour=22`. It prints where it put each, and the frame
## time every 60 frames. `--probe-no-warp` and `--probe-no-mirage` leave either out,
## `--probe-copy=rect` or `--probe-copy=none` swaps the warp's viewport copy for a rect's or none,
## `--probe-shift=<tiles>` sets the bend, and `--probe-tint` tints the band where it bends.

const WARP_SHADER := preload("res://tools/sl/probes/warp.gdshader")
const MIRAGE_SHADER := preload("res://tools/sl/probes/mirage.gdshader")
const BAND_TILES := 4
const MARGIN_TILES := 1
const SHIFT_TILES := 0.25
const WINDOW_TILES := 1.5
const FADE_TILES := 1.0
const MIRAGE_TILES := 7
const WARP_Z := 4
const HEADLIGHT_PARAMETERS: Array[StringName] = [
	&"origin",
	&"along",
	&"across",
	&"reach",
	&"half_width",
	&"spread",
	&"dim_from",
	&"edge",
	&"gain"
]

var _main: Node
var _world: WorldRenderer
var _road: TileMapLayer
var _copy: BackBufferCopy
var _rect: ColorRect
var _warp := ShaderMaterial.new()
var _mirage := ShaderMaterial.new()
var _mirage_layer: TileMapLayer
var _warp_placed := false
var _mirage_placed := false
var _frames := 0
var _usec := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_warp_placed = args.has("--probe-no-warp")
	_mirage_placed = args.has("--probe-no-mirage")
	_main = (load("res://ui/main.tscn") as PackedScene).instantiate()
	add_child(_main)
	_world = _main.get_node("World") as WorldRenderer
	_road = _world.get_node("RoadLayer") as TileMapLayer
	_warp.shader = WARP_SHADER
	_mirage.shader = MIRAGE_SHADER
	_usec = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	var buffer := _main.get("_buffer") as RoadBuffer
	var car := _main.get("_car") as CarController
	if buffer != null and car != null:
		if not _warp_placed:
			_warp_placed = _place_warp(buffer)
		if not _mirage_placed:
			_mirage_placed = _place_mirage(buffer)
	_update_warp()
	_update_mirage()
	_frames += 1
	if _frames % 60 == 0:
		var now := Time.get_ticks_usec()
		print("probe: frames %d, %.2f ms a frame" % [_frames, (now - _usec) / 60000.0])
		_usec = now


func _place_warp(buffer: RoadBuffer) -> bool:
	var first := buffer.car_index() + 3
	for index: int in range(first, buffer.last_index() - BAND_TILES - 2 * MARGIN_TILES):
		var run := _straight_run(buffer, index, BAND_TILES + 2 * MARGIN_TILES)
		if run.is_empty():
			continue
		var band := run.slice(MARGIN_TILES, MARGIN_TILES + BAND_TILES)
		var step := Vector2(Heading.VEC[band[0].heading]) * 0.5
		var entry := Iso.tile_to_world(Iso.cell_centre(band[0].cell) - step)
		var exit := Iso.tile_to_world(Iso.cell_centre(band[-1].cell) + step)
		var pad := WINDOW_TILES * Iso.TILE_W + FADE_TILES * Iso.TILE_W
		var top_left := Vector2(minf(entry.x, exit.x) - pad, exit.y)
		var size := Vector2(absf(entry.x - exit.x) + 2.0 * pad, entry.y - exit.y)
		_copy = BackBufferCopy.new()
		# P10: 4.7.2's Compatibility renderer copies a rect copy's local rect as screen pixels, with
		# no canvas transform (drivers/gles3/rasterizer_canvas_gles3.cpp:414-421), so the band read
		# the Shadows group's back buffer, and the road unbent. The viewport's copy, or none, bends it.
		_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
		_copy.z_index = WARP_Z
		var args := OS.get_cmdline_user_args()
		if args.has("--probe-copy=rect"):
			_copy.copy_mode = BackBufferCopy.COPY_MODE_RECT
			_copy.rect = Rect2(top_left, size)
		elif args.has("--probe-copy=none"):
			_copy.copy_mode = BackBufferCopy.COPY_MODE_DISABLED
		_rect = ColorRect.new()
		_rect.position = top_left
		_rect.size = size
		_rect.z_index = WARP_Z
		_rect.material = _warp
		_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_world.add_child(_copy)
		_world.add_child(_rect)
		_warp.set_shader_parameter(&"entry_uv", (entry - top_left) / size)
		_warp.set_shader_parameter(&"exit_uv", (exit - top_left) / size)
		var shift_tiles := SHIFT_TILES
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with("--probe-shift="):
				shift_tiles = arg.trim_prefix("--probe-shift=").to_float()
		_warp.set_shader_parameter(&"shift", shift_tiles * Iso.TILE_W / size.x)
		_warp.set_shader_parameter(&"window", WINDOW_TILES * Iso.TILE_W / size.x)
		_warp.set_shader_parameter(&"fade", FADE_TILES * Iso.TILE_W / size.x)
		if OS.get_cmdline_user_args().has("--probe-tint"):
			_warp.set_shader_parameter(&"tint", Color(1.0, 0.0, 1.0, 0.3))
		print(
			(
				"probe: warp on path tiles %d-%d, heading %s, rect %s"
				% [
					band[0].path_index,
					band[-1].path_index,
					Heading.NAMES[band[0].heading],
					_rect.get_rect()
				]
			)
		)
		return true
	return false


func _straight_run(buffer: RoadBuffer, index: int, length: int) -> Array[RoadTile]:
	var run: Array[RoadTile] = []
	for k: int in range(index, index + length):
		var tile := buffer.path_tile(k)
		if tile == null or tile.type != RoadTile.Type.STRAIGHT or tile.set_piece != &"":
			return []
		if not run.is_empty() and tile.heading != run[0].heading:
			return []
		run.append(tile)
	return run


func _update_warp() -> void:
	if _rect == null:
		return
	var to_screen := _rect.get_global_transform_with_canvas()
	var screen := get_viewport().get_visible_rect().size
	var on_screen := to_screen.basis_xform(_rect.size)
	_warp.set_shader_parameter(&"rect_screen", on_screen / screen)
	if _frames % 60 == 0:
		var shown := to_screen * Rect2(Vector2.ZERO, _rect.size)
		print("probe: warp rect on screen %s, rect_screen %s" % [shown, on_screen / screen])


func _place_mirage(buffer: RoadBuffer) -> bool:
	for index: int in range(buffer.car_index() + 2, buffer.last_index() + 1):
		var tile := buffer.path_tile(index)
		if tile == null or not tile.is_junction() or tile.is_turn():
			continue
		var turn := Heading.turn_for(tile.turn_number, tile.heading)
		var source := _road.get_cell_source_id(tile.cell)
		_mirage_layer = TileMapLayer.new()
		_mirage_layer.tile_set = _road.tile_set
		_mirage_layer.position = _road.position
		_mirage_layer.material = _mirage
		_world.add_child(_mirage_layer)
		_world.move_child(_mirage_layer, _road.get_index() + 1)
		var crossroads := tile.exits | Heading.bit(turn)
		_mirage_layer.set_cell(tile.cell, source, Vector2i(crossroads - 1, GreyboxAtlas.Row.ROAD))
		var straight := Heading.bit(turn) | Heading.bit(Heading.opposite(turn))
		var taken := 0
		for k: int in range(1, MIRAGE_TILES + 1):
			var cell := tile.cell + Heading.VEC[turn] * k
			if buffer.tile_at(cell) != null:
				taken += 1
			_mirage_layer.set_cell(cell, source, Vector2i(straight - 1, GreyboxAtlas.Row.ROAD))
		var centre := Iso.tile_to_world(Iso.cell_centre(tile.cell))
		var ahead := Iso.tile_to_world(Iso.cell_centre(tile.cell) + Vector2(Heading.VEC[turn]))
		var unit := ahead - centre
		_mirage.set_shader_parameter(&"junction", centre)
		_mirage.set_shader_parameter(&"mirage_along", unit / unit.length_squared())
		_mirage.set_shader_parameter(&"mirage_length", float(MIRAGE_TILES) + 0.5)
		print(
			(
				"probe: mirage at decoy path tile %d, heading %s, turn %s, %d cells taken"
				% [index, Heading.NAMES[tile.heading], Heading.NAMES[turn], taken]
			)
		)
		return true
	return false


func _update_mirage() -> void:
	if _mirage_layer == null:
		return
	var lights := _world.headlights().material
	for parameter: StringName in HEADLIGHT_PARAMETERS:
		_mirage.set_shader_parameter(parameter, lights.get_shader_parameter(parameter))
