@tool
extends BaseModel
class_name AtlasToolkitModel
## 图集工具箱模型。


## 配置。
var config: AtlasToolkitConfig
## 目标目录。
var target_dir: String:
	get: return get_target_dir()
	set(path): set_target_dir(path)

## 图集数据文件根名列表。
var atlas_data_stem_names: Array[String] = []
## 选中的图集数据文件索引集合。
var selected_atlas_data_indexes: Dictionary[int, bool]:
	get: return get_selected_atlas_data_indexes()
	set(indexes): set_selected_atlas_data_indexes(indexes)

## 输出目录。
var output_dir: String:
	get: return get_output_dir()
	set(path): set_output_dir(path)
## 生成 [AtlasTexture]。
var generate_atlas_texture: bool:
	get: return get_generate_atlas_texture()
	set(generate): set_generate_atlas_texture(generate)
## 生成 [SpriteFrames]。
var generate_sprite_frames: bool:
	get: return get_generate_sprite_frames()
	set(generate): set_generate_sprite_frames(generate)


func _init() -> void:
	config = load("res://addons/atlas_toolkit/config.tres")
	refresh()


## 获取目标目录。
func get_target_dir() -> String:
	return config.target_dir


## 设置目标目录。
func set_target_dir(path: String) -> void:
	config.target_dir = path
	refresh()


## 获取选中的图集数据文件索引集合。
func get_selected_atlas_data_indexes() -> Dictionary[int, bool]:
	return config.selected_atlas_data_indexes


## 设置选中的图集数据文件索引集合。
func set_selected_atlas_data_indexes(indexes: Dictionary[int, bool]) -> void:
	config.selected_atlas_data_indexes = indexes
	emit_changed()


## 获取输出目录。
func get_output_dir() -> String:
	return config.output_dir


## 设置输出目录。
func set_output_dir(path: String) -> void:
	config.output_dir = path
	emit_changed()


## 刷新模型数据。
func refresh() -> void:
	atlas_data_stem_names.clear()
	var files: PackedStringArray = PathUtils.open_dir(target_dir).get_files()
	for file: String in files:
		if file.get_extension() != "json":
			continue
			
		atlas_data_stem_names.append(file.get_file().get_basename())

	for file_index: int in atlas_data_stem_names.size():
		if file_index < files.size():
			continue

		selected_atlas_data_indexes.erase(file_index)
	emit_changed()


## 选中图集数据文件。
func select_atlas_data(index: int, selected: bool, no_signal: bool = false) -> void:
	if selected:
		selected_atlas_data_indexes[index] = selected
	else:
		selected_atlas_data_indexes.erase(index)

	if no_signal:
		return
		
	emit_changed()


## 选中所有图集数据文件。
func select_all_atlas_data() -> void:
	for i: int in atlas_data_stem_names.size():
		select_atlas_data(i, true, false)

	emit_changed()


## 取消选中所有图集数据文件。
func deselect_all_atlas_data() -> void:
	for i: int in atlas_data_stem_names.size():
		select_atlas_data(i, false, false)

	emit_changed()


## 获取生成 [AtlasTexture]。
func get_generate_atlas_texture() -> bool:
	return config.generate_atlas_texture


## 设置生成 [AtlasTexture]。
func set_generate_atlas_texture(generate: bool) -> void:
	config.generate_atlas_texture = generate
	emit_changed()


## 获取生成 [SpriteFrames]。
func get_generate_sprite_frames() -> bool:
	return config.generate_sprite_frames


## 设置生成 [SpriteFrames]。
func set_generate_sprite_frames(generate: bool) -> void:
	config.generate_sprite_frames = generate
	emit_changed()
