@tool
extends BaseAtlasToolkitGenerator
class_name AtlasToolkitSpriteFramesGenerator
## [SpriteFrames] 生成器。


const SPRITE_FRAMES_DATA_DIR: String = "res://addons/atlas_toolkit/sprite_frames_data/"


func run(sprite_frames_sprites: Array[AtlasToolkitSprite]) -> Dictionary[String, SpriteFrames]:
	var animation_data_dict: Dictionary[String, AtlasToolkitSpriteFramesDataAnimationData] = _load_animation_data()
	
	var sprite_frames_dict: Dictionary[String, SpriteFrames] = {}
	for sprite: AtlasToolkitSprite in sprite_frames_sprites:
		if progress_stage():
			break

		var relative_path: String = sprite.relative_path

		var sprite_frames_key: String = relative_path.get_base_dir().get_base_dir()
		var sprite_frames: SpriteFrames = sprite_frames_dict.get(sprite_frames_key)
		if not sprite_frames:
			sprite_frames = SpriteFrames.new()
			sprite_frames.remove_animation("default")
			sprite_frames_dict[sprite_frames_key] = sprite_frames

		var animation_name: String = relative_path.get_base_dir().get_file()
		if not sprite_frames.has_animation(animation_name):
			sprite_frames.add_animation(animation_name)

			var animation_key: String = relative_path.get_base_dir().replace("sprite_frames/", "")
			var animation_data: AtlasToolkitSpriteFramesDataAnimationData = animation_data_dict.get(animation_key)
			if not animation_data:
				Log.error("未找到动画数据，请检查 sprite_frames_data 中是否定义相关文件: %s" % animation_key)
				request_stop()
				break
			
			sprite_frames.set_animation_speed(animation_name, animation_data.fps)
			sprite_frames.set_animation_loop_mode(animation_name, animation_data.loop_mode)

			Log.verbose(
				"增加动画: sprite_frames=%s animation=%s fps=%s loop_mode=%s" % [
					sprite_frames_key, animation_name, animation_data.fps, animation_data.loop_mode
				]
			)
		
		sprite_frames.add_frame(animation_name, sprite.texture)

	return sprite_frames_dict


func _load_animation_data() -> Dictionary[String, AtlasToolkitSpriteFramesDataAnimationData]:
	var animation_data_dict: Dictionary[String, AtlasToolkitSpriteFramesDataAnimationData] = {}
	for animation_file: String in PathUtils.recursive_glob(SPRITE_FRAMES_DATA_DIR, "*.tres"):
		Log.verbose("加载动画数据: %s" % animation_file)

		var animation_key: String = animation_file.trim_prefix(SPRITE_FRAMES_DATA_DIR).get_basename()
		animation_data_dict[animation_key] = load(animation_file)
		if try_stop():
			break

	return animation_data_dict
