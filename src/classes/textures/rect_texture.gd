@tool
extends ProceduralTexture
class_name RectTexture
## 矩形纹理类。
##
## [RectTexture] 用于程序化生成矩形纹理，支持填充颜色/渐变、边框/渐变、圆角和抗锯齿。


## 渐变方向。
enum GradientDirection {
	## 从左到右。
	LEFT_TO_RIGHT,
	## 从上到下。
	TOP_TO_BOTTOM,
	## 从左上到右下。
	TOP_LEFT_TO_BOTTOM_RIGHT,
	## 从左下到右上。
	BOTTOM_LEFT_TO_TOP_RIGHT,
	## 从中心向四周边缘（椭圆/径向渐变）。
	CENTER_TO_EDGES,
	## 从中心向四周边缘（矩形等距渐变）。
	CENTER_TO_EDGES_RECT,
}


# region 属性
## 矩形纹理宽度。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var width: int = 64:
	set(new_width):
		width = maxi(new_width, 1)
		request_refresh()
## 矩形纹理高度。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var height: int = 64:
	set(new_height):
		height = maxi(new_height, 1)
		request_refresh()
## 圆角半径（像素）。0 表示直角，超过短边一半时按短边一半处理。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var corner_radius: int = 0:
	set(new_corner_radius):
		corner_radius = maxi(new_corner_radius, 0)
		request_refresh()

@export_group("Border")
## 是否显示边框。关闭后即使 [member border_width] 大于 0 也不绘制边框。
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var border_enabled: bool = false:
	set(new_border_enabled):
		border_enabled = new_border_enabled
		request_refresh()
		notify_property_list_changed()
## 边框颜色。
@export var border_color := Color.BLACK:
	set(new_border_color):
		border_color = new_border_color
		request_refresh()
## 边框宽度（像素）。边框绘制在矩形内部。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var border_width: int = 1:
	set(new_border_width):
		border_width = maxi(new_border_width, 1)
		request_refresh()
## 是否启用抗锯齿。关闭后圆角边缘为硬边。
@export var antialiasing_enabled: bool = true:
	set(new_antialiasing_enabled):
		antialiasing_enabled = new_antialiasing_enabled
		request_refresh()

@export_subgroup("Gradient")
## 是否启用边框渐变。启用后使用 [member border_gradient]，忽略 [member border_color]。
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var border_gradient_enabled: bool = false:
	set(new_border_gradient_enabled):
		border_gradient_enabled = new_border_gradient_enabled
		request_refresh()
		notify_property_list_changed()
## 边框渐变。
@export var border_gradient: Gradient = null:
	set(new_border_gradient):
		SignalUtils.reconnect_changed(border_gradient, new_border_gradient, request_refresh)
		border_gradient = new_border_gradient
		request_refresh()
## 边框渐变方向。
@export var border_gradient_direction: GradientDirection = GradientDirection.TOP_TO_BOTTOM:
	set(new_border_gradient_direction):
		border_gradient_direction = new_border_gradient_direction
		request_refresh()


@export_group("Fill")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var fill_enabled: bool = true:
	set(new_fill_enabled):
		fill_enabled = new_fill_enabled
		request_refresh()
## 矩形纹理填充颜色。
@export var fill_color := Color.WHITE:
	set(new_fill_color):
		fill_color = new_fill_color
		request_refresh()

@export_subgroup("Gradient")
## 是否启用填充渐变。启用后使用 [member fill_gradient]，忽略 [member fill_color]。
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var fill_gradient_enabled: bool = false:
	set(new_fill_gradient_enabled):
		fill_gradient_enabled = new_fill_gradient_enabled
		request_refresh()
## 填充渐变。
@export var fill_gradient: Gradient = null:
	set(new_fill_gradient):
		SignalUtils.reconnect_changed(fill_gradient, new_fill_gradient, request_refresh)
		fill_gradient = new_fill_gradient
		request_refresh()
