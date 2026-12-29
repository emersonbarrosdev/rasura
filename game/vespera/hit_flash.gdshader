shader_type canvas_item;
render_mode unshaded;

uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0);

// No Quebra-Mar, a água e os avisos geométricos dividem o nó com o casco.
uniform bool textures_only = false;

void fragment() {
    // COLOR já contém textura e modulação. Preservar alfa mantém ferimento e derrota.
    if (!textures_only || textureSize(TEXTURE, 0).x > 4) COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash_amount * flash_color.a);
}
