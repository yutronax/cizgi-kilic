// Uyarlandı: godot4-cel-shader/demo/shaders/includes/base-cel-shader.gdshaderinc (MIT, Rafael de Lima Bordoni)

float cel_band(float ndotl, float shadow_floor) {
	float aydinlik = smoothstep(0.05, 0.08, ndotl);
	float parlak = smoothstep(0.62, 0.65, ndotl);
	return aydinlik * max(0.80 - shadow_floor, 0.0) + parlak * 0.20;
}

vec3 cel_diffuse(vec3 albedo, vec3 light_color, vec3 light, vec3 normal, float attenuation, float shadow_floor) {
	float ndotl = dot(normal, light) * attenuation;
	return albedo * light_color * cel_band(ndotl, shadow_floor);
}
