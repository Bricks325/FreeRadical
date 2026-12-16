@tool
extends Resource
class_name AtlasToolkitSpriteFramesDataAnimationData
## [SpriteFrames] 动画数据。


## 动画帧率。
@export var fps: float
## 是否循环播放。
@export var loop_mode: SpriteFrames.LoopMode
## 动画帧列表。
@export var frames: Array[AtlasTexture] = []
