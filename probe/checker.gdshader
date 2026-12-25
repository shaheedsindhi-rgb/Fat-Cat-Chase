shader_type canvas_item;
// A tiled floor in perspective, with smooth edges.
uniform vec2 size = vec2(450.0, 310.0);
uniform float mid = 117.0;
uniform float cam = 0.0;
uniform vec4 light : source_color = vec4(1.0, 0.957, 0.867, 1.0);
uniform vec4 dark : source_color = vec4(1.0, 0.518, 0.408, 1.0);
uniform vec4 lip : source_color = vec4(0.949, 0.851, 0.682, 1.0);

void fragment() {
	vec2 at = UV * size;
	float x = (cam + (at.x - mid) / (1.0 + at.y * 0.0034)) / 92.0;
	float row = log(1.0 + at.y * 0.021) / log(1.42);
	vec2 p = vec2(x, row);
	vec2 w = max(fwidth(p), vec2(0.0001));
	vec2 i = 2.0 * (abs(fract((p - 0.5 * w) * 0.5) - 0.5) - abs(fract((p + 0.5 * w) * 0.5) - 0.5)) / w;
	vec3 c = mix(light.rgb, dark.rgb, 0.5 - 0.5 * i.x * i.y);
	c = mix(c, lip.rgb, step(at.y, 4.0));
	c = mix(c, vec3(0.353, 0.078, 0.196), 0.34 * UV.y);
	COLOR = vec4(c, 1.0);
}
