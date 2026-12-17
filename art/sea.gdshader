shader_type spatial;
uniform vec3 deep : source_color = vec3(.025,.28,.37);
void vertex(){
	VERTEX.y+=.09*sin(VERTEX.x*.8+TIME)+.055*sin(VERTEX.z*1.2+TIME*1.3);
}
void fragment(){
	float a=sin(UV.x*440.+TIME+sin(UV.y*300.))+sin(UV.y*760.-TIME*1.8);
	NORMAL=normalize(NORMAL+vec3(a*.09,.02,cos(UV.x*541.+TIME)*.07));
	float f=pow(1.-max(dot(VIEW,NORMAL),0.),3.);
	ALBEDO=mix(deep,vec3(.35,.8,.92),f)+smoothstep(1.87,2.,a)*.32;
	ROUGHNESS=.18;
	METALLIC=.32;
}
