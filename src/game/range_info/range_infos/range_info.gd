extends Control
class_name BaseRangeInfo
## 范围信息基类。


@export_group("Reference")
## 最小范围圆。
@export var min_range_circle: RangeCircle
## 最大范围圆。
@export var max_range_circle: RangeCircle

## 显示目标实体。
var show_target: Entity = null
## 是否已隐藏。
var is_hidden: bool = false


func _ready() -> void:
	on_update()


## 范围信息更新时调用的回调方法。
func on_update() -> void: pass


## 显示范围信息。
func show_range_info() -> void:
	is_hidden = false


## 隐藏范围信息。
func hide_range_info() -> void:
	is_hidden = true

	for circle: RangeCircle in get_children():
		circle.hide_circle()
