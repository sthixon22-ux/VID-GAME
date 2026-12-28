shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform vec4 base_color : source_color = vec4(1.);
uniform vec4 inset_color : source_color = vec4(1.);
uniform sampler2D stone : source_color,filter_nearest,repeat_enable;
uniform int motif = 0;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 // Cells have exactly two world units. The one-pixel grout remains aligned
 // between actual adjacent cells, including after reloading a dungeon.
 vec3 paint=texture(stone,world.xz*.5+.5).rgb;
 ALBEDO=paint*mix(vec3(1.),base_color.rgb,.17);
}
