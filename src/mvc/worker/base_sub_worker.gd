@abstract
extends RefCounted
class_name BaseSubWorker
## 子工作器基类。
##
## [BaseSubWorker] 是用于 [BaseWorker] 中的子工作器类，用于执行子任务。



var model: AtlasToolkitModel
## 模型引用。
var has_stop_requested: bool = false
## 是否有停止请求。


func _init(p_model: AtlasToolkitModel) -> void:
	model = p_model


## 尝试停止子任务。
func try_stop() -> bool:
	if not has_stop_requested:
		return false

	has_stop_requested = false
	return true