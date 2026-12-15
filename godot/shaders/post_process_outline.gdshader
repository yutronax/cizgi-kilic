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

void fragment() {
	vec2 pixel = max_thickness / VIEWPORT_SIZE;
	float center_depth = linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
	float depth_edge = 0.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			if (x == 0 && y == 0) { continue; }
			vec2 uv = SCREEN_UV + vec2(float(x), float(y)) * pixel;
			float neighbor_depth = linear_depth(uv, INV_PROJECTION_MATRIX);
			float distance_scale = max(1.0, min(center_depth, neighbor_depth) * 0.1);
			float scaled_threshold = depth_threshold * distance_scale;
			depth_edge = max(depth_edge, step(scaled_threshold, abs(center_depth - neighbor_depth)));
		}
	}
	ALBEDO = outlineColor.rgb;
	ALPHA = depth_edge * outlineColor.a;
}
