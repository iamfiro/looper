shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture :
	hint_screen_texture, repeat_disable, filter_linear;

uniform float curvature : hint_range(0.0, 0.3) = 0.12;

void fragment() {
	vec2 p = SCREEN_UV * 2.0 - 1.0;

	vec2 warped = p * (1.0 + p.yx * p.yx * curvature);
	warped /= 1.0 + curvature;

	vec2 uv = warped * 0.5 + 0.5;

	COLOR = texture(screen_texture, uv);
}
