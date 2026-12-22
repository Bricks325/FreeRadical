@tool
extends BaseComponent
class_name SpawnerComponent
## 生成器组件。
##
## [SpawnerComponent] 可以让实体生成其他实体。


@export var config: SpawnerComponentNodeConfig:
	set(new_config):
		SignalUtils.reconnect_resource_changed(config, new_config, _on_config_changed)
		config = new_config
		update_configuration_warnings()
		queue_redraw()
