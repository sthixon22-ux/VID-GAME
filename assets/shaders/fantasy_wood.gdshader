shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform sampler2D atlas : source_color, filter_nearest, repeat_enable;
uniform vec4 tint : source_color=vec4(1.);
varying vec3 world_pos;
varying vec3 world_normal;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
 vec3 n=abs(world_normal);
 vec2 p=n.y>max(n.x,n.z)?world_pos.xz:n.x>n.z?world_pos.zy:world_pos.xy;
 vec3 grain=texture(atlas,p*18./vec2(textureSize(atlas,0))).rgb;
 float face=n.y>.55?1.:n.x>n.z?.75:.90;
 ALBEDO=clamp(tint.rgb*(.38+grain*.88)*face,0.,1.);
}
