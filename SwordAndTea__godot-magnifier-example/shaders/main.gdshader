shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {// Get the texture from the SubViewportContainer
    vec4 color = texture(TEXTURE, UV);

    // Calculate the distance from the center of the UV coordinates (0.5, 0.5)
    float dist = distance(UV, vec2(0.5, 0.5));

    // Define the radius of your circle (e.g., 0.5 for a full circle within the square)
    float radius = 0.5; 

    // If the pixel is outside the radius, make it transparent
    if (dist > radius) {
        color.a = 0.0;
    }

    COLOR = color;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
