class_name EditorCatalog
extends RefCounted

# Data-driven specs for map sizes, themes, liquids, traps, mechanics, cards, decorations,
# and unimplemented WIP assets (recycled from the ECS 179 Aegis spec/factory pattern).

const TILE_SIZE := 32
const TILEMAP_SCALE := Vector2(2, 2)
const CARD_WORLD_SCALE := Vector2(0.75, 0.75)

const MOVING_PLATFORM_SCENE := "res://scenes/moving_platform.tscn"
const SPIKE_SCENE := "res://scenes/spike.tscn"
const PORTAL_SCENE := "res://scenes/portal.tscn"
const KILLZONE_SCENE := "res://scenes/level_killzone.tscn"
const LIQUIDS_TILESET := "res://assets/environments/seasonal/misc_universal/liquids_tileset.tres"
const SPIKE_TEXTURE := "res://assets/environments/hazards/spikes/spike_16_bit_sheet.png"

const MAP_SIZES := [
	{
		"id": "small",
		"label": "Small",
		"cols": 40,
		"rows": 20,
		"fixed_camera": true,
		"play_zoom": 0.72,
	},
	{
		"id": "medium",
		"label": "Medium",
		"cols": 64,
		"rows": 30,
		"fixed_camera": false,
		"play_zoom": 0.82,
	},
	{
		"id": "big",
		"label": "Big",
		"cols": 96,
		"rows": 42,
		"fixed_camera": false,
		"play_zoom": 0.82,
	},
]

const THEMES := [
	{
		"id": "grassland",
		"label": "Grassland",
		"short": "Grass",
		"tileset": "res://assets/environments/seasonal/grassland/grassland_tileset.tres",
		"scenery": "res://assets/environments/seasonal/grassland/grassland_scenery.tscn",
		"terrain_png": "res://assets/environments/seasonal/grassland/tiles/terrain_16x16.png",
		"color": Color(0.32, 0.74, 0.36),
	},
	{
		"id": "autumn",
		"label": "Autumn",
		"short": "Autumn",
		"tileset": "res://assets/environments/seasonal/autumn_forest/autumn_forest_tileset.tres",
		"scenery": "res://assets/environments/seasonal/autumn_forest/autumn_forest_scenery.tscn",
		"terrain_png": "res://assets/environments/seasonal/autumn_forest/tiles/terrain_16x16.png",
		"color": Color(0.86, 0.50, 0.22),
	},
	{
		"id": "winter",
		"label": "Winter",
		"short": "Winter",
		"tileset": "res://assets/environments/seasonal/winter_world/winter_world_tileset.tres",
		"scenery": "res://assets/environments/seasonal/winter_world/winter_world_scenery.tscn",
		"terrain_png": "res://assets/environments/seasonal/winter_world/tiles/terrain_16x16.png",
		"color": Color(0.55, 0.80, 0.96),
	},
	{
		"id": "tropics",
		"label": "Tropics",
		"short": "Tropics",
		"tileset": "res://assets/environments/seasonal/tropics/tropics_tileset.tres",
		"scenery": "res://assets/environments/seasonal/tropics/tropics_scenery.tscn",
		"terrain_png": "res://assets/environments/seasonal/tropics/tiles/terrain_16x16.png",
		"color": Color(0.24, 0.78, 0.72),
	},
]

# Paintable animated liquids in liquids_tileset.tres (source_id 0=water, 1=lava, 2=oil).
const LIQUIDS := [
	{
		"id": "water",
		"label": "Water",
		"source_id": 0,
		"texture": "res://assets/environments/seasonal/misc_universal/tiles/water_frames_16x32.png",
		"color": Color(0.2, 0.6, 0.95),
	},
	{
		"id": "lava",
		"label": "Lava",
		"source_id": 1,
		"texture": "res://assets/environments/seasonal/misc_universal/tiles/lava_frames_16x32.png",
		"color": Color(0.95, 0.35, 0.12),
	},
	{
		"id": "oil",
		"label": "Oil",
		"source_id": 2,
		"texture": "res://assets/environments/seasonal/misc_universal/tiles/bubbling_oil_frames_16x32.png",
		"color": Color(0.32, 0.26, 0.38),
	},
]

