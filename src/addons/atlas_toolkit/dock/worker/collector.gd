@tool
extends BaseSubWorker
class_name AtlasToolkitCollectorSubWorker


func run(atlas_stem: String) -> Result:
	var result: Result = Result.new()
	
	var target_dir: String = model.target_dir
	var atlas_data_file: String = target_dir.path_join(atlas_stem + ".json")
	Log.debug("收集图集精灵...: %s" % atlas_data_file)
	
	var atlas_data: Dictionary = PathUtils.load_json(atlas_data_file)
	for atlas_name: String in atlas_data.keys():
		var atlas_file: String = target_dir.path_join(atlas_name)
		var atlas: Texture2D = load(atlas_file)

		var sprite_data_dict: Dictionary = atlas_data[atlas_name]
		for relative_path: String in sprite_data_dict.keys():
			var sprite_data: Dictionary = sprite_data_dict[relative_path]
			relative_path = relative_path.simplify_path().get_basename()
			var original_texture: AtlasTexture = restore_original_texture(atlas, sprite_data)
			
			var sprite := AtlasToolkitSprite.new()
			sprite.texture = original_texture
			sprite.relative_path = atlas_stem.path_join(relative_path)

			if relative_path.begins_with("atlas_textures/"):
				result.atlas_textures_sprites.append(sprite)
			elif relative_path.begins_with("sprite_frames/"):
				result.sprite_frames_sprites.append(sprite)

				for alias_relative_path: String in sprite_data.aliases:
					alias_relative_path = alias_relative_path.simplify_path().get_basename()

					var alias_sprite := AtlasToolkitSprite.new()
					alias_sprite.texture = original_texture
					alias_sprite.relative_path = atlas_stem.path_join(alias_relative_path)

					result.sprite_frames_sprites.append(alias_sprite)

			Log.verbose("收集精灵: %s" % relative_path)

			if try_stop():
				return result

	Log.debug(
		"收集精灵完毕: atlas_textures_sprite_count=%s, sprite_frames_sprite_count=%s" % [
			result.atlas_textures_sprites.size(), result.sprite_frames_sprites.size()
		]
	)
	progress_stage()
	return result


## 从被裁剪透明边的纹理恢复原始纹理。
func restore_original_texture(atlas: Texture2D, sprite_data: Dictionary) -> AtlasTexture:
	var original_texture: AtlasTexture = AtlasTexture.new()
	original_texture.atlas = atlas

	var region: Array = sprite_data.region
	original_texture.region = Rect2(region[0], region[1], region[2], region[3])
	original_texture.filter_clip = true

	var margin: Array = sprite_data.margin
	original_texture.margin = Rect2(margin[0], margin[1], margin[2], margin[3])

	return original_texture


class Result extends RefCounted:
	var atlas_textures_sprites: Array[AtlasToolkitSprite] = []
	var sprite_frames_sprites: Array[AtlasToolkitSprite] = []
