shader_type canvas_item;
/**
HSV 颜色调整着色器。

支持单独调整色相、饱和度、亮度和对比度，不会覆盖节点的 `Modulate` 颜色。
*/

/** 色相偏移度数。 */
uniform float hue_shift : hint_range(-180.0, 180.0, 0.1) = 0.0;
/** 饱和度倍率 。*/
uniform float saturation : hint_range(0.0, 2.0, 0.01) = 1.0;
/** 亮度加法偏移。 */
uniform float brightness : hint_range(-1.0, 1.0, 0.01) = 0.0;
/** 亮度乘法倍率。*/
uniform float brightness_scale : hint_range(0.0, 2.0, 0.01) = 1.0;
/** 对比度。 */
uniform float contrast : hint_range(0.0, 2.0, 0.01) = 1.0;

// 在 vertex() 中保存节点的 modulate / self_modulate。
// 直接采样 TEXTURE 可以拿到“未受 Modulate 影响的原始图像”，
// 这样 H/S/V 调整不会把 Modulate 的染色一起算进去。
varying vec4 vertex_color;

/** RGB -> HSV，返回 (H, S, V)，其中 H 范围为 0~1（对应 0°~360°）。*/
vec3 rgb_to_hsv(vec3 rgb) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(rgb.bg, K.wz), vec4(rgb.gb, K.xy), step(rgb.b, rgb.g));
	vec4 q = mix(vec4(p.xyw, rgb.r), vec4(rgb.r, p.yzx), step(p.x, rgb.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

/** HSV -> RGB，输入 (H, S, V)，H 自动按 360° 循环。*/
vec3 hsv_to_rgb(vec3 hsv) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(hsv.xxx + K.xyz) * 6.0 - K.www);
	return hsv.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), hsv.y);
}

void vertex() {
	vertex_color = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 hsv = rgb_to_hsv(tex.rgb);

	hsv.x = fract(hsv.x + hue_shift / 360.0);
	hsv.y = clamp(hsv.y * saturation, 0.0, 1.0);
	hsv.z = clamp(hsv.z * brightness_scale + brightness, 0.0, 1.0);

	vec3 rgb = hsv_to_rgb(hsv);
	rgb = clamp((rgb - 0.5) * contrast + 0.5, 0.0, 1.0);

	COLOR = vec4(rgb, tex.a) * vertex_color;
}
