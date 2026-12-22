@tool
extends BaseComponent
class_name SpriteComponent
## 精灵组件。
##
## [SpriteComponent] 可以让实体显示 [Sprite] 节点。


@export var config: SpriteComponentNodeConfig:
	set(new_config):
		SignalUtils.reconnect_resource_changed(config, new_config, _on_config_changed)
		config = new_config
		update_configuration_warnings()
		queue_redraw()