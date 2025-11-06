shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float time;
uniform float wave_strength = 0.02;
uniform vec2 wave_speed = vec2(0.2, 0.1);
uniform vec4 water_color = vec4(0.0, 0.4, 0.7, 0.5);

void fragment() {
    vec2 uv = SCREEN_UV;

    uv.x += sin((uv.y + time * wave_speed.y) * 10.0) * wave_strength;
    uv.y += cos((uv.x + time * wave_speed.x) * 10.0) * wave_strength;

    vec4 screen = texture(screen_texture, uv);

    COLOR = mix(screen, water_color, water_color.a);
}