# Preset moving platform scenes (in addition to the 2-click custom Moving Platform).
const MOVING_PRESETS := [
	{"id": "mp_h", "label": "Moving H", "scene": "res://scenes/moving_platform_horizontal.tscn", "category": "MovingPlatforms", "rotatable": false},
	{"id": "mp_h_long", "label": "Moving H Long", "scene": "res://scenes/moving_platform_horizontal_long_distance.tscn", "category": "MovingPlatforms", "rotatable": false},
	{"id": "mp_h_fast", "label": "Moving H Fast", "scene": "res://scenes/moving_platform_horizontal_superfast.tscn", "category": "MovingPlatforms", "rotatable": false},
	{"id": "mp_v", "label": "Moving V", "scene": "res://scenes/moving_platform_vertical.tscn", "category": "MovingPlatforms", "rotatable": false},
	{"id": "mp_v_long", "label": "Moving V Long", "scene": "res://scenes/moving_platform_vertical_long_distance.tscn", "category": "MovingPlatforms", "rotatable": false},
	{"id": "mp_v_fast", "label": "Moving V Fast", "scene": "res://scenes/moving_platform_vertical_super_fast.tscn", "category": "MovingPlatforms", "rotatable": false},
]

# All implemented traps & hazards.
# "two_point": true means 2-click Point A -> Point B placement (uses PointA / PointB markers).
const TRAPS := [
	{
		"id": "spike",
		"label": "Spike",
		"scene": "res://scenes/spike.tscn",
		"category": "Traps",
		"rotatable": true,
		"two_point": false,
		"icon_tex": "res://assets/environments/hazards/spikes/spike_16_bit_sheet.png",
		"icon_region": Rect2(0, 0, 16, 16),
	},
	{
		"id": "spike_trap",
		"label": "Pop-up Spike",
		"scene": "res://scenes/traps/spike_trap.tscn",
		"category": "Traps",
		"rotatable": true,
		"two_point": false,
		"icon_tex": "res://assets/environments/hazards/traps/Spike_B.png",
		"icon_region": Rect2(96, 0, 32, 32),
	},
	{
		"id": "spear_trap",
		"label": "Spear Trap",
		"scene": "res://scenes/traps/spear_trap.tscn",
		"category": "Traps",
		"rotatable": true,
		"two_point": false,
		"icon_tex": "res://assets/environments/hazards/traps/Spear.png",
		"icon_region": Rect2(80, 0, 16, 64),
	},
	{
		"id": "shuriken_trap",
		"label": "Shuriken",
		"scene": "res://scenes/traps/shuriken_trap.tscn",
		"category": "Traps",
		"rotatable": false,
		"two_point": false,
		"icon_tex": "res://assets/environments/hazards/traps/Suriken.png",
		"icon_region": Rect2(0, 0, 32, 32),
	},
	{
		"id": "moving_shuriken_trap",
		"label": "Moving Shuriken",
		"scene": "res://scenes/traps/moving_shuriken_trap.tscn",
		"category": "Traps",
		"rotatable": false,
		"two_point": true,
		"icon_tex": "res://assets/environments/hazards/traps/Suriken.png",
		"icon_region": Rect2(32, 0, 32, 32),
	},
	{
		"id": "spike_runner_trap",
		"label": "Spike Runner",
		"scene": "res://scenes/traps/spike_runner_trap.tscn",
		"category": "Traps",
		"rotatable": false,
		"two_point": true,
		"icon_tex": "res://assets/environments/hazards/traps/Trap_Spike_Run.png",
		"icon_region": Rect2(0, 0, 32, 32),
	},
	{
		"id": "arrow_shooter_trap",
		"label": "Arrow Shooter",
		"scene": "res://scenes/traps/arrow_shooter_trap.tscn",
		"category": "Traps",
		"rotatable": true,
		"two_point": false,
		"icon_tex": "res://assets/environments/hazards/traps/Shooter_Arrow_Trap_Body.png",
		"icon_region": Rect2(0, 0, 16, 16),
	},
	{
		"id": "shrink_death_zone",
		"label": "Shrink Zone",
		"scene": "res://scenes/shrink_death_zone.tscn",
		"category": "Traps",
		"rotatable": false,
		"two_point": false,
		"icon_tex": "",
		"icon_region": Rect2(),
	},
]

