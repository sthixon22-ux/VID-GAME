shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform sampler2D detail_color : source_color, filter_nearest, repeat_enable;
uniform vec4 tint : source_color = vec4(1.);
uniform bool path = false;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=world_pos.xz*18./vec2(textureSize(detail_color,0));
 vec3 painted=texture(detail_color,uv).rgb;
 ALBEDO=clamp(painted*tint.rgb,0.,1.);
}
