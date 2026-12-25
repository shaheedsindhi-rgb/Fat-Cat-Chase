shader_type canvas_item;
// Lights out: dark everywhere except round the cat, along its torch, and a
// faint glow on each mouse.
uniform vec2 size = vec2(450.0, 900.0);
uniform vec2 cat = vec2(117.0, 540.0);
uniform float dir = 1.0;
uniform vec3 spots[6];

void fragment() {
	vec2 at = UV * size;
	float light = 1.0 - smoothstep(40.0, 155.0, distance(at, cat));
	vec2 d = at - cat;
	float ahead = d.x * dir;
	float wide = 14.0 + ahead * 0.42;
	float torch = smoothstep(0.0, 40.0, ahead) * (1.0 - smoothstep(180.0, 390.0, ahead)) * (1.0 - smoothstep(wide * 0.6, wide, abs(d.y + ahead * 0.06)));
	light = max(light, torch * 0.95);
	for (int i = 0; i < 6; i++) {
		light = max(light, 0.5 * (1.0 - smoothstep(spots[i].z * 0.3, spots[i].z, distance(at, spots[i].xy))));
	}
	COLOR = vec4(0.055, 0.031, 0.133, 0.93 * (1.0 - light));
}