# Interactive level mechanics.
const MECHANICS := [
	{
		"id": "duration_boost",
		"label": "Duration Boost",
		"scene": "res://scenes/duration_boost.tscn",
		"category": "Mechanics",
		"rotatable": false,
		"icon_tex": "res://assets/environments/hazards/traps/Arrow_Double_Jump.png",
		"icon_region": Rect2(0, 0, 16, 16),
	},
	{
		"id": "rune_key",
		"label": "Rune Key",
		"scene": "res://scenes/rune_key.tscn",
		"category": "Mechanics",
		"rotatable": false,
		"icon_tex": "res://assets/fx/portals/glyphs/arcane_runes/arcane_runes_32x32_sheet_purple.png",
		"icon_region": Rect2(0, 0, 32, 32),
	},
	{
		"id": "rune_door",
		"label": "Rune Door",
		"scene": "res://scenes/rune_door.tscn",
		"category": "Mechanics",
		"rotatable": false,
		"icon_tex": "res://assets/fx/portals/effects/arcane_rune_circle/arcane_rune_circle_64x64_sheet.png",
		"icon_region": Rect2(0, 0, 64, 64),
	},
	{
		"id": "teleport_system",
		"label": "Teleporter",
		"scene": "res://scenes/teleport_system.tscn",
		"category": "Mechanics",
		"rotatable": false,
		"icon_tex": "",
		"icon_region": Rect2(),
	},
]

# All 9 animal cards.
const CARDS := [
	{"id": "FROG", "label": "Frog", "scene": "res://scenes/cards/level/frog_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_frog_full.png"},
	{"id": "BUNNY", "label": "Bunny", "scene": "res://scenes/cards/level/bunny_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_bunny_full.png"},
	{"id": "HEDGEHOG", "label": "Hedgehog", "scene": "res://scenes/cards/level/hedgehog_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_hedgehog_full.png"},
	{"id": "CAT", "label": "Cat", "scene": "res://scenes/cards/level/cat_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_cat_full.png"},
	{"id": "SNAIL", "label": "Snail", "scene": "res://scenes/cards/level/snail_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_snail_full.png"},
	{"id": "MOUSE", "label": "Mouse", "scene": "res://scenes/cards/level/mouse_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_mouse_full.png"},
	{"id": "AXOLOTL", "label": "Axolotl", "scene": "res://scenes/cards/level/axolotl_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_axolotl_full.png"},
	{"id": "BAT", "label": "Bat", "scene": "res://scenes/cards/level/bat_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_bat_full.png"},
	{"id": "SPIDER", "label": "Spider", "scene": "res://scenes/cards/level/spider_level_card.tscn", "icon": "res://assets/ui/cards/animal_cards/card_spider_full.png"},
]

