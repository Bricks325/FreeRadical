extends BaseRangeInfo
## 技能范围信息。


func on_update() -> void:
	var skill_c: SkillComponent = show_target.get_node_or_null(StringConstants.SKILL_COMPONENT_NODE_PATH)
	if skill_c:
		for skill: BaseSkill in skill_c.get_children():
			skill = skill as SearchSkill
			if not skill:
				continue

			var searcher: Searcher = skill.config.searcher

			min_range_circle.show_circle(searcher.min_radius)
			max_range_circle.show_circle(searcher.max_radius)

			global_position = skill.get_search_global_position(show_target)
			return

	hide_range_info()
