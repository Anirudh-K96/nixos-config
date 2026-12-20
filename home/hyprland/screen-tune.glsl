#version 300 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const float SATURATION = 1.10; // 1.0 = unchanged
const float CONTRAST   = 1.05; // 1.0 = unchanged

void main() {
    vec4 c = texture(tex, v_texcoord);
    float luma = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
    vec3 rgb = mix(vec3(luma), c.rgb, SATURATION);
    rgb = (rgb - 0.5) * CONTRAST + 0.5;
    fragColor = vec4(clamp(rgb, 0.0, 1.0), c.a);
}
