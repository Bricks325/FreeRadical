@tool
extends AtlasToolkitGenerator
class_name AtlasToolkitAtlasTextureGenerator
## [AtlasTexture] 生成器。


func run(sprites: Array[AtlasToolkitSprite]) -> Dictionary[String, AtlasTexture]:
	var atlas_textures_dict: Dictionary[String, AtlasTexture] = {}
	for sprite in sprites:
		if try_stop():
			break

		if not sprite.relative_path.begins_with("atlas_textures"):
			continue

		var texture: AtlasTexture = sprite.texture
		atlas_textures_dict[sprite.relative_path] = texture

	return atlas_textures_dict
