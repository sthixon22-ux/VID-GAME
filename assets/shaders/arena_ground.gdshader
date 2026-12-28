shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform sampler2D ground_art : source_color, filter_nearest, repeat_disable;
uniform sampler2D sand_art : source_color, filter_nearest, repeat_disable;
uniform vec4 soil_color : source_color=vec4(.78,.62,.40,1.);
varying vec3 world_pos;
float randp(vec2 x){return fract(sin(dot(x,vec2(127.1,311.7)))*43758.5453);}
float wide_noise(vec2 p){
 vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(randp(i),randp(i+vec2(1.,0.)),f.x),mix(randp(i+vec2(0.,1.)),randp(i+vec2(1.)),f.x),f.y);
}
vec2 atlas_uv(vec2 pos,float grain){
 vec2 p=pos*grain/96.;
 vec2 cell=floor(p),local=fract(p);
 float variant=floor(randp(cell)*4.);
 vec2 off=vec2(mod(variant,2.),floor(variant/2.));
 if(randp(cell+vec2(13.2,7.4))>.5)local.x=1.-local.x;
 if(randp(cell+vec2(7.2,4.1))>.5)local.y=1.-local.y;
 return (clamp(local,vec2(.006),vec2(.994))+off)*.5;
}
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 w=world_pos.xz;
 vec2 uv=atlas_uv(w,19.);
 vec3 grassy=texture(ground_art,uv).rgb;
 vec3 sand=texture(sand_art,uv).rgb;
 float val=dot(sand,vec3(.31,.57,.12));
 vec3 soil=soil_color.rgb*(.71+val*.42);
 // A naturally worn irregular clearing under the combatants, not a grass
 // repeating plane or a perfect circular decorative shape. Scalloped
 // transition and short coherent patches create a believable natural stage.
 vec2 ellipse=(w-vec2(.15,.45))/vec2(5.15,2.45);
 float edge=length(ellipse)+(.5-wide_noise(w*1.4))*.22+(.5-randp(floor(w*16.)))*.055;
 float patch=1.-smoothstep(.75,.97,edge);
 float tone=.95+floor(wide_noise(w*.65)*5.)/4.*.095;
 ALBEDO=clamp(mix(grassy,soil,patch)*tone,0.,1.);
}
