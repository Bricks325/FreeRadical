@abstract
extends Object
class_name ThreadUtils
## 线程工具类。
##
## [ThreadUtils] 提供了线程相关的工具函数。


## 并行映射函数。[br][br]
## [method ThreadUtils.parallel_map] 用于在线程池中并行执行回调函数，见 [method WorkerThreadPool.add_group_task]。[br][br]
## [param callback]: 回调函数，用于在线程池中并行执行。[br]
## [param input_array]: 输入数组，用于并行执行回调函数。[br][br]
## -> 输出数组，用于存储并行执行回调函数的结果。
static func parallel_map(callback: Callable, input_array: Array) -> Array:
	var output: Array = []
	output.resize(input_array.size())

	var task_id = WorkerThreadPool.add_group_task(
		func(index): output[index] = callback.call(input_array[index]),
		input_array.size()
	)
	WorkerThreadPool.wait_for_group_task_completion(task_id)

	return output
