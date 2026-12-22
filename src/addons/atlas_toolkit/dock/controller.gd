@tool
extends BaseWorkerController
class_name AtlasToolkitController


func on_connect_signals() -> void:
	view = view as AtlasToolkitView
	model = model as AtlasToolkitModel
	view.target_dir_dialog.dir_selected.connect(model.set_target_dir)
	view.atlas_list.multi_selected.connect(model.select_atlas_data)
	
	view.select_all_button.pressed.connect(model.select_all_atlas_data)
	view.deselect_all_button.pressed.connect(model.deselect_all_atlas_data)
	view.refresh_button.pressed.connect(_on_refresh_button_pressed)

	view.output_dir_dialog.dir_selected.connect(model.set_output_dir)
	view.start_button.pressed.connect(_on_start_button_pressed)
	view.generate_atlas_texture_check_button.toggled.connect(model.set_generate_atlas_texture)
	view.generate_sprite_frames_check_button.toggled.connect(model.set_generate_sprite_frames)


func create_model() -> BaseModel:
	return AtlasToolkitModel.new()


func _on_refresh_button_pressed() -> void:
	model.refresh()
	view.refresh(model)


func _on_start_button_pressed() -> void:
	run_worker(AtlasToolkitWorker)
