#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:globals.glsl>

layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

uniform sampler2D ImageSampler;

layout(std140) uniform SamplerInfo {
    vec2 OutSize;
    vec2 ImageSize;
};

void main() {
    vec2 correctedCoord = vec2(texCoord.x, 1-texCoord.y);

    fragColor = texture(ImageSampler, correctedCoord);
}