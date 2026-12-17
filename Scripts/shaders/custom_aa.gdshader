// myshader.gdshader

shader_type canvas_item;
uniform vec4 modulate_color = vec4(1.0,1.0,1.0,1.0);

#include "my_aa.gdshaderinc"

void fragment() {
	//vec2 p = my_aa(UV, TEXTURE_PIXEL_SIZE, fwidth(UV));
	vec2 p;
	float a = COLOR.a;
	MY_AA(p, UV, TEXTURE_PIXEL_SIZE);
	
	COLOR = texture(TEXTURE, p);
	COLOR *= modulate_color;
	COLOR.a = a; //asi no se ignora el alfa del modulate pero igual si se ignora el color, habria que ver si es necesario que no se olvide
}