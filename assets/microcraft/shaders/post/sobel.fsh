#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:globals.glsl>

layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

uniform sampler2D InSampler;

layout(std140) uniform SobelConfig {
    float SobelThreshold;
};


void main() {
    float sobelThresholdSquared = SobelThreshold * SobelThreshold;

    vec2 texelSize = 1.0 / vec2(textureSize(InSampler, 0));

    // Neighbouring pixels
    vec3 pxl_TL = texture(InSampler, texCoord + vec2(-1.0, -1.0) * texelSize).rgb;
    vec3 pxl_TM = texture(InSampler, texCoord + vec2(0.0, -1.0) * texelSize).rgb;
    vec3 pxl_TR = texture(InSampler, texCoord + vec2(1.0, -1.0) * texelSize).rgb;

    vec3 pxl_ML = texture(InSampler, texCoord + vec2(-1.0, 0.0) * texelSize).rgb;
    vec3 pxl_MR = texture(InSampler, texCoord + vec2(1.0, 0.0) * texelSize).rgb;

    vec3 pxl_BL = texture(InSampler, texCoord + vec2(-1.0, 1.0) * texelSize).rgb;
    vec3 pxl_BM = texture(InSampler, texCoord + vec2(0.0, 1.0) * texelSize).rgb;
    vec3 pxl_BR = texture(InSampler, texCoord + vec2(1.0, 1.0) * texelSize).rgb;

    // Calculate gradients
    vec3 totalHorizontal =
        pxl_TL * -1.0 + pxl_TR * 1.0 +
        pxl_ML * -2.0 + pxl_MR * 2.0 +
        pxl_BL * -1.0 + pxl_BR * 1.0;

    vec3 totalVertical =
        pxl_TL * -1.0 + pxl_TM * -2.0 + pxl_TR * -1.0 +
        pxl_BL * 1.0 + pxl_BM * 2.0 + pxl_BR * 1.0;

    vec3 fullGradientSquared = totalHorizontal * totalHorizontal + totalVertical * totalVertical;

    float highestSquaredGradient = max(max(fullGradientSquared.r, fullGradientSquared.g), fullGradientSquared.b);

    if (highestSquaredGradient >= sobelThresholdSquared) {
        fragColor = vec4(vec3(1.0), texture(InSampler, texCoord).a);
    } else {
        fragColor = vec4(vec3(0.0), texture(InSampler, texCoord).a);
    }
}