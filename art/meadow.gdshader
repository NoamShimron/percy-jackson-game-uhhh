shader_type spatial;
render_mode cull_disabled;
varying vec3 wp;
uniform bool grass=false;
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(grass) VERTEX.x+=UV.y*.21*sin(wp.x*.66+wp.z*.3+TIME*2.);
}
void fragment(){
	float n=sin(wp.x*1.35+sin(wp.z*1.7))*cos(wp.z*1.31)+.6*sin(wp.z*10.+wp.x*4.);
	ALBEDO=COLOR.rgb*(1.+.09*n+(grass?.35*UV.y:0.));
	ROUGHNESS=.98;
}
