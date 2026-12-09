// Eldoria Shaders - Shadow Vertex Shader
// Renders scene from light perspective for shadow mapping

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"

VARYING_OUT vec4 shadowCoord[4];

void main() {
    vec4 vertex = gl_Vertex;
    
    // Apply wave displacement for water in shadow pass
    if (renderStage == RENDER_STAGE_WATER) {
        vec2 worldXZ = (gbufferModelViewInverse * gl_ModelViewMatrix * vertex).xz;
        vec2 slopes = calculateWaterWaves(worldXZ, frameTimeCounter);
        vertex.y += slopes.x * 0.5 + slopes.y * 0.5;
    }
    
    // Calculate shadow coordinates for all cascades
    for (int i = 0; i < 4; i++) {
        shadowCoord[i] = shadowMatrix[i] * vec4(vertex.xyz, 1.0);
    }
    
    gl_Position = shadowCoord[0]; // Primary cascade for clipping
}
