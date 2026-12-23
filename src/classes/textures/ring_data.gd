@tool
extends Resource
class_name RingData
## 圆环数据。
##
## 用于 [RingTexture] 的圆环数组，描述单个圆环的内径、外径、位置、颜色和渐变。


## 圆环渐变模式。
enum GradientMode {
	## 沿半径方向，从内径渐变到外径。
	RADIAL,
	## 沿圆周方向，从顶部开始顺时针渐变。
	ANGULAR,
}


## 内径（像素）。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var inner_radius: int = 32:
	set(new_inner_radius):
		new_inner_radius = maxi(new_inner_radius, 0)
		inner_radius = new_inner_radius
		emit_changed()
## 外径（像素）。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var outer_radius: int = 32:
	set(new_outer_radius):
		new_outer_radius = maxi(new_outer_radius, 0)
		outer_radius = new_outer_radius
		emit_changed()
## 相对纹理中心的偏移（像素）。正值向右、向下移动。
@export var offset: Vector2 = Vector2.ZERO:
	set(new_offset):
		offset = new_offset
		emit_changed()
## 圆环颜色。
@export var color := Color.WHITE:
	set(new_color):
		color = new_color
		emit_changed()

@export_group("Gradient")
## 是否启用渐变。启用后使用 [member gradient]，忽略 [member color]。
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var gradient_enabled: bool = false:
	set(new_gradient_enabled):
		gradient_enabled = new_gradient_enabled
		emit_changed()
		notify_property_list_changed()
## 圆环渐变。
@export var gradient: Gradient = null:
	set(new_gradient):
		SignalUtils.reconnect_changed(gradient, new_gradient, emit_changed)
		gradient = new_gradient
		emit_changed()
## 圆环渐变模式。
@export var gradient_mode: GradientMode = GradientMode.RADIAL:
	set(new_gradient_mode):
		gradient_mode = new_gradient_mode
		emit_changed()


func _validate_property(property: Dictionary):
	if property.name == "color" and gradient_enabled:
		property.usage = PROPERTY_USAGE_NONE
