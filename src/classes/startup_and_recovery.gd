extends Resource
class_name StartupAndRecovery
## 前摇和后摇资源。
##
## [StartupAndRecovery] 用于存储前摇和后摇的动画和音效。


## 前摇时播放的动画。
@export var startup_animation: FacingAnimationSet
## 前摇时播放的音频。
@export var startup_audio: AudioGroup = null
## 后摇时播放的动画。
@export var recovery_animation: FacingAnimationSet
## 后摇时播放的音频。
@export var recovery_audio: AudioGroup = null


## 进行前摇。[br][br]
## -> 是否被中断。
func do_startup(entity: Entity, animated_sprite_c: AnimatedSpriteComponent) -> bool:
	if startup_audio:
		AudioManager.play_audio(startup_audio)
	animated_sprite_c.play_animation(entity, startup_animation)
	return await animated_sprite_c.y_wait_animation(entity, startup_animation)


## 进行后摇。[br][br]
## -> 是否被中断。
func do_recovery(entity: Entity, animated_sprite_c: AnimatedSpriteComponent) -> bool:
	if recovery_audio:
		AudioManager.play_audio(recovery_audio)
	animated_sprite_c.play_animation(entity, recovery_animation)
	return await animated_sprite_c.y_wait_animation(entity, recovery_animation)
