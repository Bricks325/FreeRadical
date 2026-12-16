@tool
extends AtlasToolkitGenerator
class_name AtlasToolkitSpriteFramesGenerator
## [SpriteFrames] 生成器。


func run(sprites: Array[AtlasToolkitSprite]) -> Dictionary[String, SpriteFrames]:
	var animation_data_dict: Dictionary[String, AtlasToolkitSpriteFramesDataAnimationData] = _load_animation_data()
	if try_stop():
		return {}

	var sprite_frames_dict: Dictionary[String, SpriteFrames] = {}
	for sprite in sprites:
		if try_stop():
			break

		if not sprite.relative_path.begins_with("sprite_frames"):
			continue

		var animation_name: String = sprite.relative_path.trim_prefix("sprite_frames/").get_base_dir()
		var sprite_frames_name: String = animation_name.get_base_dir()

		var sprite_frames: SpriteFrames = sprite_frames_dict.get(sprite_frames_name)
		if not sprite_frames:
			sprite_frames = SpriteFrames.new()
			sprite_frames.remove_animation("default")
			sprite_frames_dict[sprite_frames_name] = sprite_frames

		var animation_data: AtlasToolkitSpriteFramesDataAnimationData = animation_data_dict.get(animation_name)
		if not animation_data:
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, animation_data.fps)
			sprite_frames.set_animation_loop_mode(animation_name, animation_data.loop_mode)

			Log.verbose(
				"增加动画: sprite_frames=%s animation=%s fps=%s loop_mode=%s" % [
					sprite_frames_name, animation_name, animation_data.fps, animation_data.loop_mode
				]
			)
		
		sprite_frames.add_frame(animation_name, sprite.texture)

	return sprite_frames_dict


func _load_animation_data() -> Dictionary[String, AtlasToolkitSpriteFramesDataAnimationData]:
	var animation_data_dict: Dictionary[String, AtlasToolkitSpriteFramesDataAnimationData] = {}
	for animation_file: String in PathUtils.glob(
		"res://addons/atlas_toolkit/sprite_frames_data/", "*.tres"
	):
		animation_data_dict[animation_file] = load(animation_file)
		if try_stop():
			break

	return animation_data_dict