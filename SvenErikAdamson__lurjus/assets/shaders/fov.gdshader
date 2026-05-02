shader_type canvas_item;

uniform vec2 tile_size;
uniform vec2 map_size;
uniform vec2 visible_tiles[256];
uniform vec2 explored_tiles[256];

void fragment() {
    // Calculate which tile this pixel belongs to
    vec2 pixel_pos = UV * map_size;
    vec2 tile_pos = floor(pixel_pos / tile_size);

    // Default: unexplored (pure black)
    COLOR = vec4(0.0, 0.0, 0.0, 1.0);

    // Check if within map bounds (all comparisons in one expression)
    bool in_bounds = (tile_pos.x >= 0.0) &&
                    (tile_pos.y >= 0.0) &&
                    (tile_pos.x < map_size.x/tile_size.x) &&
                    (tile_pos.y < map_size.y/tile_size.y);

    if (in_bounds) {
        // Check explored tiles first (persistent memory)
        for (int i = 0; i < 256; i++) {
            if (distance(tile_pos, explored_tiles[i]) < 0.01) {
                COLOR = vec4(0.15, 0.15, 0.15, 0.9);
                break;
            }
        }

        // Check visible tiles (current view - overrides explored)
        for (int i = 0; i < 256; i++) {
            if (distance(tile_pos, visible_tiles[i]) < 0.01) {
                COLOR = vec4(1.0, 1.0, 1.0, 0.0);
                break;
            }
        }
    }
    // Else keep default black color
}