## 填充渐变方向。
@export var fill_gradient_direction: GradientDirection = GradientDirection.TOP_TO_BOTTOM:
	set(new_fill_gradient_direction):
		fill_gradient_direction = new_fill_gradient_direction
		request_refresh()
#endregion


func _init() -> void:
	refresh()


func _validate_property(property: Dictionary):
	if property.name == "border_color" and border_gradient_enabled:
		property.usage = PROPERTY_USAGE_NONE

	if property.name == "fill_color" and fill_gradient_enabled:
		property.usage = PROPERTY_USAGE_NONE


func on_refresh() -> void:
	apply_image(generate_rect_image())


## 生成矩形纹理。
func generate_rect_image() -> Image:
	var rect_image := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)

	if corner_radius > 0:
		_generate_rounded_image(rect_image)
	else:
		_generate_square_image(rect_image)

	return rect_image


## 生成直角矩形图像。
func _generate_square_image(rect_image: Image) -> void:
	var full_rect := Rect2i(0, 0, width, height)
	var b_width: int = border_width if border_enabled else 0
	var inner_rect := Rect2i(
			b_width,
			b_width,
			width - b_width * 2,
			height - b_width * 2
	)
	var has_inner := inner_rect.size.x > 0 and inner_rect.size.y > 0

	if border_enabled:
		_paint_region(rect_image, full_rect, border_color, border_gradient, border_gradient_enabled, border_gradient_direction)

	if fill_enabled:
		if has_inner:
			_paint_region(rect_image, inner_rect, fill_color, fill_gradient, fill_gradient_enabled, fill_gradient_direction)
	elif border_enabled and has_inner:
		# 关闭填充后，边框内部必须保持透明，不能残留整块边框底色。
		rect_image.fill_rect(inner_rect, Color(0, 0, 0, 0))


## 生成圆角矩形图像，使用圆角矩形有向距离场（SDF）计算覆盖率。
func _generate_rounded_image(rect_image: Image) -> void:
	var half := Vector2(width, height) * 0.5
	var radius := clampf(float(corner_radius), 0.0, minf(half.x, half.y))
	var has_border := border_enabled and border_width > 0
	var border := float(border_width) if has_border else 0.0

	# 内部（填充区）是外轮廓等距内缩 border 后的圆角矩形。
	var inner_half := Vector2(maxf(half.x - border, 0.0), maxf(half.y - border, 0.0))
	var inner_radius := maxf(radius - border, 0.0)
	var outer_arc_center := half - Vector2(radius, radius)
	var inner_arc_center := inner_half - Vector2(inner_radius, inner_radius)
	# 边框宽度达到短边一半时填充区退化为没有面积，直接视为不存在。
	var has_inner := inner_half.x > 0.0 and inner_half.y > 0.0

	# 边框渐变覆盖整个外矩形，填充渐变覆盖内部矩形。
	var outer_bounds := Rect2(0.0, 0.0, width, height)
	var inner_bounds := Rect2(border, border, width - border * 2.0, height - border * 2.0)

	for y: int in height:
		var py := float(y) + 0.5 - half.y
		var outer_qy := absf(py) - outer_arc_center.y
		var inner_qy := absf(py) - inner_arc_center.y
		var outer_qy_positive := maxf(outer_qy, 0.0)
		var inner_qy_positive := maxf(inner_qy, 0.0)

		for x: int in width:
			var px := float(x) + 0.5 - half.x

			# 外轮廓距离与覆盖率（像素中心在边界上时覆盖率为 0.5）。
			var outer_qx := absf(px) - outer_arc_center.x
			var outer_distance := (
					minf(maxf(outer_qx, outer_qy), 0.0)
					+ Vector2(maxf(outer_qx, 0.0), outer_qy_positive).length()
					- radius
			)
			var outer_alpha := _get_coverage(outer_distance)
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
				inner_alpha = _get_coverage(inner_distance)

			var pixel_x := float(x) + 0.5
			var pixel_y := float(y) + 0.5
			var fill_color_at := fill_color
			var border_color_at := border_color
			if fill_enabled and inner_alpha > 0.0:
				fill_color_at = _get_fill_color_at(pixel_x, pixel_y, inner_bounds)
			if has_border and outer_alpha > inner_alpha:
				border_color_at = _get_border_color_at(pixel_x, pixel_y, outer_bounds)

			# 用覆盖率在填充色与边框色之间做加权混合，同时保留颜色自身的透明度。
			var fill_alpha := 0.0
			if fill_enabled:
				fill_alpha = inner_alpha * fill_color_at.a
			var border_alpha := maxf(outer_alpha - inner_alpha, 0.0) * border_color_at.a
			var total_alpha := fill_alpha + border_alpha
			if total_alpha <= 0.0:
				continue

			rect_image.set_pixel(
					x,
					y,
					Color(
							(fill_color_at.r * fill_alpha + border_color_at.r * border_alpha) / total_alpha,
							(fill_color_at.g * fill_alpha + border_color_at.g * border_alpha) / total_alpha,
							(fill_color_at.b * fill_alpha + border_color_at.b * border_alpha) / total_alpha,
							total_alpha
					)
			)


