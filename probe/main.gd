extends Node2D
## A column of stripes, each painted another way. A stripe that is missing tells what this phone can't do.

const HEAD := "shader_type canvas_item;\n"
var rects: Array[ColorRect] = []
var y := 50.0

func _ready() -> void:
	var l := Label.new()
	l.text = "%s\n%s" % [RenderingServer.get_video_adapter_name().left(48), RenderingServer.get_video_adapter_api_version().left(48)]
	l.add_theme_font_size_override("font_size", 13)
	add_child(l)
	print("PROBE ", l.text.replace("\n", " | "), " | ", Engine.get_architecture_name(), " | ", OS.get_name())
	stripe("1 plain", "")
	stripe("2 constant", "void fragment() { COLOR = vec4(0.0, 1.0, 0.0, 1.0); }")
	stripe("3 uv", "void fragment() { COLOR = vec4(UV, 0.0, 1.0); }")
	stripe("4 uniform default", "uniform float a = 0.8; uniform vec4 b : source_color = vec4(1.0, 0.5, 0.4, 1.0); void fragment() { COLOR = vec4(b.rgb * a, 1.0); }")
	stripe("5 uniform set", "uniform float a = 0.0; uniform vec2 size = vec2(1.0); void fragment() { COLOR = vec4(a, size.x / 500.0, 0.0, 1.0); }")
	stripe("6 fwidth", "void fragment() { vec2 w = fwidth(UV * 60.0); COLOR = vec4(w * 4.0, 1.0, 1.0); }")
	stripe("7 log fract", "void fragment() { float r = log(1.0 + UV.x * 90.0); COLOR = vec4(fract(r), 0.2, 0.6, 1.0); }")
	stripe("8 float array", "uniform vec3 spots[6]; void fragment() { COLOR = vec4(0.9, 0.9, 0.2 + spots[0].z * 0.0, 1.0); }")
	stripe("9 checker file", "", preload("res://checker.gdshader"), 90.0)
	stripe("10 night file", "", preload("res://night.gdshader"), 90.0)
	stripe("11 wipe file", "", preload("res://wipe.gdshader"), 60.0)
	stripe("12 checker, blend off", "render_mode blend_disabled;\n" + preload("res://checker.gdshader").code.replace(HEAD, ""), null, 60.0)

func stripe(text: String, code: String, file: Shader = null, high := 44.0) -> void:
	var r := ColorRect.new()
	r.position = Vector2(170.0, y)
	r.size = Vector2(270.0, high - 6.0)
	r.color = Color.RED if code == "" and file == null else Color.WHITE
	if file != null or code != "":
		var m := ShaderMaterial.new()
		if file == null:
			file = Shader.new()
			file.code = HEAD + code
		m.shader = file
		r.material = m
	add_child(r)
	rects.append(r)
	var l := Label.new()
	l.text = text
	l.position = Vector2(6.0, y + 4.0)
	l.add_theme_font_size_override("font_size", 14)
	add_child(l)
	y += high

func _process(_dt: float) -> void:
	for r in rects:
		if r.material != null:
			r.material.set_shader_parameter("a", 0.9)
			r.material.set_shader_parameter("size", r.size)
			r.material.set_shader_parameter("mid", 100.0)
			r.material.set_shader_parameter("cam", fmod(Time.get_ticks_msec() * 0.05, 184.0))
			r.material.set_shader_parameter("cat", Vector2(130.0, 40.0))
			r.material.set_shader_parameter("middle", Vector2(130.0, 30.0))
			r.material.set_shader_parameter("hole", 24.0)
			r.material.set_shader_parameter("spots", PackedVector3Array([Vector3(200, 40, 46), Vector3(-999, 0, 1), Vector3(-999, 0, 1), Vector3(-999, 0, 1), Vector3(-999, 0, 1), Vector3(-999, 0, 1)]))
