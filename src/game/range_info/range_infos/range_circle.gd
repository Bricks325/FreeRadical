extends TextureRect
class_name RangeCircle


## 实际大小。
@export var actual_radius: float = 100.0
## y 轴缩放。
@export_custom(PROPERTY_HINT_NONE, "suffix: x") var y_scale: float = 0.7
## 缩放缓动时长。
@export_custom(PROPERTY_HINT_NONE, "suffix: s") var scale_tween_duration: float = 0.15

## 缩放缓动补间。
var scale_tween: Tween = null
## 上次显示的半径。
var last_radius: float = 0.0


func _ready() -> void:
	scale = Vector2.ZERO
	visible = false


## 显示圆圈。
func show_circle(radius: float) -> void:
	if last_radius == radius:
		return
	last_radius = radius

	visible = true

	_create_scale_tween(radius)


## 隐藏圆圈。
func hide_circle() -> void:
	_create_scale_tween(0.0)

	await scale_tween.finished
	queue_free()


## 创建缩放缓动补间。
func _create_scale_tween(target_radius: float) -> void:
	var target_scale = target_radius / actual_radius * Vector2.ONE
	target_scale.y *= y_scale

	if scale_tween:
		scale_tween.kill()
		
	scale_tween = create_tween()
	scale_tween.set_ease(Tween.EASE_OUT)
	scale_tween.set_trans(Tween.TRANS_SINE)
	scale_tween.tween_property(self, "scale", target_scale, scale_tween_duration)
