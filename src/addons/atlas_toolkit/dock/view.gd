@tool
extends BaseView
class_name AtlasToolkitView
## 图集工具箱视图。


@export_group("Reference")
## 目标目录输入框引用。
@export var target_dir_line_edit: LineEdit
## 目标目录浏览按钮引用。
@export var target_dir_browse_button: Button
## 目标目录文件选择器引用。
@export var target_dir_dialog: EditorFileDialog

## 全选按钮引用。
@export var select_all_button: Button
## 取消全选按钮引用。
@export var deselect_all_button: Button
## 刷新按钮引用。
@export var refresh_button: Button

## 图集列表引用。
@export var atlas_list: ItemList

## 输出目录输入框引用。
@export var output_dir_line_edit: LineEdit
## 输出目录浏览按钮引用。
@export var output_dir_browse_button: Button
## 输出目录文件选择器引用。
@export var output_dir_dialog: EditorFileDialog

## 开始处理按钮引用。
@export var start_button: Button
## 生成 [AtlasTexture] 复选按钮引用。
@export var generate_atlas_texture_check_button: CheckButton
## 生成 [SpriteFrames] 复选按钮引用。
@export var generate_sprite_frames_check_button: CheckButton


func _ready() -> void:
	target_dir_browse_button.pressed.connect(_on_target_dir_browse_button_pressed)
	output_dir_browse_button.pressed.connect(_on_output_dir_browse_button_pressed)


func on_refresh(model: BaseModel) -> void:
	atlas_list.clear()
	for atlas_file: String in model.atlas_data_files:
		atlas_list.add_item(atlas_file.get_basename())

	for i: int in model.selected_atlas_data_indexes.keys():
		if i >= atlas_list.item_count:
			continue

		atlas_list.select(i, false)

	target_dir_line_edit.text = model.target_dir
	
	output_dir_line_edit.text = model.output_dir


func _on_select_all_button_pressed() -> void:
	for i: int in atlas_list.item_count:
		atlas_list.select(i, false)
		atlas_list.multi_selected.emit(i, true)


func _on_deselect_all_button_pressed() -> void:
	for i: int in atlas_list.item_count:
		atlas_list.deselect(i)
		atlas_list.multi_selected.emit(i, false)


func _on_target_dir_browse_button_pressed() -> void:
	target_dir_dialog.visible = true


func _on_output_dir_browse_button_pressed() -> void:
	output_dir_dialog.visible = true
