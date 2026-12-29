shader_type canvas_item;
render_mode unshaded;

uniform vec4 pigment : source_color = vec4(0.07, 0.08, 0.11, 1.0);
uniform float floor_row = 112.0;

void fragment() {
    vec2 d = TEXTURE_PIXEL_SIZE;
    float a = texture(TEXTURE, UV).a;
    float left = texture(TEXTURE, UV - vec2(d.x, 0.0)).a;
    float up = texture(TEXTURE, UV - vec2(0.0, d.y)).a;
    float adjacent = max(max(left, up), max(
        texture(TEXTURE, UV + vec2(d.x, 0.0)).a,
        texture(TEXTURE, UV + vec2(0.0, d.y)).a));
    // O contorno é calculado sobre a massa combinada, inclusive nas interseções.
    vec3 body = pigment.rgb;
    if (min(left, up) < 0.45) {
        body = mix(body, vec3(0.79, 0.93, 0.95), 0.52);
    }
    vec3 ink = a >= 0.36 ? body : vec3(0.016, 0.018, 0.033);
    float edge = min(UV.x, 1.0 - UV.x);
    float alpha = step(0.36, max(a, adjacent)) * step(UV.y / d.y, floor_row);
    COLOR = vec4(ink, alpha * smoothstep(0.0, 0.07, edge) * pigment.a);
}
