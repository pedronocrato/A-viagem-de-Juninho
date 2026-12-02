shader_type spatial;
uniform vec4 cor : source_color;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 float trama=sin(pos.y*1100.0)*sin((pos.x+pos.z)*1000.0);
 ALBEDO=cor.rgb*(0.96+0.04*trama);
 ROUGHNESS=0.88;
}
