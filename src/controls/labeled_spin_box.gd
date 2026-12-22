@tool
extends HBoxContainer
class_name LabeledSpinBox


signal value_changed(value: float)


@export_category("Label")
## 标签文本。
@export var text: String = "":
	set(new_text): 
		text = new_text
		if label:
			label.text = new_text
		
@export_category("SpinBox")
## 数值调节框前缀。
@export var prefix: String = "":
	set(new_prefix): 
		prefix = new_prefix
		if spin_box:
			spin_box.prefix = new_prefix
## 数值调节框后缀。
@export var suffix: String = "":
	set(new_suffix): 
		suffix = new_suffix
		if spin_box:
			spin_box.suffix = new_suffix
## 数值调节框步长。
@export var step: float = 0.0:
	set(new_step): 
		step = new_step
		if spin_box:
			spin_box.step = new_step
## 数值调节框值。
@export var value: float = 0.0:
	set(new_value): 
		value = new_value
		if spin_box:
			spin_box.value = new_value

@export_group("Reference")
## 数值调节框引用。
@export var spin_box: SpinBox = null
## 标签引用。
@export var label: Label = null


func _ready():
	spin_box.value_changed.connect(_on_value_changed)

	label.text = text
	spin_box.prefix = prefix
	spin_box.suffix = suffix
	spin_box.step = step
	spin_box.value = value


func _on_value_changed(p_value: float) -> void:
	value_changed.emit(p_value)
