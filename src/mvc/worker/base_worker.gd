@abstract
extends RefCounted
class_name BaseWorker
## 工作器基类。
##
## [BaseWorker] 是 MVC 中的工作器类，用于执行异步任务。


## 工作开始时发出。
signal started(total_items: int)
## 开始一个项目时发出。
signal item_started(item_name: String)
## 完成一个项目时发出。
signal item_finished
## 开始一个阶段时发出。
signal stage_started(total_progress: int)
## 完成一个阶段时发出。
signal stage_finished
## 阶段取得进展时发出。
signal stage_progressed
## 工作完成时发出。
signal finished

## 工作停止时发出。
signal stopped


## 模型引用。
var model: BaseModel

## 子工作器引用。
var _sub_worker: BaseSubWorker = null
## 是否有停止请求。
var _has_stop_requested: bool = false


func _init(p_model: BaseModel) -> void:
	model = p_model


## 运行工作器时调用的回调函数。
@abstract
func on_run() -> void


func run() -> void:
	on_run()
	
	if _has_stop_requested:
		return
	finish()


## 请求停止任务。
func request_stop() -> void:
	_has_stop_requested = true

	if _sub_worker:
		_sub_worker.request_stop(true)


## 尝试停止任务。
func try_stop() -> bool:
	if not _has_stop_requested:
		return false

	stopped.emit()
	return true


## 设置子工作器。
func set_sub_worker(sub_worker_class: GDScript) -> BaseSubWorker:
	_sub_worker = sub_worker_class.new(model)
	_sub_worker.stop_requested.connect(request_stop)
	_sub_worker.stage_progressed.connect(progress_stage)

	return _sub_worker


## 开始工作。
func start(total_items: int) -> void:
	started.emit(total_items)


## 开始一个项目。
func start_item(item_name: String) -> void:
	item_started.emit(item_name)


## 完成一个项目。[br][br]
## -> 是否工作器已停止。
func finish_item() -> bool:
	var is_stopped: bool = try_stop()
	item_finished.emit()
	return is_stopped


## 开始一个阶段。
func start_stage(total_stage_progress: int) -> void:
	stage_started.emit(total_stage_progress)


## 完成一个阶段。[br][br]
## -> 是否工作器已停止。
func finish_stage() -> bool:
	var is_stopped: bool = try_stop()
	stage_finished.emit()
	return is_stopped


## 进展阶段。[br][br]
## -> 是否工作器已停止。
func progress_stage() -> bool:
	var is_stopped: bool = try_stop()
	stage_progressed.emit()
	return is_stopped


## 完成工作。
func finish() -> void:
	finished.emit()
