@tool
extends BaseComponent
class_name ExperienceComponent
## 经验组件。
##
## [ExperienceComponent] 可以让实体拥有经验，实体获得一定经验后等级会提升。
## @deprecated
## @deprecated: 未实现。


@export var config: ExperienceComponentNodeConfig:
	set(new_config):
		SignalUtils.reconnect_resource_changed(config, new_config, _on_config_changed)
		config = new_config
		update_configuration_warnings()
		queue_redraw()
