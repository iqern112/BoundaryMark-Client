shader_type canvas_item;

uniform vec4 glow_color = vec4(2.0, 1.0, 1.0, 1.0);

uniform float thickness = 1.0;
uniform float softness = 1.0;

void fragment() {
    float alpha = texture(TEXTURE, UV).a;
    float glow = smoothstep(0.0, thickness, thickness - length(UV - vec2(0.5)));
    COLOR = vec4(glow_color.rgb, glow * glow_color.a);
}
