// Eldoria Shaders - GBuffer Clouds Fragment Shader
// Renders cloud layer with atmospheric shading

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/atmosphere.glsl"

VARYING_IN vec2 texcoord;
VARYING_IN vec3 viewDir;
VARYING_IN vec3 worldPos;

void main() {
    float sunHeight = getSunHeight();
    vec3 clouds = renderClouds(viewDir, worldPos, sunHeight, frameTimeCounter);
    
    if (length(clouds) < 0.01) {
        discard;
    }
    
    FRAG_OUT_0 = vec4(clouds, 1.0);
    FRAG_OUT_1 = vec4(0.0);
    FRAG_OUT_2 = vec4(0.0);
    FRAG_OUT_3 = vec4(0.0);
}
