// Uyarlandı: godot-toon-outline/post_process_outline.gdshader (MIT, Hannah Crawford)
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled;

uniform vec4 outlineColor : source_color = vec4(0.102, 0.086, 0.071, 0.92);
uniform float max_thickness : hint_range(0.0, 5.0) = 1.25;
uniform float depth_threshold = 0.03;
// Rezerv: derinlik tabanlı çizgide kullanılmıyor (normal tabanlı çizgi low-poly yüzleri karartıyordu)
uniform float normal_threshold : hint_range(0.0, 1.5) = 1.0;
uniform sampler2D DEPTH_TEXTURE : hint_depth_texture, filter_nearest, repeat_disable;

float linear_depth(vec2 uv, mat4 inv_projection) {
	float depth = texture(DEPTH_TEXTURE, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	depth = depth * 2.0 - 1.0;
#endif
	vec4 view = inv_projection * vec4(uv * 2.0 - 1.0, depth, 1.0);
	return -view.z / view.w;
}

void vertex() {
	POSITION = vec4(VERTEX, 1.0);
}

// Karşılıklı çift (ters yön) farkı: eğim telafili kenar ölçüsü.
// Perspektifte derinlik ters derinlikle (1/d) doğrusal değişir; iki komşudan düzlemi tahmin edip sapmaya bakar.
float pair_edge(float center, float d_minus, float d_plus, bool is_perspective, float threshold) {
	float edge;
	if (is_perspective) {
		float predicted = 2.0 / max(1.0 / d_minus + 1.0 / d_plus, 1e-6);
		edge = abs(center - predicted);
	} else {
		edge = abs(d_minus + d_plus - 2.0 * center) * 0.5;
	}
	float distance_scale = max(1.0, min(center, min(d_minus, d_plus)) * 0.1);
	return step(threshold * distance_scale, edge);
}

void fragment() {
	vec2 pixel = max_thickness / VIEWPORT_SIZE;
	float center_depth = linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
	bool is_perspective = abs(PROJECTION_MATRIX[3][3]) < 0.5;
	float depth_edge = 0.0;
	// 4 karşılıklı çift: yatay, dikey, iki çapraz
	vec2 offsets[4] = vec2[4](vec2(1.0, 0.0), vec2(0.0, 1.0), vec2(1.0, 1.0), vec2(1.0, -1.0));
	for (int i = 0; i < 4; i++) {
		vec2 uv_minus = SCREEN_UV - offsets[i] * pixel;
		vec2 uv_plus = SCREEN_UV + offsets[i] * pixel;
		if (any(lessThan(uv_minus, vec2(0.0))) || any(greaterThan(uv_minus, vec2(1.0)))) { continue; }
		if (any(lessThan(uv_plus, vec2(0.0))) || any(greaterThan(uv_plus, vec2(1.0)))) { continue; }
		float d_minus = linear_depth(uv_minus, INV_PROJECTION_MATRIX);
		float d_plus = linear_depth(uv_plus, INV_PROJECTION_MATRIX);
		depth_edge = max(depth_edge, pair_edge(center_depth, d_minus, d_plus, is_perspective, depth_threshold));
	}
	ALBEDO = outlineColor.rgb;
	ALPHA = depth_edge * outlineColor.a;
}
