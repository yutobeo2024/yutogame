shader_type canvas_item;
// Viền sáng quanh nhân vật để nổi trên nền tối Gothic.
render_mode unshaded;

uniform vec4 outline_color : source_color = vec4(0.96, 0.92, 0.85, 1.0);
uniform float outline_width : hint_range(0.0, 12.0) = 5.0;
uniform float alpha_threshold : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	if (col.a > alpha_threshold) {
		COLOR = col;
	} else {
		vec2 ps = TEXTURE_PIXEL_SIZE * outline_width;
		float m = 0.0;
		m = max(m, texture(TEXTURE, UV + vec2( ps.x, 0.0)).a);
		m = max(m, texture(TEXTURE, UV + vec2(-ps.x, 0.0)).a);
		m = max(m, texture(TEXTURE, UV + vec2(0.0,  ps.y)).a);
		m = max(m, texture(TEXTURE, UV + vec2(0.0, -ps.y)).a);
		m = max(m, texture(TEXTURE, UV + vec2( ps.x,  ps.y)).a);
		m = max(m, texture(TEXTURE, UV + vec2(-ps.x, -ps.y)).a);
		m = max(m, texture(TEXTURE, UV + vec2( ps.x, -ps.y)).a);
		m = max(m, texture(TEXTURE, UV + vec2(-ps.x,  ps.y)).a);
		if (m > alpha_threshold) {
			COLOR = vec4(outline_color.rgb, outline_color.a);
		} else {
			COLOR = vec4(0.0);
		}
	}
}
