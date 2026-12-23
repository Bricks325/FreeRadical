extends BaseRangeInfo
## 兵营集结范围信息。


func on_update() -> void:
	var barrack_c: BarrackComponent = show_target.get_node_or_null(StringConstants.BARRACK_COMPONENT_NODE_PATH)
	if not barrack_c:
		hide_range_info()
		return

	min_range_circle.show_circle(barrack_c.config.rally_min_range)
	max_range_circle.show_circle(barrack_c.config.rally_max_range)

	global_position = show_target.global_position
