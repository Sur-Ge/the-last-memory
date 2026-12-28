shader_type canvas_item;

uniform vec4 fog_color : source_color = vec4(0.75, 0.82, 0.88, 0.25);
uniform float density : hint_range(0.0, 1.0) = 0.25;
uniform vec2 scroll_speed = vec2(0.025, 0.012);

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p *= 2.05;
        a *= 0.5;
    }
    return v;
}

void fragment() {
    vec2 uv1 = UV * 3.2 + TIME * scroll_speed;
    vec2 uv2 = UV * 5.4 - TIME * scroll_speed * 0.65;
    float n = fbm(uv1) * 0.65 + fbm(uv2) * 0.35;
    float alpha = smoothstep(0.32, 0.82, n) * density * fog_color.a;
    COLOR = vec4(fog_color.rgb, alpha);
}
