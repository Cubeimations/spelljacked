shader_type canvas_item;

uniform float angleI = 0;
uniform float filled = 0.5;
uniform float speed = 10.0;
void vertex() {
	
}

void fragment() {
	float alpha = 0.0;
	vec2 uv  = UV;
	
	vec4 current_colour = texture(TEXTURE, UV);
	float gradient = tan(angleI);
	float angle = mod(angleI, TAU);
	// (x-0.5)^2 + (y-0.5)^2 = filled^2
	vec2 up_dir = vec2(sin(angle), -cos(angle));
	vec2 centre = vec2(0.5, 0.5) + up_dir * (filled - 0.5);
	
	if (abs(cos(angle)) < 0.0001) {
		angle += 0.0001;
	}
	
	// create y = mx + c, c = y -mx
	float c = centre.y-centre.x*gradient;
	float line_y = gradient*uv.x+c;
	if (angle < PI * 0.5 || angle > PI * 1.5) {
		if (uv.y < line_y+0.05*sin(uv.x*2.0*PI+TIME*speed/1.5)) {
			current_colour.a = 0.0;
		}
		if (uv.y < line_y+0.1+0.05*sin(uv.x*2.0*PI+TIME*speed)) {
			current_colour.r *= 0.8;
			current_colour.g *= 0.8;
			current_colour.b *= 0.8;
		}
	}
	else {
		if (uv.y > line_y+0.05*sin(uv.x*2.0*PI+TIME*speed/1.5)) {
			current_colour.a = 0.0;
		}
		if (uv.y > line_y+0.1+0.05*sin(uv.x*2.0*PI+TIME*speed)) {
			current_colour.r *= 0.8;
			current_colour.g *= 0.8;
			current_colour.b *= 0.8;
		}
	}
	


	COLOR = current_colour;
	
	COLOR = vec4(current_colour);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
