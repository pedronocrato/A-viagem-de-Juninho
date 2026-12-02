shader_type spatial;
uniform vec4 cor_base : source_color = vec4(0.5,0.5,0.6,1.0);
varying vec3 mundo;
void vertex(){mundo = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 uv = mundo.xz / 1.5;
 vec2 f = fract(uv);
 float borda = max(step(0.975,f.x),step(0.975,f.y));
 float variacao = fract(sin(dot(floor(uv),vec2(12.9898,78.233))) * 43758.5453);
 ALBEDO = mix(cor_base.rgb * (0.86 + variacao * 0.16), cor_base.rgb * 0.55, borda);
 ROUGHNESS = 0.88;
}
