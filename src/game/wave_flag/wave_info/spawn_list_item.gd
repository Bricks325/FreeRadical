extends HBoxContainer
class_name SpawnListItem


@export_group("Reference")
@export var spawn_entity_label: Label
@export var spawn_count_label: Label

var spawn_entity_text: String = "":
	set(new_spawn_entity_text):
		spawn_entity_text = new_spawn_entity_text
		spawn_entity_label.text = new_spawn_entity_text
var spawn_count_text: String = "":
	set(new_count_text):
		spawn_count_text = new_count_text
		spawn_count_label.text = new_count_text
