shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform vec4 base_color : source_color = vec4(1.);
uniform vec4 inset_color : source_color = vec4(1.);
uniform sampler2D stone : source_color,filter_nearest,repeat_enable;
uniform sampler2D floor_atlas : source_color,filter_nearest,repeat_disable;
uniform int motif = 0;
varying vec3 world;
float hash_cell(vec2 p){
 return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 // Each real floor cell is still two world units. Four softly weathered
 // flagstone arrangements are selected by world cell; the former giant
 // leaf/repeated regional emblems are no longer rendered underfoot.
 vec2 q=world.xz*.5+.5;
 vec2 cell=floor(q);
 vec2 f=fract(q);
 float variant=floor(hash_cell(cell)*4.);
 vec2 off=vec2(mod(variant,2.),floor(variant/2.));
 if(hash_cell(cell+vec2(2.7,3.9))>.50)f.x=1.-f.x;
 if(hash_cell(cell+vec2(5.3,1.6))>.50)f.y=1.-f.y;
 vec2 uv=(clamp(f,vec2(.0105),vec2(.9895))+off)*.5;
 vec3 paint=texture(floor_atlas,uv).rgb;
 vec3 toning=mix(vec3(.95),base_color.rgb,.12);
 ALBEDO=paint*toning*(.94+hash_cell(cell+vec2(9.7,8.5))*.10);
}
