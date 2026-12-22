@tool
extends BaseComponent
class_name OffsetComponent
## 偏移量组件。
##
## [OffsetComponent] 可以让实体的判断点的位置偏移指定的距离。


@export var config: OffsetComponentNodeConfig:
	set(new_config): 
		SignalUtils.reconnect_resource_changed(config, new_config, _on_config_changed)
		config = new_config
		update_configuration_warnings()
		queue_redraw()


func _draw() -> void:
	if DebugDrawManager.is_drawer_visible(DebugDrawer.Type.OFFSET):
		if config:
			if config.hit_offsets:
				config.hit_offsets.draw_offset_group(self)
			if config.aura_offsets:
				config.aura_offsets.draw_offset_group(self)
