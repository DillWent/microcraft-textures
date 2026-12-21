#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:globals.glsl>

uniform sampler2D StateSampler;

layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

vec3 encodeFloat24(float v) {
    vec3 enc = vec3(1.0, 255.0, 65025.0) * v;
    enc = fract(enc);
    enc -= enc.yzx * vec3(1.0 / 255.0, 1.0 / 255.0, 0.0);
    return enc;
}

void main() {
    vec4 state = texture(StateSampler, vec2(0.5));

    if (state.a < 0.5) {
        fragColor = vec4(encodeFloat24(GameTime), 1.0);
    } else {
        fragColor = state;
    }
}

