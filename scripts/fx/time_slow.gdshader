// https://godotshaders.com/shader/za-warudo-shockwave-effect/

shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;

uniform float strength: hint_range(0.0, 0.1) = 0.08;
uniform vec2 center = vec2(0.5, 0.5);

uniform float max_radius = 1.5;

uniform float aberration: hint_range(0.0, 1.0) = 0.425;
uniform float width: hint_range(0.0, 0.1) = 0.04;
uniform float feather: hint_range(0.0, 1.0) = 0.135;
uniform float desaturation : hint_range(0.0, 1.0) = 0.35;
uniform vec4 time_tint : source_color = vec4(0.95, 0.92, 1.0, 1.0);

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

void fragment() {

	vec2 st = SCREEN_UV;

	float radius = progress * max_radius;

	float aspect_ratio = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;

	vec2 scaled_st = (st - vec2(0.0, 0.5)) / vec2(1.0, aspect_ratio) + vec2(0.0, 0.5);

	vec2 dist_center = scaled_st - center;

	float dist = length(dist_center);

	float mask = (1.0 - smoothstep(radius - feather, radius, dist)) *
				 smoothstep(radius - width - feather, radius - width, dist);

	// prevent ring appearing when progress = 0
	float activation = smoothstep(0.001, 0.02, progress);
	mask *= activation;

	vec2 offset = normalize(dist_center) * strength * mask;

	vec2 biased_st = scaled_st - offset;

	vec2 abber_vec = offset * aberration * mask;

	vec2 final_st = st * (1.0 - mask) + biased_st * mask;

	vec4 red = texture(SCREEN_TEXTURE, final_st + abber_vec);
	vec4 blue = texture(SCREEN_TEXTURE, final_st - abber_vec);
	vec4 ori = texture(SCREEN_TEXTURE, final_st);

	vec4 distorted = vec4(red.r, ori.g, blue.b, 1.0);

	// inner invert mask
	float inner_mask = (1.0 - smoothstep(radius, radius + feather, dist)) * activation;

	float gray = dot(ori.rgb, vec3(0.299, 0.587, 0.114));
	vec3 tinted = mix(ori.rgb, vec3(gray), desaturation);
	tinted *= time_tint.rgb;

	COLOR = mix(distorted, vec4(tinted, 1.0), inner_mask);
}