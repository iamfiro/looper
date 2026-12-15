shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture :
	hint_screen_texture, repeat_disable, filter_nearest;

uniform float curvature : hint_range(0.0, 0.3) = 0.12;
uniform float aberration : hint_range(0.0, 10.0) = 2.0;
uniform float rec_amount : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 p = SCREEN_UV * 2.0 - 1.0;

	vec2 warped = p * (1.0 + p.yx * p.yx * curvature);
	warped /= 1.0 + curvature;

	vec2 uv = warped * 0.5 + 0.5;
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;

	float band = fract(uv.y * 0.6 - TIME * 0.25);
	uv.x += smoothstep(0.0, 0.03, band) * (1.0 - smoothstep(0.03, 0.06, band)) * 0.004 * rec_amount;
	uv.x += (hash(vec2(floor(uv.y * res.y / 2.0), floor(TIME * 30.0))) - 0.5) * 0.0015 * rec_amount;

	vec2 offset = p * (aberration + rec_amount * 1.5) * SCREEN_PIXEL_SIZE;

	float r = texture(screen_texture, uv + offset).r;
	float g = texture(screen_texture, uv).g;
	float b = texture(screen_texture, uv - offset).b;

	vec3 color = vec3(r, g, b);
	color = mix(color, vec3(dot(color, vec3(0.299, 0.587, 0.114))), 0.25 * rec_amount);

	color *= 1.0 - 0.15 * (1.0 + rec_amount) * (0.5 + 0.5 * sin(uv.y * res.y / 3.0 * 6.2831853));
	color += (hash(uv * res + fract(TIME) * 100.0) - 0.5) * (0.03 + rec_amount * 0.05);
	color *= 1.0 - 0.015 * (1.0 + rec_amount * 2.0) * (0.5 + 0.5 * sin(TIME * 60.0));

	float vignette = uv.x * uv.y * (1.0 - uv.x) * (1.0 - uv.y);
	color *= mix(1.0, clamp(pow(vignette * 16.0, 0.25), 0.0, 1.0), 0.2);

	vec2 edge = abs(uv - 0.5) - 0.46;
	color *= 1.0 - smoothstep(-0.002, 0.002, length(max(edge, 0.0)) - 0.04);

	COLOR = vec4(color, 1.0);
}
