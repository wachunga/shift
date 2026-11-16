shader_type canvas_item;

uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// Called for every pixel the material is visible on.
	vec4 color = texture(TEXTURE, UV);
	COLOR = vec4(
		mix(color.rgb, vec3(1.0), flash_amount),
		color.a
	);
}