# Unimplemented hazard / platform / prop sprites (placed as Sprite2D placeholders in editor & .tscn).
const UNIMPLEMENTED := [
	{"id": "wip_bomb", "label": "Bomb [WIP]", "texture": "res://assets/environments/hazards/traps/Bomb.png", "region": Rect2(0, 0, 32, 32)},
	{"id": "wip_falling_platform", "label": "Fall Plat [WIP]", "texture": "res://assets/environments/hazards/traps/FallingPlatfrom.png", "region": Rect2(0, 0, 32, 16)},
	{"id": "wip_falling_rock", "label": "Fall Rock [WIP]", "texture": "res://assets/environments/hazards/traps/FallingRock.png", "region": Rect2(0, 0, 32, 32)},
	{"id": "wip_fan", "label": "Wind Fan [WIP]", "texture": "res://assets/environments/hazards/traps/Fan.png", "region": Rect2(0, 0, 32, 16)},
	{"id": "wip_fire", "label": "Fire [WIP]", "texture": "res://assets/environments/hazards/traps/Fire.png", "region": Rect2(0, 0, 16, 16)},
	{"id": "wip_firebox", "label": "Fire Box [WIP]", "texture": "res://assets/environments/hazards/traps/FireBox.png", "region": Rect2(0, 0, 16, 32)},
	{"id": "wip_jumper", "label": "Jumper [WIP]", "texture": "res://assets/environments/hazards/traps/Jumper.png", "region": Rect2(0, 0, 32, 16)},
	{"id": "wip_spike_ball", "label": "Spike Ball [WIP]", "texture": "res://assets/environments/hazards/traps/SpikeBall.png", "region": Rect2(0, 0, 21, 21)},
	{"id": "wip_wall_spike", "label": "Trap Spike [WIP]", "texture": "res://assets/environments/hazards/traps/Trap_Spike.png", "region": Rect2(0, 0, 16, 32)},
	{"id": "wip_brick", "label": "Break Brick [WIP]", "texture": "res://assets/environments/hazards/traps/Brick1.png", "region": Rect2(0, 0, 32, 32)},
	{"id": "wip_wood", "label": "Wood Block [WIP]", "texture": "res://assets/environments/hazards/traps/Wood.png", "region": Rect2(0, 0, 16, 16)},
	{"id": "wip_chain", "label": "Chain Hook [WIP]", "texture": "res://assets/environments/hazards/traps/Be_Xich.png", "region": Rect2(0, 0, 16, 16)},
	{"id": "wip_plat_c", "label": "Metal Plat [WIP]", "texture": "res://assets/environments/hazards/traps/Moving Platfrom_C.png", "region": Rect2(0, 0, 48, 8)},
	{"id": "wip_plat_d", "label": "Brown Plat [WIP]", "texture": "res://assets/environments/hazards/traps/Moving Platfrom_D.png", "region": Rect2(0, 0, 48, 8)},
	{"id": "wip_plat_g", "label": "Block Plat [WIP]", "texture": "res://assets/environments/hazards/traps/Moving Platfrom_G.png", "region": Rect2(0, 0, 32, 16)},
	{"id": "wip_plat_h", "label": "Spike Plat [WIP]", "texture": "res://assets/environments/hazards/traps/Moving Platfrom_H.png", "region": Rect2(0, 0, 32, 16)},
]

# Decoration folders scanned automatically so every biome decoration is included.
const DECORATION_GROUPS := [
	{"id": "grassland", "label": "Grassland", "dir": "res://scenes/decorations/grassland"},
	{"id": "autumn_forest", "label": "Autumn", "dir": "res://scenes/decorations/autumn_forest"},
	{"id": "winter_world", "label": "Winter", "dir": "res://scenes/decorations/winter_world"},
	{"id": "tropics", "label": "Tropics", "dir": "res://scenes/decorations/tropics"},
	{"id": "misc", "label": "Misc", "dir": "res://scenes/decorations/misc"},
]

static var _decor_cache: Array[Dictionary] = []
static var _icon_cache: Dictionary = {}


static func get_size_spec(size_id: String) -> Dictionary:
	for spec in MAP_SIZES:
		if spec["id"] == size_id:
			return spec
	return MAP_SIZES[0]


static func get_map_pixel_size(size_id: String) -> Vector2:
	var spec := get_size_spec(size_id)
	return Vector2(int(spec["cols"]) * TILE_SIZE, int(spec["rows"]) * TILE_SIZE)


static func get_theme_spec(theme_id: String) -> Dictionary:
	for spec in THEMES:
		if spec["id"] == theme_id:
			return spec
	return THEMES[0]


static func get_liquid_spec(liquid_id: String) -> Dictionary:
	for spec in LIQUIDS:
		if spec["id"] == liquid_id:
			return spec
	return {}


static func get_card_spec(animal_id: String) -> Dictionary:
	var upper := animal_id.to_upper()
	for spec in CARDS:
		if spec["id"] == upper:
			return spec
	return CARDS[0]


