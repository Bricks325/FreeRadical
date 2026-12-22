@tool
extends ImageTexture
class_name RingTexture
## 圆环纹理类。
##
## [RingTexture] 用于程序化生成圆环纹理，支持边框与径向渐变。


## 纹理宽度。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var width: int = 64:
	set(new_width):
		width = maxi(new_width, 1)
		refresh()
## 纹理高度。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var height: int = 64:
	set(new_height):
		height = maxi(new_height, 1)
		refresh()

@export_group("Border")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var border_enabled: bool = false:
	set(new_border_enabled):
		border_enabled = new_border_enabled
		refresh()
## 边框颜色。
@export var border_color := Color(0.271, 0.631, 0.043):
	set(new_border_color):
		border_color = new_border_color
		refresh()
## 边框外径（像素）。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var border_outer_radius: float = 32.0:
	set(new_border_outer_radius):
		border_outer_radius = maxf(new_border_outer_radius, 0.0)
		refresh()
## 边框内径（像素）。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var border_inner_radius: float = 31.0:
	set(new_border_inner_radius):
		border_inner_radius = maxf(new_border_inner_radius, 0.0)
		refresh()
## 是否启用抗锯齿。
@export var antialiasing: bool = true:
	set(new_antialiasing):
		antialiasing = new_antialiasing
		refresh()

@export_group("Gradient")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var gradient_enabled: bool = false:
	set(new_gradient_enabled):
		gradient_enabled = new_gradient_enabled
		refresh()
## 渐变颜色。
@export var gradient_color := Color(0.427, 1.0, 0.071):
	set(new_gradient_color):
		gradient_color = new_gradient_color
		refresh()
## 渐变外径（像素）。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var gradient_outer_radius: float = 35.0:
	set(new_gradient_outer_radius):
		gradient_outer_radius = maxf(new_gradient_outer_radius, 0.0)
		refresh()
## 渐变内径（像素）。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var gradient_inner_radius: float = 23.0:
	set(new_gradient_inner_radius):
		gradient_inner_radius = maxf(new_gradient_inner_radius, 0.0)
		refresh()


func _init() -> void:
	refresh()


## 刷新圆环纹理。
func refresh() -> void:
	var ring_image := generate_ring_image()

	if get_width() != ring_image.get_width() or get_height() != ring_image.get_height():
		set_image(ring_image)
		return

	update(ring_image)


# ## 生成圆环纹理。
# func generate_ring_image() -> Image:
# 	var ring_image := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)

# 	var center := Vector2(float(width) / 2.0, float(height) / 2.0)
# 	var gradient_span: float = gradient_outer_radius - gradient_inner_radius
# 	var inv_gradient_span: float = 1.0 / gradient_span

# 	for y: int in height:
# 		var offset_y: float = y + 0.5 - center.y

# 		for x: int in width:
# 			var offset_x: float = x + 0.5 - center.x
# 			var dist: float = sqrt(offset_x * offset_x + offset_y * offset_y)

# 			# var outer_coverage: float = 0.0
# 			# var inner_coverage: float = 0.0
# 			# if border_enabled:
# 			# 	# 像素在半径方向上的过渡宽度，用于把有向距离转换成抗锯齿覆盖率。
# 			# 	var edge_scale: float = dist / (absf(offset_x) + absf(offset_y))

# 			# 	if border_outer_radius > 0.0:
# 			# 		outer_coverage = clampf(0.5 + (border_outer_radius - dist) * edge_scale, 0.0, 1.0)

# 			# 	if border_inner_radius > 0.0:
# 			# 		inner_coverage = clampf(0.5 + (border_inner_radius - dist) * edge_scale, 0.0, 1.0)
			
# 			# var border_coverage := clampf(outer_coverage - inner_coverage, 0.0, 1.0)

# 			# var gradient_t := 0.0
# 			# if gradient_span > 0.0:
# 			# 	gradient_t = clampf((dist - gradient_inner_radius) * inv_gradient_span, 0.0, 1.0)
# 			# 	gradient_t = gradient_t * gradient_t * (3.0 - 2.0 * gradient_t)

# 			# # 渐变受边框外径裁剪，边框叠加在渐变之上。
# 			# var gradient_alpha := gradient_t * gradient_t * outer_coverage * gradient_color.a
# 			# var border_alpha := border_coverage * border_color.a

# 			# var alpha := border_alpha + gradient_alpha * (1.0 - border_alpha)
# 			# if alpha <= 0.0:
# 			# 	continue

# 			# var gradient_weight := gradient_alpha * (1.0 - border_alpha)
# 			# var color := Color(
# 			# 		(border_color.r * border_alpha + gradient_color.r * gradient_weight) / alpha,
# 			# 		(border_color.g * border_alpha + gradient_color.g * gradient_weight) / alpha,
# 			# 		(border_color.b * border_alpha + gradient_color.b * gradient_weight) / alpha,
# 			# 		alpha
# 			# )
# 			ring_image.set_pixel(x, y, color)

# 	return ring_image



## 生成圆环纹理。
func generate_ring_image() -> Image:
	var ring_image := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)

	var center := Vector2(float(width) / 2.0, float(height) / 2.0)

	for y: int in height:
		for x: int in width:
			var dy: float = y - center.y + 0.5
			var dx: float = x - center.x + 0.5
			var dist: float = sqrt(dx * dx + dy * dy)

			var in_border: bool = false
			if border_enabled:
				if dist <= border_outer_radius and dist >= border_inner_radius:
					in_border = true

			var alpha: float = 1.0 if in_border else 0.0
			if gradient_enabled and not in_border:
				alpha = gradient
			var color := Color(0.0, 0.0, 0.0, 0.0)
			if in_border:
				color = Color(
					border_color.r, 
					border_color.g, 
					border_color.b, 
					alpha * border_color.a
				)
			elif gradient_enabled:
				color = Color(
					gradient_color.r, 
					gradient_color.g, 
					gradient_color.b, 
					alpha * gradient_color.a
				)
			ring_image.set_pixel(x, y, color)

	return ring_image
