shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture :
	hint_screen_texture, repeat_disable, filter_nearest;

uniform float curvature : hint_range(0.0, 0.3) = 0.12;
uniform float aberration : hint_range(0.0, 10.0) = 2.0;
uniform float rec_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = SCREEN_UV * 2.0 - 1.0;

	vec2 warped = p * (1.0 + p.yx * p.yx * curvature);
	warped /= 1.0 + curvature;

	vec2 uv = warped * 0.5 + 0.5;

	vec2 offset = p * (aberration + rec_amount * 3.0) * SCREEN_PIXEL_SIZE;

	float r = texture(screen_texture, uv + offset).r;
	float g = texture(screen_texture, uv).g;
	float b = texture(screen_texture, uv - offset).b;

	COLOR = vec4(r, g, b, 1.0);
}
