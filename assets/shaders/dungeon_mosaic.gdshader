shader_type spatial;
render_mode cull_disabled;
uniform vec4 base_color : source_color = vec4(.28,.36,.38,1.);
uniform vec4 inset_color : source_color = vec4(.64,.57,.43,1.);
uniform sampler2D stone : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform int motif = 0;
varying vec3 world;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float line(float d,float w){return 1.-smoothstep(w,w+.012,abs(d));}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=world.xz*.5+.5;
 vec2 cell=floor(uv);
 vec2 p=fract(uv)-.5;
 float grid=smoothstep(.465,.495,max(abs(p.x),abs(p.y)));
 float grain=dot(texture(stone,world.xz*.85).rgb,vec3(.3,.59,.11));
 float tone=.85+hash(cell)*.23+grain*.16;
 vec3 stone_color=base_color.rgb*tone;
 float inlay=0.;
 if(motif==0){inlay=line(max(abs(p.x),abs(p.y))-.405,.012);}
 else if(motif==1){inlay=line(abs(p.x)+abs(p.y)-.37,.018);}
 else if(motif==2){inlay=line(length(p)-.31,.014)*step(.38,hash(cell));}
 else if(motif==3){inlay=line(abs(p.x)-.32,.013)+line(abs(p.y)-.32,.013);}
 else if(motif==4){inlay=line(abs(p.x+p.y)-.18,.010)+line(abs(p.x-p.y)-.18,.010);}
 else if(motif==5){inlay=line(length(p)-.31,.014)+line(length(p)-.22,.010);}
 inlay=clamp(inlay,0.,1.)*(1.-grid);
 ALBEDO=mix(stone_color,inset_color.rgb,.58*inlay);
 ALBEDO=mix(ALBEDO,base_color.rgb*.45,grid*.82);
 ROUGHNESS=.85;
}
