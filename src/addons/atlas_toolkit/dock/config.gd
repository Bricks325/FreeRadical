@tool
extends Resource
class_name AtlasToolkitConfig
## 图集工具箱配置。


## 目标目录。
@export var target_dir: String = ""
## 选中的图集数据文件索引集合。
@export var selected_atlas_data_indexes: Dictionary[int, bool] = {}

## 输出目录。
@export var output_dir: String = ""

## 生成 [AtlasTexture]。
@export var generate_atlas_texture: bool = true
## 生成 [SpriteFrames]。
@export var generate_sprite_frames: bool = true
