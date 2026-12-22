@tool
extends SubmitSpinBox


func _ready() -> void:
	super()
	button.pressed.connect(_on_pressed)
	

func _on_pressed() -> void:
	GameManager.life += int(spin_box.value)
		
	
