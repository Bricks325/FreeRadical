@tool
extends BaseSubWorker
class_name AtlasToolkitSaver
## 保存器。


func run(resources: Dictionary[String, Resource]) -> void:
	var save_tasks: Array[SaveTask] = []
	for relative_path in resources.keys():
		var resource: Resource = resources[relative_path]
		save_tasks.append(SaveTask.new(resource, relative_path))
	
	for _result in ThreadUtils.parallel_map(_save_resource, save_tasks):
		if try_stop():
			break


## 保存资源。
func _save_resource(save_task: SaveTask) -> Variant:
	var output_file: String = "%s/%s.tres" % [model.output_dir, save_task.relative_path]
	DirAccess.make_dir_recursive_absolute(output_file)
	ResourceSaver.save(save_task.resource, output_file)
	Log.debug("保存资源: %s" % output_file)
	return null


## 保存任务。
class SaveTask:
	## 保存的资源。
	var resource: Resource
	## 保存的资源的相对路径。
	var relative_path: String

	func _init(p_resource: Resource, p_relative_path: String):
		resource = p_resource
		relative_path = p_relative_path