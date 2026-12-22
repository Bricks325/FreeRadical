@tool
extends BaseComponent
class_name FXComponent
## 特效组件。
##
## [FXComponent] 可以让实体显示特效。


@export var config: FXComponentNodeConfig:
	set(new_config):
		SignalUtils.reconnect_resource_changed(config, new_config, _on_config_changed)
		config = new_config
		update_configuration_warnings()
		queue_redraw()
