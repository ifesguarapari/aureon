shader_type canvas_item;
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 uv = UV;
	vec2 world_uv = (UV * vec2(244.0, 356.0) + vec2(695.0, 274.0)) / vec2(960.0, 740.0);
	uv.x += sin(world_uv.y * 85.0 + TIME * 1.5) * 0.0039 * strength;
	vec4 water = texture(TEXTURE, uv);
	float caustic = sin(world_uv.x * 120.0 - world_uv.y * 90.0 + TIME * 1.8);
	water.rgb += vec3(0.025, 0.04, 0.03) * caustic * strength;
	COLOR = water * COLOR;
}
