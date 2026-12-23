extends BaseRangeInfo
## 近战技能范围信息。


func on_update() -> void:
	var melee_c: MeleeComponent = show_target.get_node_or_null(StringConstants.MELEE_COMPONENT_NODE_PATH)
	if not melee_c:
		hide_range_info()
		return

	var rally_c: RallyComponent = show_target.get_node_or_null(StringConstants.RALLY_COMPONENT_NODE_PATH)
	if rally_c:
		global_position = rally_c.rally_center_global_position
	else:
		global_position = show_target.global_position

	var searcher: Searcher = melee_c.config.searcher
	min_range_circle.show_circle(searcher.min_radius)
	max_range_circle.show_circle(searcher.max_radius)
