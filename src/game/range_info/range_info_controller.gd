extends Control
class_name RangeInfoController
## 范围信息控制器。


@export_group("Reference")
## 技能范围信息场景。
@export var skill_range_info_scene: PackedScene
## 近战技能范围信息场景。
@export var melee_skill_range_info_scene: PackedScene
## 兵营集结范围信息场景。
@export var barrack_rally_range_info_scene: PackedScene

## 显示目标实体。
var show_target: Entity = null


func _ready() -> void:
	SelectManager.entity_selected.connect(_on_entity_selected)
	SelectManager.entity_deselected.connect(hide_range_info)


func _process(_delta: float) -> void:
	if not show_target:
		hide_range_info()
		return

	for info: BaseRangeInfo in get_children():
		if info.is_hidden:
			continue

		info.on_update()


## 显示范围信息。
func show_range_info() -> void:
	for info: BaseRangeInfo in get_children():
		info.queue_free()

	_create_skill_range_info(show_target)
	_create_melee_skill_range_info(show_target)
	_create_tower_range_info()
	_create_barrack_rally_range_info()


## 隐藏范围信息。
func hide_range_info() -> void:
	for info: BaseRangeInfo in get_children():
		info._hide()


# region 创建范围信息相关方法
## 创建范围信息。
func _create_range_info(range_info_scene: PackedScene, p_show_target: Entity) -> void:
	var range_info: BaseRangeInfo = range_info_scene.instantiate()
	range_info.show_target = p_show_target
	add_child(range_info)


## 创建技能范围信息。
func _create_skill_range_info(p_show_target: Entity) -> void:
	var skill_c: SkillComponent = p_show_target.get_node_or_null(StringConstants.SKILL_COMPONENT_NODE_PATH)
	if not skill_c:
		return

	for skill_index: int in skill_c.get_child_count():
		var skill := skill_c.get_child(skill_index) as SearchSkill
		if not skill:
			continue

		_create_range_info(skill_range_info_scene, p_show_target)

		return


## 创建近战技能范围信息。
func _create_melee_skill_range_info(p_show_target: Entity) -> void:
	var melee_c: MeleeComponent = p_show_target.get_node_or_null(StringConstants.MELEE_COMPONENT_NODE_PATH)
	if not melee_c:
		return

	_create_range_info(melee_skill_range_info_scene, p_show_target)


## 创建防御塔范围信息。
func _create_tower_range_info() -> void:
	var tower_c: TowerComponent = show_target.get_node_or_null(StringConstants.TOWER_COMPONENT_NODE_PATH)
	if not tower_c:
		return

	for sub_entity: Entity in tower_c.get_children():
		_create_skill_range_info(sub_entity)


## 创建兵营集结范围信息。
func _create_barrack_rally_range_info() -> void:
	var barrack_c: BarrackComponent = show_target.get_node_or_null(StringConstants.BARRACK_COMPONENT_NODE_PATH)
	if not barrack_c:
		return

	var barrack_record: BarrackRecord = show_target.get_node_or_null(StringConstants.BARRACK_RECORD_NODE_PATH)
	var soldier_ids: PackedInt32Array = barrack_record.soldier_ids
	if not soldier_ids:
		return

	var soldier: Entity = EntityManager.get_entity_by_id(soldier_ids[0])
	_create_melee_skill_range_info(soldier)
# endregion


func _on_entity_selected(entity: Entity) -> void:
	show_target = entity
	show_range_info()
