@tool
extends HBoxContainer
class_name LabeledOptionButton


signal item_selected(index: int)


@export_category("Label")
## 标签文本。
@export var text: String = "":
	set(new_text): 
		text = new_text
		if label:
			label.text = new_text

@export_group("Reference")
## 选项按钮引用。
@export var option_button: OptionButton = null
## 标签引用。
@export var label: Label = null


func _ready():
	option_button.item_selected.connect(_on_item_selected)

	label.text = text


func _on_item_selected(index: int) -> void:
	item_selected.emit(index)
