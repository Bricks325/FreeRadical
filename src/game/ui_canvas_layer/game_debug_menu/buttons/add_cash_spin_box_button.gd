@tool
extends SubmitSpinBox


func _ready() -> void:
	button.pressed.connect(_on_pressed)
	

func _on_pressed() -> void:
	GameManager.cash += spin_box.value
		
	
