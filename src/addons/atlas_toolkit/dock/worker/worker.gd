@tool
extends BaseWorker
class_name AtlasToolkitWorker


func run() -> void:
	var sprites: Array[AtlasToolkitSprite] = (
		set_sub_worker(AtlasToolkitCollectorSubWorker).run()
	)
	if try_stop():
		return
	Log.debug("收集到 %d 个精灵" % sprites.size())

	if model.generate_atlas_textures:
		var atlas_textures_dict: Dictionary[String, AtlasTexture] = (
			set_sub_worker(AtlasToolkitAtlasTextureGenerator).run(sprites)
		)
		set_sub_worker(AtlasToolkitSaver).run(atlas_textures_dict)
		if try_stop():
			return

	if model.generate_sprite_frames:
		var sprite_frames_dict: Dictionary[String, SpriteFrames] = (
			set_sub_worker(AtlasToolkitSpriteFramesGenerator).run(sprites)
		)
		set_sub_worker(AtlasToolkitSaver).run(sprite_frames_dict)
		if try_stop():
			return
