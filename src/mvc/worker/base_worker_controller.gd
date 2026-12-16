@abstract
extends BaseController
class_name BaseWorkerController
## 工作器控制器基类。
##
## [BaseWorkerController] 是 MVC 中的工作器控制器类，可以管理工作器 [BaseWorker]。


var _thread: Thread = null
## 工作器线程。


func run_worker(worker_class: GDScript) -> void:
	var worker: BaseWorker = worker_class.new(model)
	_thread = Thread.new()
	_thread.start(worker.run)


func _exit_tree():
	_thread.wait_to_finish()