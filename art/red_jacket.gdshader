shader_type canvas_item;
render_mode unshaded;
uniform sampler2D jacket_mask : filter_nearest, repeat_disable;
uniform vec4 fabric : source_color = vec4(1.0, 0.133333, 0.266667, 1.0);
varying vec4 tint;

void vertex() {
    tint = COLOR;
}

void fragment() {
    // O alfa da máscara guarda seis valores de tecido. Zero preserva o texel.
    vec4 pixel = texture(TEXTURE, UV);
    int tone = int(round(texture(jacket_mask, UV).a * (255.0 / 40.0)));
    if (tone == 1) pixel.rgb = vec3(0.24, 0.035, 0.105);
    if (tone == 2) pixel.rgb = vec3(0.43, 0.048, 0.15);
    if (tone == 3) pixel.rgb = vec3(0.74, 0.07, 0.19);
    if (tone == 4) pixel.rgb = fabric.rgb;
    if (tone == 5) pixel.rgb = mix(fabric.rgb, vec3(1.0, 0.64, 0.49), 0.42);
    if (tone == 6) pixel.rgb = vec3(1.0, 0.76, 0.61);
    COLOR = tint * pixel;
}
