shader_type spatial;

uniform vec3 low_elevation_color : source_color = vec3(0.16, 0.42, 0.15);
uniform vec3 high_elevation_color : source_color = vec3(0.58, 0.52, 0.36);
uniform vec3 steep_slope_color : source_color = vec3(0.38, 0.37, 0.35);
uniform float low_elevation = -4.0;
uniform float high_elevation = 4.0;
uniform float slope_start_degrees = 25.0;
uniform float slope_full_degrees = 50.0;

varying float terrain_elevation;
varying float terrain_slope_degrees;

void vertex() {
	terrain_elevation = VERTEX.y;
	terrain_slope_degrees = degrees(acos(clamp(NORMAL.y, 0.0, 1.0)));
}

void fragment() {
	float elevation_blend = smoothstep(low_elevation, high_elevation, terrain_elevation);
	vec3 elevation_color = mix(low_elevation_color, high_elevation_color, elevation_blend);
	float slope_blend = smoothstep(slope_start_degrees, slope_full_degrees, terrain_slope_degrees);
	ALBEDO = mix(elevation_color, steep_slope_color, slope_blend);
	ROUGHNESS = 1.0;
}
