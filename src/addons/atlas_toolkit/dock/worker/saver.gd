@tool
extends BaseSubWorker
class_name AtlasToolkitSaver
## 保存器。


func run(resources: Dictionary) -> void:
	var save_tasks: Array[SaveTask] = []
	for relative_path: String in resources.keys():
		var resource: Resource = resources[relative_path]
		save_tasks.append(SaveTask.new(resource, relative_path))
		if try_stop():
			return
	
	for _result in ThreadUtils.parallel_map(_save_resource, save_tasks):
		if progress_stage():
			break


## 保存资源。
func _save_resource(save_task: SaveTask) -> Variant:
	var output_file: String = "%s/%s.tres" % [model.output_dir, save_task.relative_path]
	DirAccess.make_dir_recursive_absolute(output_file.get_base_dir())
	var error: int = ResourceSaver.save(save_task.resource, output_file)
	if error:
		Log.error("保存资源失败: path=%s error=%s" % [output_file, error_string(error)])
		return null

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
