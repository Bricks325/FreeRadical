@tool
extends FacingAnimationSet
class_name VerticalFacingAnimationSet
## 垂直双方向朝向动画集合。
##
## [VerticalFacingAnimationSet] 上下每 180 度使用一个动画名称。


## 上方向的动画名。
@export var up: StringName = &""
## 下方向的动画名。
@export var down: StringName = &""
## 是否启用朝向左方向时镜像。
@export var flip_on_left: bool = false


func get_animation_name_toward_point(center: Vector2, point: Vector2) -> FacingAnimationResult:
	var facing_animation_result := FacingAnimationResult.new()
	var animation_name: StringName = &""
	var direction: Enums.Direction = MathUtils.get_quadrant_direction(center, point)

	if flip_on_left and direction & Enums.Direction.LEFT:
		facing_animation_result.flip_h = true

	match direction:
		Enums.Direction.LEFT_UP, Enums.Direction.RIGHT_UP:
			animation_name = up
		Enums.Direction.LEFT_DOWN, Enums.Direction.RIGHT_DOWN:
			animation_name = down

	facing_animation_result.animation_name = animation_name
	facing_animation_result.direction = direction

	return facing_animation_result
