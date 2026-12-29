shader_type canvas_item;
render_mode unshaded;

// A cor vem do Sprite2D do pool. A prancha, os tênis e o boné mantêm seus
// volumes em duas faixas de luz, sem misturar as cores da roupa ao rastro.
varying vec4 tint;

void vertex() {
    tint = COLOR;
}

void fragment() {
    vec4 texel = texture(TEXTURE, UV);
    float value = max(texel.r, max(texel.g, texel.b));
    float band = value > 0.5 ? 1.0 : 0.52;
    COLOR = vec4(tint.rgb * band, tint.a * texel.a);
}
