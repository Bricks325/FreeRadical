@abstract
extends RefCounted
class_name BaseSubWorker
## 子工作器基类。
##
## [BaseSubWorker] 是用于 [BaseWorker] 中的子工作器类，用于执行子任务。


## 子工作器阶段取得进展时发出。
signal stage_progressed
## 子工作器请求停止时发出。
signal stop_requested


var model: BaseModel
## 模型引用。
var has_stop_requested: bool = false
## 是否有停止请求。


func _init(p_model: BaseModel) -> void:
	model = p_model


## 进展阶段进度。[br][br]
## -> 是否工作器已停止。
func progress_stage() -> bool:
	var is_stopped: bool = try_stop()
	stage_progressed.emit()
	return is_stopped


## 尝试停止子工作器。
func try_stop() -> bool:
	if not has_stop_requested:
		return false

	return true


## 请求停止子工作器。
func request_stop(no_signal: bool = false) -> void:
	has_stop_requested = true

	if no_signal:
		return

	stop_requested.emit()
