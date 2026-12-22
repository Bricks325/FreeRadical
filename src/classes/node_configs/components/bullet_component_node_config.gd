@tool
extends NodeConfig
class_name BulletComponentNodeConfig
## 子弹组件节点配置资源。
##
## [BulletComponentNodeConfig] 用于存储 [BulletComponent] 的可配置数据。


## 飞行轨迹资源。
@export var trajectory: BulletTrajectory = null
## 飞行时播放的动画。
@export var flight_animation: FacingAnimationSet = null
## 影响资源。
@export var influence: Influence = null:
	set(new_influence):
		SignalUtils.reconnect_resource_changed(influence, new_influence, emit_changed)
		influence = new_influence
		emit_changed()

@export_group("Rotation")
## 子弹旋转速度。
@export_range(-1440.0, 1440.0, 1.0, "radians_as_degrees", "or_less", "or_greater", "suffix: °/s") var rotation_speed: float = 0.0
## 是否启用看向目标点，启用后会忽略 [member rotation_speed]。
@export var facing_enabled: bool = true:
	set(new_facing_enabled):
		facing_enabled = new_facing_enabled
		notify_property_list_changed()

@export_group("Hit")
## 是否可以到达目标位置。
@export var can_arrived: bool = true
## 击中目标的阈值。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var hit_distance: float = 30.0
## 击中目标的前后摇资源。
@export var hit_action_timing: ActionTiming = null
## 击中目标后是否移除子弹实体。
@export var hit_remove: bool = true
## 击中目标时创建的实体场景路径列表。
@export_file("*.tscn") var hit_payloads: PackedStringArray

@export_group("Miss")
## 未击中目标的前后摇资源。
@export var miss_action_timing: ActionTiming = null
## 未击中目标时是否移除子弹实体。
@export var miss_remove: bool = true
## 未击中目标时是否也造成影响。
@export var miss_influence_enabled: bool = true
## 未击中目标时创建的实体场景路径列表。
@export_file("*.tscn") var miss_payloads: PackedStringArray


func _init() -> void:
	super()

	SignalUtils.try_connect_resource_changed(flight_animation, emit_changed)
	SignalUtils.try_connect_resource_changed(influence, emit_changed)


func _validate_property(property: Dictionary):
	if property.name == "left" and rotation_speed:
		property.usage = PROPERTY_USAGE_NONE