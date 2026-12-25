shader_type canvas_item;
// A circle that closes on the cat and opens again on the next scene.
uniform vec2 size = vec2(450.0, 900.0);
uniform vec2 middle = vec2(225.0, 600.0);
uniform float hole = 1200.0;
uniform vec4 ink : source_color = vec4(0.165, 0.102, 0.243, 1.0);

void fragment() {
	float d = distance(UV * size, middle);
	COLOR = vec4(ink.rgb, smoothstep(hole - 1.0, hole + 1.0, d));
}