static func get_decorations() -> Array[Dictionary]:
	if not _decor_cache.is_empty():
		return _decor_cache
	for grp in DECORATION_GROUPS:
		var dir_path: String = grp["dir"]
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		var names: Array[String] = []
		dir.list_dir_begin()
		var fn := dir.get_next()
		while not fn.is_empty():
			if not dir.current_is_dir() and fn.ends_with(".tscn"):
				names.append(fn)
			fn = dir.get_next()
		dir.list_dir_end()
		names.sort()
		for fn_item in names:
			var base := fn_item.get_basename()
			var label := base.replace("_", " ").capitalize()
			_decor_cache.append({
				"id": "decor_%s_%s" % [grp["id"], base],
				"group": grp["label"],
				"label": label,
				"scene": dir_path.path_join(fn_item),
				"category": "Decorations",
				"rotatable": false,
			})
	return _decor_cache


static func get_scene_asset_spec(asset_id: String) -> Dictionary:
	for list in [TRAPS, MECHANICS, MOVING_PRESETS, get_decorations()]:
		for spec in list:
			if spec["id"] == asset_id:
				return spec
	return {}


static func get_unimplemented_spec(wip_id: String) -> Dictionary:
	for spec in UNIMPLEMENTED:
		if spec["id"] == wip_id:
			return spec
	return {}


static func make_region_icon(tex_path: String, region: Rect2) -> Texture2D:
	if tex_path.is_empty():
		return null
	var key := "%s|%s" % [tex_path, str(region)]
	if _icon_cache.has(key):
		return _icon_cache[key]
	var tex := load(tex_path) as Texture2D
	if tex == null:
		return null
	if region.size.x <= 0.0 or region.size.y <= 0.0:
		_icon_cache[key] = tex
		return tex
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = region
	_icon_cache[key] = atlas
	return atlas


static func make_platform_icon(theme_id: String) -> Texture2D:
	var spec := get_theme_spec(theme_id)
	return make_region_icon(spec["terrain_png"], Rect2(4 * 16, 1 * 16, 16, 16))


static func make_moving_platform_icon(theme_id: String) -> Texture2D:
	var spec := get_theme_spec(theme_id)
	return make_region_icon(spec["terrain_png"], Rect2(9 * 16, 3 * 16, 32, 16))


static func make_liquid_icon(liquid_id: String) -> Texture2D:
	var spec := get_liquid_spec(liquid_id)
	if spec.is_empty():
		return null
	return make_region_icon(spec["texture"], Rect2(0, 0, 16, 16))


static func make_spike_icon() -> Texture2D:
	return make_region_icon(SPIKE_TEXTURE, Rect2(0, 0, 16, 16))


static func extract_scene_icon(scene_path: String) -> Texture2D:
	if scene_path.is_empty():
		return null
	if _icon_cache.has(scene_path):
		return _icon_cache[scene_path]
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate()
	var result: Texture2D = null
	var sprites: Array = []
	if inst is Sprite2D:
		sprites.append(inst)
	sprites.append_array(inst.find_children("*", "Sprite2D", true, false))
	for s in sprites:
		var sp := s as Sprite2D
		if sp.texture != null:
			if sp.region_enabled and sp.region_rect.size.x > 0.0 and sp.region_rect.size.y > 0.0:
				var atlas := AtlasTexture.new()
				atlas.atlas = sp.texture
				atlas.region = sp.region_rect
				result = atlas
			else:
				result = sp.texture
			break
	if result == null:
		var anims := inst.find_children("*", "AnimatedSprite2D", true, false)
		for a in anims:
			var anim := a as AnimatedSprite2D
			if anim.sprite_frames != null and anim.sprite_frames.get_animation_names().size() > 0:
				var anim_name := anim.sprite_frames.get_animation_names()[0]
				if anim.sprite_frames.get_frame_count(anim_name) > 0:
					result = anim.sprite_frames.get_frame_texture(anim_name, 0)
					break
	inst.free()
	_icon_cache[scene_path] = result
	return result


static func get_asset_icon(spec: Dictionary) -> Texture2D:
	if spec.has("icon_tex") and not str(spec["icon_tex"]).is_empty():
		return make_region_icon(str(spec["icon_tex"]), spec.get("icon_region", Rect2()))
	if spec.has("texture"):
		return make_region_icon(str(spec["texture"]), spec.get("region", Rect2()))
	if spec.has("icon"):
		return load(str(spec["icon"])) as Texture2D
	if spec.has("scene"):
		return extract_scene_icon(str(spec["scene"]))
	return null
