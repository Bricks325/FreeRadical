@tool
@abstract
extends ImageTexture
class_name ProceduralTexture
## 程序化纹理基类。
##
## [ProceduralTexture] 用于程序化生成纹理。


## 是否有刷新纹理请求。
var _has_refresh_request: bool = false


func _init() -> void:
	refresh()

	
func _validate_property(property: Dictionary) -> void:
	if property.name == "image":
		property.usage &= ~PROPERTY_USAGE_STORAGE


@abstract
## 刷新纹理时调用的回调函数。
func on_refresh() -> void


## 请求刷新纹理。
func request_refresh() -> void:
	if _has_refresh_request:
		return

	_has_refresh_request = true
	call_deferred("refresh")


## 刷新纹理。
func refresh() -> void:
	_has_refresh_request = false
	on_refresh()


## 应用图像到纹理。
func apply_image(p_image: Image) -> void:
	set_block_signals(true)

	if get_width() != p_image.get_width() or get_height() != p_image.get_height():
		set_image(p_image)
	else:
		update(p_image)

	set_block_signals(false)
	emit_changed()
