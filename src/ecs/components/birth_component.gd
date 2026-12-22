@tool
extends BaseComponent
class_name BirthComponent
## 出生组件。
##
## [BirthComponent] 可以在实体出生时执行一些操作。


@export var config: BirthComponentNodeConfig:
	set(new_config): 
		SignalUtils.reconnect_resource_changed(config, new_config, _on_config_changed)
		config = new_config
		update_configuration_warnings()
		queue_redraw()
