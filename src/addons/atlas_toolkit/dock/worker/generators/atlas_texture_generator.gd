@tool
extends BaseAtlasToolkitGenerator
class_name AtlasToolkitAtlasTextureGenerator
## [AtlasTexture] 生成器。


func run(atlas_textures_sprites: Array[AtlasToolkitSprite]) -> Dictionary[String, AtlasTexture]:
	var atlas_textures_dict: Dictionary[String, AtlasTexture] = {}
	for sprite: AtlasToolkitSprite in atlas_textures_sprites:
		var texture: AtlasTexture = sprite.texture
		atlas_textures_dict[sprite.relative_path] = texture
		if progress_stage():
			break

	return atlas_textures_dict
