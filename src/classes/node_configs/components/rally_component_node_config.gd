@tool
extends NodeConfig
class_name RallyComponentNodeConfig
## 集结组件节点配置资源。
##
## [RallyComponentNodeConfig] 用于存储 [RallyComponent] 的可配置数据。


## 移动速度。
@export_custom(PROPERTY_HINT_NONE, "suffix: px/s") var speed: float = 100.0
## 是否可点击集结。
@export var can_select_rally: bool = true
## 移动时播放的动画。
@export var motion_animation: FacingAnimationSet = null
## 移动时播放的音频。
@export var motion_audio: AudioGroup = null
