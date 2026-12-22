@tool
extends NodeConfig
class_name SelectComponentNodeConfig
## 选择组件节点配置资源。
##
## [SelectComponentNodeConfig] 用于存储 [SelectComponent] 的可配置数据。


## 选择矩形大小。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var select_rect := Rect2(-16, -16, 32, 32):
	set(new_select_rect):
		select_rect = new_select_rect
		emit_changed()
## 是否可以选择。
@export var can_select: bool = true:
	set(new_can_select):
		can_select = new_can_select
		emit_changed()

## 信息栏类型。
@export var info_bar_type: SelectComponent.InfoBarType = SelectComponent.InfoBarType.NONE

@export_group("Select Menu")
## 是否启用选择菜单。
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var select_menu_enabled: bool = false
## 选择菜单偏移。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var select_menu_offset := Vector2.ZERO:
	set(new_select_menu_offset):
		select_menu_offset = new_select_menu_offset
		emit_changed()
