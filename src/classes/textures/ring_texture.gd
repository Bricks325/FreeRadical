@tool
extends ProceduralTexture
class_name RingTexture
## 圆环纹理类。
##
## [RingTexture] 用于程序化生成纹理，圆环默认共用纹理中心，可通过
## [member RingData.offset] 单独移动某个圆环。圆环按 [member rings] 数组顺序
## 从下到上叠加绘制，内径为 0 时相当于实心圆。


## 纹理宽度（像素）。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var width: int = 64:
	set(new_width):
		width = maxi(new_width, 1)
		request_refresh()
## 纹理高度（像素）。
@export_custom(PROPERTY_HINT_NONE, "suffix: px") var height: int = 64:
	set(new_height):
		height = maxi(new_height, 1)
		request_refresh()
## 是否启用抗锯齿。关闭后圆环内外边缘为硬边。
@export var antialiasing_enabled: bool = true:
	set(new_antialiasing_enabled):
		antialiasing_enabled = new_antialiasing_enabled
		request_refresh()
## 圆环数组。每个元素描述一个圆环，按顺序从下到上绘制。
@export var rings: Array[RingData] = []:
	set(new_rings):
		for ring: RingData in rings:
			if ring == null or not ring.changed.is_connected(request_refresh):
				continue
			ring.changed.disconnect(request_refresh)
		rings = new_rings
		for ring: RingData in rings:
			if ring == null:
				continue
			ring.changed.connect(request_refresh)
		request_refresh()


func on_refresh() -> void:
	apply_image(generate_ring_image())


## 生成圆环纹理。
func generate_ring_image() -> Image:
	var ring_image := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	var center := Vector2(width, height) * 0.5

	for ring: RingData in rings:
		if ring == null:
			continue

		_draw_ring(ring_image, ring, center)

	return ring_image


func _draw_ring(ring_image: Image, ring: RingData, texture_center: Vector2) -> void:
	var center := texture_center + ring.offset
	var outer_radius := float(ring.outer_radius)
	if outer_radius <= 0.0:
		return

	var inner_radius := float(ring.inner_radius)
	if inner_radius >= outer_radius:
		return
	var has_hole := inner_radius > 0.0

	var image_width := ring_image.get_width()
	var image_height := ring_image.get_height()
	var start_x := maxi(0, floori(center.x - outer_radius - 1.0))
	var end_x := mini(image_width, ceili(center.x + outer_radius + 1.0))
	var start_y := maxi(0, floori(center.y - outer_radius - 1.0))
	var end_y := mini(image_height, ceili(center.y + outer_radius + 1.0))
	if start_x >= end_x or start_y >= end_y:
		return

	for y: int in range(start_y, end_y):
		var dy := float(y) + 0.5 - center.y
		for x: int in range(start_x, end_x):
			var dx := float(x) + 0.5 - center.x
			var distance := sqrt(dx * dx + dy * dy)

			var outer_alpha := _get_coverage(distance - outer_radius)
			if outer_alpha <= 0.0:
				continue

			var inner_alpha := 0.0
			if has_hole:
				inner_alpha = _get_coverage(distance - inner_radius)
			var coverage := outer_alpha - inner_alpha
			if coverage <= 0.0:
				continue

			var ring_color := _get_ring_color(ring, dx, dy, distance, inner_radius, outer_radius)
			var source_alpha := coverage * ring_color.a
			if source_alpha <= 0.0:
				continue

			_blend_pixel(ring_image, x, y, ring_color, source_alpha)


func _get_ring_color(ring: RingData, dx: float, dy: float, distance: float, inner_radius: float, outer_radius: float) -> Color:
	if not ring.gradient_enabled or ring.gradient == null:
		return ring.color

	var t := 0.0
	if ring.gradient_mode == RingData.GradientMode.ANGULAR:
		# 以顶部为 0，顺时针增加到 1。
		t = fposmod(atan2(dy, dx) + PI * 0.5, TAU) / TAU
	else:
		t = clampf((distance - inner_radius) / (outer_radius - inner_radius), 0.0, 1.0)
	return ring.gradient.sample(t)


func _get_coverage(distance: float) -> float:
	if antialiasing_enabled:
		return clampf(0.5 - distance, 0.0, 1.0)

	return 1.0 if distance <= 0.0 else 0.0


func _blend_pixel(ring_image: Image, x: int, y: int, source_color: Color, source_alpha: float) -> void:
	var destination := ring_image.get_pixel(x, y)
	var destination_alpha := destination.a

	if destination_alpha <= 0.0:
		ring_image.set_pixel(x, y, Color(source_color.r, source_color.g, source_color.b, source_alpha))
		return

	var out_alpha := source_alpha + destination_alpha * (1.0 - source_alpha)
	var destination_weight := destination_alpha * (1.0 - source_alpha)
	ring_image.set_pixel(
			x,
			y,
			Color(
					(source_color.r * source_alpha + destination.r * destination_weight) / out_alpha,
					(source_color.g * source_alpha + destination.g * destination_weight) / out_alpha,
					(source_color.b * source_alpha + destination.b * destination_weight) / out_alpha,
					out_alpha
			)
	)
