shader_type canvas_item;
render_mode unshaded;
// Cada circuito parte da própria cor da lâmpada, inclusive no reflexo.
// A fase pertence ao quarteirão. Mover a câmera não desloca as luzes.
uniform float relogio = 0.0;
uniform float intensidade : hint_range(0.0, 1.0) = 1.0;
varying vec2 mundo;

void vertex() {
 mundo = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment(){
 vec3 c = COLOR.rgb;
 float fonte = max(c.r, c.g);
 float magenta = smoothstep(0.03, 0.34, c.b - c.g);
 float frio = smoothstep(0.03, 0.38, c.g - c.r);
 float mascara = smoothstep(.40,.91,fonte) * smoothstep(.08,.38,fonte - min(c.b,min(c.g,c.r)));
 float x = mundo.x;
 float grupo = x<350.0 ? 0.0 : x<580.0 ? 1.0 : x<940.0 ? 2.0 : x<1216.0 ? 3.0 : x<1440.0 ? 4.0 : x<1844.0 ? 5.0 : x<1980.0 ? 6.0 : x<2340.0 ? 7.0 : x<2556.0 ? 8.0 : x<2692.0 ? 9.0 : 10.0;
 float instante = relogio + grupo*1.71 + frio*0.62;
 float pulso = sin(instante*3.4 + x*.017);
 float acende = smoothstep(.45,.94,sin(x*.075 - relogio*4.1));
 float ciclo = mod(instante, 6.4);
 float falha = (1.0-smoothstep(.044,.107,abs(ciclo-1.66))) + .62*(1.0-smoothstep(.03,.056,abs(ciclo-1.91)));
 float neon = .06 + .21*pulso + .32*acende - .82*falha;
 float lampada = .06 + .10*sin(instante*2.62) + .18*acende;
 float luz = mix(lampada,neon,max(magenta,frio));
 // Lâmpadas sequenciais no contorno da marquise, só sobre as lâmpadas douradas.
 if (x>418.0 && x<575.0 && mundo.y>34.0 && mundo.y<65.0) {
  luz += (1.0-magenta) * (.37*sin(floor(x*.34)*2.094 - relogio*9.0));
 }
 COLOR.rgb = c * (1.0 + mascara*intensidade*luz);
}
