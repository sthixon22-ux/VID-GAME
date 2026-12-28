shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform sampler2D art : source_color, filter_nearest, repeat_enable;
uniform vec4 tint : source_color = vec4(1.);
uniform float texels = 18.;
uniform bool full_color = false;
varying vec3 point_world;
varying vec3 normal_world;
void vertex() {
 point_world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normal_world=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment() {
 vec3 n=abs(normal_world);
 vec2 p= n.y>max(n.x,n.z)?point_world.xz: n.x>n.z?point_world.zy:point_world.xy;
 vec2 image_size=vec2(textureSize(art,0));
 vec3 painted=texture(art,p*texels/image_size).rgb;
 vec3 pigment=full_color?painted*tint.rgb:tint.rgb*(.38+painted*.88);
 float face=n.y>.55?1.:n.x>n.z?.76:.91;
 ALBEDO=clamp(pigment*face,0.,1.);
}
