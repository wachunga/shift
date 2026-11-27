shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float glitch_strength : hint_range(0.0, 0.1) = 0.025;
uniform float band_height : hint_range(1.0, 16.0) = 3.0;
uniform vec4 shift_color : source_color = vec4(1.0, 0.94, 0.54, 1.0);

// fragment()'s COLOR is already multiplied by the texture, so keep the plain modulate color
varying vec4 modulate;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	modulate = COLOR;
}

void fragment() {
    vec2 tex_size = vec2(textureSize(TEXTURE, 0));

    // Work in pixel coordinates for a pixel-art-friendly effect.
    vec2 pixel = floor(UV * tex_size);

    // Random horizontal displacement per band.
    float band = floor(pixel.y / band_height);
    float random_offset = hash(vec2(band, 12.0)) - 0.5;

    // Glitch is strongest around the middle of the shift.
    float glitch = sin(progress * 3.14159);

    vec2 offset = vec2(
        random_offset * glitch_strength * glitch,
        0.0
    );

    // Quantize the displacement to texture pixels.
    offset.x = floor(offset.x * tex_size.x) / tex_size.x;

    vec4 tex = texture(TEXTURE, UV + offset);

    // Pixel-based dissolve pattern.
    float noise = hash(pixel);

    // Scaled so progress 0 is fully visible and progress 1 is fully gone.
    float threshold = progress * 1.16;
    float visibility = smoothstep(
        threshold - 0.16,
        threshold,
        noise
    );

    // Blend toward the shift color as the player disappears.
    //float tint_amount = progress * 0.65;
    //tex.rgb = mix(tex.rgb, shift_color.rgb, tint_amount);

    tex.a *= visibility;

    COLOR = tex * modulate;
}