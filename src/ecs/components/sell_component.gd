@tool
extends BaseComponent
class_name SellComponent
## 出售组件。
##
## [SellComponent] 可以让实体被出售。


## 出售生成的实体类型枚举。
enum CreatedEntityType {
	## 出售生成的实体类型：塔位。
	TOWER_HOLDER
}


@export var config: SellComponentNodeConfig:
	set(new_config): 
		SignalUtils.reconnect_resource_changed(config, new_config, _on_config_changed)
		config = new_config
		update_configuration_warnings()
		queue_redraw()

## 出售状态。
var is_selling: bool = false


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = super()

	for warning in PriceRecord.get_not_found_configuration_warnings(parent):
		warnings.append(warning)

	return warnings
