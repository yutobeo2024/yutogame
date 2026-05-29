shader_type canvas_item;
// Màn đỏ Huyết Nhiễm (FR-3.3 / NFR-5): vignette đỏ CHỈ Ở RÌA màn hình. Vùng giữa luôn
// trong veo để gameplay vẫn nhìn được, kể cả khi corruption đầy 100%.

uniform float amount : hint_range(0.0, 1.0) = 0.0;     // = CorruptionManager.get_ratio()
uniform vec3 veil_color : source_color = vec3(0.72, 0.02, 0.05);
uniform float max_alpha : hint_range(0.0, 1.0) = 0.45; // chặn cứng độ đậm tối đa

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 c = UV - vec2(0.5);
	float d = length(c) * 1.35;                     // 0 ở giữa → ~1 ở góc
	// Vignette CHỈ ở rìa — vùng giữa (d<0.55) trong veo dù corruption đầy.
	float vig = smoothstep(0.55, 1.05, d);
	float pulse = 0.90 + 0.10 * sin(TIME * 2.2);    // mạch đập nhẹ

	// Gân máu mờ chỉ bò ở rìa ngoài cùng
	float ang = atan(c.y, c.x);
	float veins = 0.5 + 0.5 * sin(ang * 18.0 + TIME * 0.6);
	veins *= smoothstep(0.75, 1.0, d) * hash(floor(UV * 40.0));

	float a = vig * pulse + veins * 0.15;
	a *= amount;
	// Chặn cứng max_alpha (mặc định 0.45) để vùng rìa không bao giờ tối quá nửa.
	COLOR = vec4(veil_color, clamp(a, 0.0, max_alpha));
}
