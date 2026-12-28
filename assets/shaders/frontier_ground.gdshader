shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform sampler2D detail : source_color, filter_nearest, repeat_disable;
uniform vec4 tint : source_color = vec4(1.);
uniform float grain_scale = 18.;
uniform bool ribbon_mode = false;
varying vec3 world_pos;
float randp(vec2 x){return fract(sin(dot(x,vec2(127.1,311.7)))*43758.5453);}
float wide_noise(vec2 p){
 vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(randp(i),randp(i+vec2(1.,0.)),f.x),mix(randp(i+vec2(0.,1.)),randp(i+vec2(1.)),f.x),f.y);
}
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 // An atlas provides four different handpainted 96×96 regions per biome.
 // Select and mirror by stable world coordinates, not one obvious repeat.
 vec2 p=world_pos.xz*grain_scale/(vec2(textureSize(detail,0))*.5);
 vec2 cell=floor(p),local=fract(p);
 float variant=floor(randp(cell)*4.);
 vec2 off=vec2(mod(variant,2.),floor(variant/2.));
 if(randp(cell+vec2(13.2,7.4))>.5)local.x=1.-local.x;
 if(randp(cell+vec2(7.2,4.1))>.5)local.y=1.-local.y;
 vec2 uv=(clamp(local,vec2(.006),vec2(.994))+off)*.5;
 vec3 paint=texture(detail,uv).rgb;
 // Gentle coherent irregular grassy patches, independent of tile borders.
 float broad=floor(wide_noise(world_pos.xz*.17)*6.)/5.;
 float shade=.91+broad*.16;
 if(ribbon_mode){
  float across=min(UV.x,1.-UV.x);
  float scallop=.012+randp(floor(world_pos.xz*8.))*.038;
  if(across<scallop)discard;
  shade*=mix(.87,1.,smoothstep(.035,.105,across));
 }
 ALBEDO=clamp(paint*tint.rgb*shade,0.,1.);
}
