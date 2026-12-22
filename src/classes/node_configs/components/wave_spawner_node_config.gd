@tool
extends NodeConfig
class_name WaveSpawnerComponentNodeConfig
## 波次生成器组件节点配置资源。
##
## [WaveSpawnerComponentNodeConfig] 用于存储 [WaveSpawnerComponent] 的可配置数据。


## 波次组。
@export var wave_group: WaveGroup = null:
	set(new_wave_group):
		wave_group = new_wave_group
		emit_changed()
## 波次间隔开始时播放的音频。
@export var wave_timer_start_audio: AudioGroup = null
## 波次间隔结束时播放的音频。
@export var wave_timer_finish_audio: AudioGroup = null
