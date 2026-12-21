#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:globals.glsl>

layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

uniform sampler2D TimerSampler;
uniform sampler2D InSampler;
uniform sampler2D SobelSampler;
uniform sampler2D DepthSampler;

const float DURATION = 1.0;
const vec4 BLANK_COLOR = vec4(0.0);

float decodeFloat24(vec3 rgb) {
    return dot(rgb, vec3(1.0, 1.0 / 255.0, 1.0 / 65025.0));
}

float adjustDepth(float depth) {
    return clamp(depth*10, 0.0, 1.0);
}

void main() {
    float startTime = decodeFloat24(texture(TimerSampler, vec2(0.5)).rgb);
    float elapsedSeconds = DURATION - fract(GameTime - startTime) * 1200.0;

    float depth = adjustDepth(texture(DepthSampler, texCoord).r);
    vec4 originalColor = texture(InSampler, texCoord);

    if (elapsedSeconds > DURATION * 0.5) {
        // FADE BLANK BY DEPTH
        if (depth <= ((elapsedSeconds-DURATION*0.5) / DURATION)) {
            fragColor = BLANK_COLOR;
        } else {
            fragColor = texture(SobelSampler, texCoord);
        }

    } else {
        // FADE SOBEL BY DEPTH
        if (depth <= (elapsedSeconds / DURATION)) {
            fragColor = texture(SobelSampler, texCoord);
        } else {
            fragColor = originalColor;
        }

    }
}