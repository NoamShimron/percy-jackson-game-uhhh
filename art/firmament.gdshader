shader_type sky;
uniform vec3 zenith : source_color = vec3(.14,.39,.66);
uniform vec3 horizon : source_color = vec3(.95,.72,.52);
float hash(vec2 p) {return fract(sin(dot(p,vec2(13.417,72.81)))*4354.435);}
float clouds(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void sky(){
	vec3 ray=EYEDIR;
	float y=max(ray.y,0.);
	vec3 color=mix(horizon,zenith,smoothstep(-.1,.58,y));
	vec2 p=ray.xz/(y+.08)*2.+TIME*.026;
	float density=clouds(p)*.58+clouds(p*2.2)*.31+clouds(p*5.7)*.18;
	color=mix(color,vec3(1.,.89,.79),smoothstep(.55,.72,density)*smoothstep(.0,.19,y)*.84);
	float sun=max(dot(ray,normalize(vec3(-.46,.31,-1.))),0.);
	COLOR=color+vec3(1.,.69,.3)*(pow(sun,55.)*.62+smoothstep(.998,.999,sun)*2.);
}
