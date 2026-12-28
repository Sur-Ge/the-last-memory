shader_type canvas_item;

uniform float speed : hint_range(0.0, 5.0) = 1.6;
uniform float strength : hint_range(0.0, 8.0) = 1.8;
uniform float phase_offset = 0.0;

void vertex() {
    // Only sway upper vertices (UV.y near 0); anchor roots near UV.y == 1
    float weight = clamp(1.0 - UV.y, 0.0, 1.0);
    VERTEX.x += sin(TIME * speed + phase_offset + VERTEX.y * 0.05) * strength * weight * weight;
}
