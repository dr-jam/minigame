shader_type canvas_item;

uniform sampler2D viewport_tex;

void fragment() {
	// create circle mask
	vec2 uv = UV * 2.0 - 1.0;
	float r = length(uv);
	if (r < 1.0) {
		// viewport
		COLOR = texture(viewport_tex, UV);
	} else {
		// transparent
		COLOR = vec4(0.0, 0.0, 0.0, 0.0);
	}
}
