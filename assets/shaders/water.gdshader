shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform vec3 deep_color : source_color = vec3(0.12,0.40,0.48);
uniform vec3 shallow_color : source_color = vec3(0.32,0.73,0.74);
varying vec3 world_pos;
float seed(vec2 a){return fract(sin(dot(a,vec2(127.1,311.7)))*43758.5453);}
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 pixel=floor(world_pos.xz*20.);
 vec2 cell=floor(pixel/vec2(19.,9.));
 vec2 q=mod(pixel,vec2(19.,9.));
 float drift=floor(TIME*2.);
 float offset=floor(seed(cell)*12.+drift);
 float wave=sin((pixel.x+floor(pixel.y/9.)*3.+drift)*.18)*.5+.5;
 vec3 base=mix(deep_color,shallow_color,.38+floor(wave*3.)*.10);
 bool streak=(q.y==2. || q.y==3.) && mod(q.x+offset,19.)<5.+floor(seed(cell+vec2(4.))*6.);
 bool glint=q.y==2. && mod(q.x+offset,19.)<3.;
 ALBEDO=streak?mix(base,shallow_color,.50):base;
 if(glint)ALBEDO=mix(shallow_color,vec3(.78,.95,.89),.40);
}
