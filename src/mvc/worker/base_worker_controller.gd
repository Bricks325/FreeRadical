@abstract
extends BaseController
class_name BaseWorkerController
## 工作器控制器基类。
##
## [BaseWorkerController] 是 MVC 中的工作器控制器类，可以管理工作器 [BaseWorker]。


## 工作器线程。
var _thread: Thread = null
## 工作器。
var _worker: BaseWorker = null


## 运行工作器。
func run_worker(worker_class: GDScript) -> void:
	_thread = Thread.new()
	_worker = worker_class.new(model)
	_worker.finished.connect(_clear, CONNECT_DEFERRED)
	_worker.stopped.connect(_clear, CONNECT_DEFERRED)
	_thread.start(_worker.run)


func _exit_tree() -> void:
	_clear()


func _clear() -> void:
	if _worker:
		_worker.request_stop()
		_worker = null
	if _thread:
		_thread.wait_to_finish()
		_thread = null
