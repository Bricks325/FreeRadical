@tool
extends HBoxContainer
class_name SubmitSpinBox


@export_category("Button")
## 按钮文本。
@export var text: String = "":
	set(new_text): 
		text = new_text
		if button:
			button.text = new_text

@export_category("SpinBox")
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
## 按钮引用。
@export var button: Button = null


func _ready():
	button.text = text
	spin_box.suffix = suffix
	spin_box.step = step
	spin_box.value = value
