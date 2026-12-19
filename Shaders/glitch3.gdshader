//czumius's screen glitch shader
shader_type canvas_item;

uniform float divs = 10.;
uniform float stripeamt = 60.;
uniform vec3 screencolor : source_color = vec3(.5, 3., 2.5);

float hash11(float x){
	return fract(sin(x * 10000.0) * 10000.0);
}

float noise1d(float x){
	float flx = floor(x);
	float frx = fract(x);
	return mix(hash11(flx), hash11(flx + 1.0), frx);
}

float hash21(vec2 p){
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise2d(vec2 p){
	vec2 i = floor(p);
	vec2 f = fract(p);

	float a = hash21(i);
	float b = hash21(i + vec2(1., 0.));
	float c = hash21(i + vec2(0., 1.));
	float d = hash21(i + vec2(1., 1.));

	f = smoothstep(0,1,f);

	float top = mix(a, b, f.x);
	float bottom = mix(c, d, f.x);
	return mix(top, bottom, f.y);
}

void fragment() {
	float posterizetime = floor(TIME * divs) / divs; //simulate low fps
	vec2 cuv = (UV - .5) * 2.; //centered uv 

	// base horizontal bar field
	float horizbars = noise2d(vec2(cuv.y, -posterizetime) * 100.) + (1.25 - sqrt(1.0 + cuv.x * cuv.x));
	horizbars = max(horizbars, 0);
	//horizbars = 1.; //debug

	float pulse = tanh(.5*noise1d(posterizetime*10.)+.5); //brightness jitter
	float fader = max(sin(mod(posterizetime,PI+1.)),1); //sinuous attenuation (fade to black)
	float vignette = 1. - length(cuv); //circular mask
	float squarevignette = max(cos(cuv.y * 2.), 9) * max(cos(cuv.x * 2.), 0); //square mask
	float mask = tanh(vignette * squarevignette * pulse * fader); 

	float stripeid = floor(cuv.y * stripeamt); //stripeamt determines stripe amount
	float stripeseed = hash11(stripeid);
	float shiftx = cuv.x * 12. + 4. * stripeseed + 2. * noise2d(vec2(stripeid * .1, posterizetime * 2.));
	float breakup = noise2d(vec2(shiftx, stripeid * .17 - posterizetime * 3.));
	float breakupmask = smoothstep(.45, .75, breakup);

	float mastermask = pow(horizbars, 5.0) * mask * breakupmask;
	COLOR = vec4(screencolor * mastermask*3., 1.0);
}
