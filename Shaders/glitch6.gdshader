shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float shake : hint_range(0.0, 1.0) = 0.1;
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float scanline_contrast : hint_range(0.0,1.0) = .04;
uniform float scanline_width : hint_range(0.0,3000.0) = 400.;
uniform vec3 horizontal_rgb = vec3(.003,.000,.003);
uniform vec3 vertical_rgb = vec3(.0,.0,.0);
uniform float frequency : hint_range(.0,10000.) = 1138.999;
uniform float counter_frequency : hint_range(0.0,8000.) = 1.164;
uniform float scrunch : hint_range(0.0,400.) = 5.03;
uniform float counter_scrunch : hint_range(0.0,400.) = 5.52;
uniform float slice_count : hint_range(0.0,10.) = .437585453;
uniform float slice_multiplier : hint_range(1.0,34000000.) = 1.;
uniform float slice_distance : hint_range(0.0,.1) = .01;
//uniform float distortion_width_multiplier : hint_range(0.1,1000.) = 1.;
//uniform float distortion_width_multimultiplier : hint_range(0.1,1000.) = 1.;


float rand(vec2 co) {
	float dist_factor0 = slice_count / 10000.;
	float dist_factor1 = dist_factor0 * 10000.;
	float dist_factor2 = dist_factor1 * slice_multiplier;
	//float dist_factor2 = dist_factor1 * distortion_width_multiplier;
	//float dist_factor3 = dist_factor2 * distortion_width_multimultiplier;
	float time = co.x * frequency;
	float uv = co.y * counter_scrunch;
	return fract(sin(dot(vec2(time,uv) ,vec2(counter_frequency,scrunch))) * dist_factor2);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	
	if (rand(vec2(TIME, 0.0)) < shake) {
		uv.x += rand(vec2(TIME, uv.y)) * slice_distance * .5;
	}

	float r = texture(SCREEN_TEXTURE, uv + vec2(horizontal_rgb.x, vertical_rgb.x)).r;
	float g = texture(SCREEN_TEXTURE, uv + vec2(horizontal_rgb.y, vertical_rgb.y)).g;
	float b = texture(SCREEN_TEXTURE, uv - vec2(horizontal_rgb.z, vertical_rgb.z)).b;
	
	float scanline = sin(uv.y * scanline_width) * scanline_contrast;
	COLOR = vec4(r - scanline, g - scanline, b - scanline, amount);
}
