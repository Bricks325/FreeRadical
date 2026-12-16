@tool
extends FacingAnimationSet
class_name AnyFacingAnimationSet
## 任意方向朝向动画集合。
##
## [AnyFacingAnimationSet] 任意方向使用一个动画名称。


## 任意方向的动画名。
@export var any: StringName


func get_animation_name_toward_point(_center: Vector2, _point: Vector2) -> FacingAnimationResult:
	var facing_animation_result := FacingAnimationResult.new()
	facing_animation_result.animation_name = any
	return facing_animation_result
