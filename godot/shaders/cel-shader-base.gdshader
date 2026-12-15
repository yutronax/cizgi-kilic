// Uyarlandı: godot4-cel-shader/demo/shaders/cel-shader-base.gdshader (MIT, Rafael de Lima Bordoni)
shader_type spatial;
render_mode depth_draw_opaque;

#include "includes/base-cel-shader.gdshaderinc"

uniform vec4 color : source_color = vec4(0.7, 0.7, 0.7, 1.0);
uniform float alpha : hint_range(0.0, 1.0) = 1.0;
uniform float shadow_floor : hint_range(0.0, 0.8) = 0.55;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap_anisotropic;
uniform bool albedo_texture_var = false;
uniform bool use_vertex_color = false;
uniform vec4 tip_tonu : source_color = vec4(1.0);
uniform float tip_ton_orani : hint_range(0.0, 0.25) = 0.0;
uniform float can_parlaklik : hint_range(0.0, 2.0) = 1.0;
uniform float can_doygunluk : hint_range(0.0, 2.0) = 1.0;

void fragment() {
	vec4 kaynak = albedo_texture_var ? texture(albedo_texture, UV) : vec4(1.0);
	kaynak *= use_vertex_color ? COLOR : vec4(1.0);
	vec3 taban = color.rgb * kaynak.rgb;
	taban = mix(taban, tip_tonu.rgb, tip_ton_orani);
	float luma = dot(taban, vec3(0.299, 0.587, 0.114));
	ALBEDO = mix(vec3(luma), taban, can_doygunluk) * can_parlaklik;
	EMISSION = ALBEDO * shadow_floor;
	ROUGHNESS = 0.82;
	SPECULAR = 0.12;
	ALPHA = color.a * kaynak.a * alpha;
	ALPHA_HASH_SCALE = 1.0;
}

void light() {
	DIFFUSE_LIGHT += cel_diffuse(ALBEDO, LIGHT_COLOR, LIGHT, NORMAL, ATTENUATION, shadow_floor, LIGHT_IS_DIRECTIONAL);
}
