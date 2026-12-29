shader_type canvas_item;
render_mode unshaded;

// O controlador de InkBurst fornece o pigmento por instância e a linha do piso.
uniform vec4 pigment : source_color = vec4(0.07, 0.08, 0.11, 1.0);
uniform vec4 outline_color : source_color = vec4(0.014, 0.016, 0.028, 1.0);
uniform float cutoff : hint_range(0.05, 0.95, 0.01) = 0.45;
uniform float floor_row = 112.0;

// Os dois emissores brancos somam densidade no mesmo SubViewport.
// O canal de cor também conserva a soma quando o backend compõe o alfa à parte.
float density(vec4 drop) {
    return max(drop.r, drop.a);
}

void fragment() {
    // Medir no campo de tinta mantém o contorno ao mudar a resolução da janela.
    vec2 texel = TEXTURE_PIXEL_SIZE;
    vec2 pos = (floor(UV / texel) + 0.5) * texel;
    if (pos.y / texel.y >= floor_row) {
        discard;
    }
    float mass = density(texture(TEXTURE, pos));
    vec2 dx = vec2(texel.x, 0.0);
    vec2 dy = vec2(0.0, texel.y);
    float left = density(texture(TEXTURE, pos - dx));
    float above = density(texture(TEXTURE, pos - dy));
    float right = density(texture(TEXTURE, pos + dx));
    float below = density(texture(TEXTURE, pos + dy));
    vec4 result = pigment;
    if (mass >= cutoff) {
        // Sombra curta e brilho especular voltado para a luz do alto à esquerda.
        float slope = right + below - left - above;
        float rim = 1.0 - step(cutoff, min(left, above));
        float shadow = 1.0 - step(cutoff, min(right, below));
        float glint = rim * (0.18 + 0.26 * step(0.15, slope));
        glint += (1.0 - rim) * step(0.22, slope) * 0.14;
        if (mass > 0.75 && density(texture(TEXTURE, pos - 2.0 * (dx + dy))) < cutoff) {
            glint = max(glint, 0.68);
        }
        vec3 shade = pigment.rgb * (1.0 - 0.36 * shadow - 0.13 * step(slope, -0.25));
        result.rgb = mix(shade, vec3(0.87, 0.94, 1.0), glint);
    } else {
        float near_mass = max(max(left, right), max(above, below));
        // Uma única vizinhança de 3x3. As diagonais fecham a borda das gotas finas.
        if (near_mass < cutoff) {
            float nw = density(texture(TEXTURE, pos - dx - dy));
            float ne = density(texture(TEXTURE, pos + dx - dy));
            float sw = density(texture(TEXTURE, pos - dx + dy));
            float se = density(texture(TEXTURE, pos + dx + dy));
            near_mass = max(max(nw, ne), max(sw, se));
        }
        if (near_mass < cutoff) {
            discard;
        }
        result = vec4(outline_color.rgb, outline_color.a * pigment.a);
    }
    float margin = min(pos.x, 1.0 - pos.x);
    COLOR = vec4(result.rgb, result.a * smoothstep(0.0, 0.07, margin));
}
