@tool
extends BaseSubWorker
class_name AtlasToolkitCollectorSubWorker


func run() -> Array[AtlasToolkitSprite]:
	var sprites: Array[AtlasToolkitSprite] = []
	var work_dir: String = model.work_dir

	for i: int in model.selected_atlas_data_indexes.keys():
		var atlas_stem: String = model.atlas_data_files[i]
		var atlas_data_file: String = work_dir.path_join(atlas_stem + ".json")
		Log.debug("处理图集数据文件: %s" % atlas_data_file)

		var atlas_data: Dictionary = PathUtils.load_json(atlas_data_file)
		for atlas_name: String in atlas_data.keys():
			var atlas_file: String = work_dir.path_join(atlas_name)
			var atlas: Texture2D = load(atlas_file)

			var sprite_data_dict: Dictionary = atlas_data[atlas_name]
			for relative_path: String in sprite_data_dict.keys():
				relative_path = relative_path.simplify_path()
				var sprite_data: Dictionary = sprite_data_dict[relative_path]
				var original_texture: AtlasTexture = restore_original_texture(atlas, sprite_data)
				
				var sprite := AtlasToolkitSprite.new()
				sprite.relative_path = relative_path
				sprite.texture = original_texture
				sprites.append(sprite)

				if try_stop():
					return sprites

	return sprites


## 从被裁剪透明边的纹理恢复原始纹理。
func restore_original_texture(atlas: Texture2D, sprite_data: Dictionary) -> AtlasTexture:
	var original_texture: AtlasTexture = AtlasTexture.new()
	original_texture.atlas = atlas

	var region: Array = sprite_data.region
	original_texture.region = Rect2(
		region[0], region[1], region[2], region[3]
	)
	original_texture.filter_clip = true

	var trim: Array = sprite_data.trim
	original_texture.margin = Rect2(trim[0], trim[1], trim[2], trim[3])

	return original_texture
