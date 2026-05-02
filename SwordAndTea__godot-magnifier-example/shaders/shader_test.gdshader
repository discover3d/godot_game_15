shader_type canvas_item;

// Controls the zoom factor
uniform float magFactor = 2.0;

// Uniform sampler2D to get the screen texture (what's behind the magnifying glass)
uniform sampler2D screen : hint_screen_texture;

// Stores the center of the magnifying glass in screen UV space
varying vec2 screen_center;

void vertex() {
	// Convert the object's position to screen UV space to set the center
	screen_center = (CANVAS_MATRIX * MODEL_MATRIX[3]).xy;
}

void fragment() {
	// Get the current pixel's UV coordinates
	vec2 uv = SCREEN_UV;

	// Convert the center to UV space, scaled by the screen size
	vec2 centerUV = screen_center * SCREEN_PIXEL_SIZE;

	// Calculate the magnified UV coordinates by scaling and offsetting them
	// The calculation divides by magFactor to zoom in and adds the centerUV back
	vec2 magnifiedUV = (uv - centerUV) / magFactor + centerUV;

	// Sample the screen texture at the calculated magnified UV coordinates
	COLOR = texture(screen, magnifiedUV);
}
