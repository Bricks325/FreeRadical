extends Control
class_name SelectMenuButton


@export_group("Reference")
## 按钮引用。
@export var button: Button

## 是否禁用。
var disabled: bool = false
## 选择菜单引用。
var select_menu: TowerUpgradeSelectMenu = null
## 选择的实体。
var selected_entity: Entity = null
## 预览实体场景。
var preview_entity_scene: String = ""
## 预览实体引用
var preview_entity: Entity = null


func _ready() -> void:
	button.pressed.connect(_on_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
		
	_update()
		
		
func _process(_delta: float) -> void:
	if not selected_entity:
		return
	
	_update()
		
		
func _update() -> void: pass

		
func _disable() -> void:
	disabled = true
	button.disabled = true
	set_instance_shader_parameter("strength", 1.0)
	
	
func _enable() -> void:
	disabled = false
	button.disabled = false
	set_instance_shader_parameter("strength", 0)

	
func _on_mouse_entered() -> void:
	if disabled:
		return
	
	if preview_entity_scene:
		if selected_entity:
			selected_entity.visible = false
			preview_entity = EntityManager.create_entity(preview_entity_scene)
			preview_entity.global_position = selected_entity.global_position
			
			EntityManager.queue_insert_entity(preview_entity)
	
	
func _on_mouse_exited() -> void:
	_hide_preview()
		
		
func _on_pressed() -> void: 
	_hide_preview()


func _hide_preview() -> void:
	if preview_entity:
		EntityManager.queue_remove_entity(preview_entity)
		preview_entity = null
		
		if selected_entity:
			selected_entity.visible = true
	
	
