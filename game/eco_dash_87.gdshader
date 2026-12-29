shader_type canvas_item;
render_mode unshaded;
varying vec4 tinta;

void vertex() {
    tinta = COLOR;
}

void fragment() {
    vec4 recorte = texture(TEXTURE, UV);
    float luz = smoothstep(0.05, 0.76, dot(recorte.rgb, vec3(.30, .57, .13)));
    COLOR = vec4(mix(tinta.rgb * 0.60, mix(tinta.rgb, vec3(1.0), 0.43), luz), recorte.a * tinta.a);
}
