shader_type spatial;
render_mode cull_disabled;

uniform vec3 low_elevation_color : source_color = vec3(0.18, 0.30, 0.13);
uniform vec3 high_elevation_color : source_color = vec3(0.52, 0.47, 0.36);
uniform vec3 mid_elevation_color : source_color = vec3(0.38, 0.40, 0.23);
uniform vec3 peak_elevation_color : source_color = vec3(0.72, 0.70, 0.64);
uniform vec3 steep_slope_color : source_color = vec3(0.36, 0.34, 0.30);
uniform float low_elevation = -4.0;
uniform float high_elevation = 4.0;
uniform float slope_start_degrees = 55.0;
uniform float slope_full_degrees = 75.0;

uniform sampler2D terrain_texture : source_color, repeat_enable;
uniform float texture_strength = 0.5;

varying float terrain_elevation;

void vertex() {
	terrain_elevation = VERTEX.y;
}

vec3 texturize(vec3 base_color, vec3 tex_color) {
	return (
		base_color
		* mix(
			1.0,
			10.0 * dot(tex_color, vec3(0.2126, 0.7152, 0.0722)),
			texture_strength
		)
	);
}

void fragment() {
	float elevation_blend = smoothstep(low_elevation, high_elevation, terrain_elevation);
	vec3 elevation_color = mix(low_elevation_color, mid_elevation_color, smoothstep(0.0, 0.55, elevation_blend));
	elevation_color = mix(elevation_color, high_elevation_color, smoothstep(0.45, 0.82, elevation_blend));
	elevation_color = mix(elevation_color, peak_elevation_color, smoothstep(0.82, 0.98, elevation_blend));
	vec3 world_normal = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float slope_degrees = degrees(acos(clamp(abs(world_normal.y), 0.0, 1.0)));
	float slope_blend = smoothstep(slope_start_degrees, slope_full_degrees, slope_degrees);
	ALBEDO = mix(elevation_color, steep_slope_color, slope_blend * 0.35);
	ALBEDO = texturize(ALBEDO, texture(terrain_texture, UV).rgb);
	ROUGHNESS = 1.0;
}
