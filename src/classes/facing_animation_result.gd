extends RefCounted
class_name FacingAnimationResult
## 朝向动画结果。
## 
## [FacingAnimationResult] 用于存储动画相关的数据。


## 动画方向。
var direction: Enums.Direction = Enums.Direction.DOWN
## 是否水平翻转。
var flip_h: bool = false
## 动画名称。
var animation_name: StringName = &""
