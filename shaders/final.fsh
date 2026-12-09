// Eldoria Shaders - Final Fragment Shader
// Tone mapping, color grading, bloom, vignette, gamma correction

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/colorgrading.glsl"
#include "common/utilities.glsl"

VARYING_IN vec2 texcoord;

void main() {
    vec3 color = TEXTURE2D(colortex0, texcoord).rgb;
    
    // Bloom extraction (bright pixels)
    vec3 bloomColor = extractBrightness(color, 0.9);
    
    // Final post-processing
    color = finalPostProcess(color, texcoord, frameTimeCounter, colortex1);
    
    // sRGB output
    color = linearToSrgb(color);
    
    FRAG_OUT_0 = vec4(color, 1.0);
}
