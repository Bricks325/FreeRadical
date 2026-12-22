@tool
extends BaseWorker
class_name AtlasToolkitWorker


func on_run() -> void:
	var selected_atlas_data_indexes: Dictionary[int, bool] = model.selected_atlas_data_indexes
	start(selected_atlas_data_indexes.size())

	for index: int in selected_atlas_data_indexes.keys():
		var atlas_stem: String = model.atlas_data_stem_names[index]
		start_item(atlas_stem)
		process_item(atlas_stem)
		if finish_item():
			return


func process_item(atlas_stem: String) -> void:
	model = model as AtlasToolkitModel
	start_stage(1)
	var result: AtlasToolkitCollectorSubWorker.Result = (
		set_sub_worker(AtlasToolkitCollectorSubWorker).run(atlas_stem)
	)
	if finish_stage():
		return

	if model.generate_atlas_texture:
		start_stage(result.atlas_textures_sprites.size())
		var atlas_textures_dict: Dictionary[String, AtlasTexture] = (
			set_sub_worker(AtlasToolkitAtlasTextureGenerator).run(result.atlas_textures_sprites)
		)
		if finish_stage():
			return

		start_stage(atlas_textures_dict.size())
		set_sub_worker(AtlasToolkitSaver).run(atlas_textures_dict)
		if finish_stage():
			return

	if model.generate_sprite_frames:
		start_stage(result.sprite_frames_sprites.size())
		var sprite_frames_dict: Dictionary[String, SpriteFrames] = (
			set_sub_worker(AtlasToolkitSpriteFramesGenerator).run(result.sprite_frames_sprites)
		)
		if finish_stage():
			return

		start_stage(sprite_frames_dict.size())
		set_sub_worker(AtlasToolkitSaver).run(sprite_frames_dict)
		if finish_stage():
			return