## 将矩形区域填充为纯色或渐变。
func _paint_region(rect_image: Image, rect: Rect2i, solid_color: Color, gradient: Gradient, use_gradient: bool, direction: GradientDirection) -> void:
	if not use_gradient or gradient == null:
		rect_image.fill_rect(rect, solid_color)
		return

	var bounds := Rect2(rect)
	for y: int in range(rect.position.y, rect.position.y + rect.size.y):
		for x: int in range(rect.position.x, rect.position.x + rect.size.x):
			var t := _get_gradient_t(float(x) + 0.5, float(y) + 0.5, bounds, direction)
			rect_image.set_pixel(x, y, gradient.sample(t))


func _get_coverage(distance: float) -> float:
	if antialiasing_enabled:
		return clampf(0.5 - distance, 0.0, 1.0)

	return 1.0 if distance <= 0.0 else 0.0


func _get_fill_color_at(px: float, py: float, bounds: Rect2) -> Color:
	if fill_gradient_enabled and fill_gradient != null:
		return fill_gradient.sample(_get_gradient_t(px, py, bounds, fill_gradient_direction))
	return fill_color


func _get_border_color_at(px: float, py: float, bounds: Rect2) -> Color:
	if border_gradient_enabled and border_gradient != null:
		return border_gradient.sample(_get_gradient_t(px, py, bounds, border_gradient_direction))
	return border_color


func _get_gradient_t(px: float, py: float, bounds: Rect2, direction: GradientDirection) -> float:
	var u: float = (px - bounds.position.x) / bounds.size.x
	var v: float = (py - bounds.position.y) / bounds.size.y
	match direction:
		GradientDirection.LEFT_TO_RIGHT:
			return u
		GradientDirection.TOP_TO_BOTTOM:
			return v
		GradientDirection.TOP_LEFT_TO_BOTTOM_RIGHT:
			return (u + v) * 0.5
		GradientDirection.BOTTOM_LEFT_TO_TOP_RIGHT:
			return (u + 1.0 - v) * 0.5
		GradientDirection.CENTER_TO_EDGES:
			# 以渐变区域中心为原点，按椭圆归一化到四条边；超出椭圆的部分（四角）保持末端颜色。
			var offset := Vector2((u - 0.5) * 2.0, (v - 0.5) * 2.0)
			return clampf(offset.length(), 0.0, 1.0)
		GradientDirection.CENTER_TO_EDGES_RECT:
			# 以渐变区域中心为原点，按矩形等距归一化，渐变等值线为与原矩形同形的矩形。
			return maxf(absf((u - 0.5) * 2.0), absf((v - 0.5) * 2.0))
	return v
