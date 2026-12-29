shader_type canvas_item;
render_mode unshaded;
uniform float tempo;
void fragment() {
    vec2 p = UV;
    float linha = floor(p.y * 396.0);
    float agua = smoothstep(0.64, 0.68, p.y);
    float onda = sin(linha * 22.9 + tempo * 2.5) + 0.55 * sin(tempo * 3.2 + linha * 5.1);
    p.x += agua * onda * 0.0018;
    vec3 tinta = texture(TEXTURE, p).rgb;
    float bordas = smoothstep(0.28, 0.56, abs(UV.x - 0.5));
    float foco = 1.0 - 0.28 * smoothstep(0.32, 0.68, p.y) - 0.33 * bordas;
    tinta *= foco * vec3(0.85,0.95,1.0);
    tinta += agua * tinta.g * onda * vec3(0.05,0.13,0.12);
    COLOR = vec4(tinta,1.0);
}
