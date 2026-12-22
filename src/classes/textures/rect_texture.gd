@tool
extends ImageTexture
class_name RectTexture
## 矩形纹理类。
##
## [RectTexture] 用于程序化生成矩形纹理，支持填充颜色、边框和圆角。


## 矩形纹理宽度。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var width: int = 64:
	set(new_width):
		width = maxi(new_width, 1)
		refresh()
## 矩形纹理高度。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var height: int = 64:
	set(new_height):
		height = maxi(new_height, 1)
		refresh()
## 矩形纹理填充颜色。
@export var fill_color := Color.WHITE:
	set(new_fill_color):
		fill_color = new_fill_color
		refresh()

@export_group("Border")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var border_enabled: bool = false
## 边框宽度（像素）。0 表示无边框，边框绘制在矩形内部。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var border_width: int = 0:
	set(new_border_width):
		border_width = maxi(new_border_width, 0)
		refresh()
## 边框颜色。
@export var border_color := Color.BLACK:
	set(new_border_color):
		border_color = new_border_color
		refresh()
## 圆角半径（像素）。0 表示直角，超过短边一半时按短边一半处理。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var corner_radius: int = 0:
	set(new_corner_radius):
		corner_radius = maxi(new_corner_radius, 0)
		refresh()


func _init() -> void:
	refresh()


## 刷新矩形纹理。
func refresh() -> void:
	var rect_image: Image = generate_rect_image()

	if get_width() != rect_image.get_width() or get_height() != rect_image.get_height():
		set_image(rect_image)
		return

	update(rect_image)


## 生成矩形图像。
func generate_rect_image() -> Image:
	var rect_image := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)

	if corner_radius > 0:
		_generate_rounded_image(rect_image)
	else:
		_generate_square_image(rect_image)

	return rect_image


## 生成直角矩形图像。
func _generate_square_image(rect_image: Image) -> void:
	if border_enabled:
		rect_image.fill(border_color)

	var inner_rect := Rect2i(
			border_width,
			border_width,
			width - border_width * 2,
			height - border_width * 2
	)
	rect_image.fill_rect(inner_rect, fill_color)


## 生成圆角矩形图像，使用圆角矩形有向距离场（SDF）计算抗锯齿覆盖率。
func _generate_rounded_image(rect_image: Image) -> void:
	var half := Vector2(width, height) * 0.5
	var radius := clampf(float(corner_radius), 0.0, minf(half.x, half.y))
	var border := float(border_width)

	# 内部（填充区）是外轮廓等距内缩 border 后的圆角矩形。
	var inner_half := Vector2(maxf(half.x - border, 0.0), maxf(half.y - border, 0.0))
	var inner_radius := maxf(radius - border, 0.0)
	var outer_arc_center := half - Vector2(radius, radius)
	var inner_arc_center := inner_half - Vector2(inner_radius, inner_radius)
	# 边框宽度达到短边一半时填充区退化为没有面积，直接视为不存在。
	var has_inner := inner_half.x > 0.0 and inner_half.y > 0.0

	for y: int in height:
		var py := float(y) + 0.5 - half.y
		var outer_qy := absf(py) - outer_arc_center.y
		var inner_qy := absf(py) - inner_arc_center.y
		var outer_qy_positive := maxf(outer_qy, 0.0)
		var inner_qy_positive := maxf(inner_qy, 0.0)

		for x: int in width:
			var px := float(x) + 0.5 - half.x

			# 外轮廓距离与抗锯齿覆盖率（像素中心在边界上时覆盖率为 0.5）。
			var outer_qx := absf(px) - outer_arc_center.x
			var outer_distance := (
					minf(maxf(outer_qx, outer_qy), 0.0)
					+ Vector2(maxf(outer_qx, 0.0), outer_qy_positive).length()
					- radius
			)
			var outer_alpha := clampf(0.5 - outer_distance, 0.0, 1.0)
			if outer_alpha <= 0.0:
				continue

			# 内部轮廓距离与覆盖率。
			var inner_alpha := 0.0
			if has_inner:
				var inner_qx := absf(px) - inner_arc_center.x
				var inner_distance := (
						minf(maxf(inner_qx, inner_qy), 0.0)
						+ Vector2(maxf(inner_qx, 0.0), inner_qy_positive).length()
						- inner_radius
				)
				inner_alpha = clampf(0.5 - inner_distance, 0.0, 1.0)

			# 用覆盖率在填充色与边框色之间做加权混合，同时保留颜色自身的透明度。
			var fill_alpha := inner_alpha * fill_color.a
			var border_alpha := maxf(outer_alpha - inner_alpha, 0.0) * border_color.a
			var total_alpha := fill_alpha + border_alpha
			if total_alpha <= 0.0:
				continue

			rect_image.set_pixel(
					x,
					y,
					Color(
							(fill_color.r * fill_alpha + border_color.r * border_alpha) / total_alpha,
							(fill_color.g * fill_alpha + border_color.g * border_alpha) / total_alpha,
							(fill_color.b * fill_alpha + border_color.b * border_alpha) / total_alpha,
							total_alpha
					)
			)
