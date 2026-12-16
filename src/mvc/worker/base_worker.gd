@abstract
extends RefCounted
class_name BaseWorker
## 工作器基类。
##
## [BaseWorker] 是 MVC 中的工作器类，用于执行异步任务。


## 模型引用。
var model: AtlasToolkitModel

## 子工作器引用。
var _sub_worker: BaseSubWorker = null
## 是否有停止请求。
var _has_stop_requested: bool = false


func _init(p_model: AtlasToolkitModel) -> void:
	model = p_model


## 执行任务。
@abstract
func run() -> void


## 请求停止任务。
func request_stop() -> void:
	_has_stop_requested = true

	if _sub_worker:
		_sub_worker.has_refresh_requested = true


## 尝试停止任务。
func try_stop() -> bool:
	if not _has_stop_requested:
		return false

	_has_stop_requested = false
	return true


## 设置子工作器。
func set_sub_worker(sub_worker_class: GDScript) -> BaseSubWorker:
	_sub_worker = sub_worker_class.new(model)
	return _sub_worker
