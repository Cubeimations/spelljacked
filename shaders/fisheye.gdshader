shader_type canvas_item;

uniform float fisheye_strength : hint_range(0.0, 10.0, 0.1) = 1.5;
uniform vec2 fisheye_center = vec2(0.5, 0.5);
uniform float fisheye_radius : hint_range(0.01, 2.0, 0.01) = 0.4;

void fragment() {
	vec2 uv = UV;
	
	// Calculate aspect ratio (width / height)
	float aspect = TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x;
	
	// Correct only the X axis so the bulge stays a true circle
	vec2 aspect_uv = vec2(uv.x * aspect, uv.y);
	vec2 eye_uv = vec2(fisheye_center.x * aspect, fisheye_center.y);
	
	float fisheye_dist = distance(eye_uv, aspect_uv);
	
	if (fisheye_dist < fisheye_radius) {
		float percent = fisheye_dist / fisheye_radius;
	
		float cubic_curve = smoothstep(0.0,0.8, percent);
		
		float mag_factor = mix(1.0, cubic_curve, fisheye_strength);
		
		uv = fisheye_center + (uv - fisheye_center) / mag_factor;
	}
	
	// Output the final color
	COLOR = texture(TEXTURE, uv);
	COLOR.a *= 0.5;
	
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
