shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float strength : hint_range(0.0, 1.0) = 0.88;

void fragment() {
	vec4 source = texture(screen_texture, SCREEN_UV);
	float luminance = dot(source.rgb, vec3(0.299, 0.587, 0.114));
	float heat = clamp(luminance, 0.0, 1.0);
	vec3 cold = vec3(0.035, 0.055, 0.28);
	vec3 mid = vec3(0.08, 0.78, 0.72);
	vec3 warm = vec3(1.0, 0.66, 0.12);
	vec3 hot = vec3(0.95, 0.16, 0.12);
	vec3 mapped;
	if (heat < 0.5) {
		mapped = mix(cold, mid, heat * 2.0);
	} else if (heat < 0.82) {
		mapped = mix(mid, warm, (heat - 0.5) / 0.32);
	} else {
		mapped = mix(warm, hot, (heat - 0.82) / 0.18);
	}
	COLOR = vec4(mix(source.rgb, mapped, strength), source.a);
}
