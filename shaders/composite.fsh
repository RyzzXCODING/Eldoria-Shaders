// Eldoria Shaders - Composite Fragment Shader
// Water rendering, underwater effects

#version 330 compatibility
#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/water.glsl"
#include "common/fog.glsl"
#include "common/utilities.glsl"

VARYING_IN vec2 texcoord;

void main() {
    // Read deferred buffers
    vec4 deferredColor = TEXTURE2D(colortex4, texcoord);
    vec4 deferredNormal = TEXTURE2D(colortex5, texcoord);
    vec4 deferredMaterial = TEXTURE2D(colortex6, texcoord);
    vec4 deferredEntity = TEXTURE2D(colortex7, texcoord);
    
    vec3 color = deferredColor.rgb;
    vec3 normal = deferredNormal.xyz;
    float roughness = deferredNormal.w;
    vec3 albedo = deferredMaterial.rgb;
    float depthLinear = deferredMaterial.a * 100.0;
    float entityID = deferredEntity.r;
    
    // Check if underwater
    bool underwater = isEyeInWater > 0;
    float sunHeight = getSunHeight();
    
    // Water rendering - use renderStage to detect water geometry
    // renderStage == RENDER_STAGE_WATER (2) for water
    if (renderStage == RENDER_STAGE_WATER) {
        vec3 viewDir = normalize(reconstructWorldPos(texcoord, TEXTURE2D(depthtex0, texcoord).r) - cameraPosition);
        vec3 worldPos = reconstructWorldPos(texcoord, TEXTURE2D(depthtex0, texcoord).r);
        
        WaterResult water = calculateWater(
            worldPos,
            viewDir,
            frameTimeCounter,
            biome,
            sunHeight,
            depthLinear
        );
        
        color = water.color;
        normal = water.normal;
    }
    
    // Underwater post-process
    if (underwater) {
        color = applyUnderwaterEffect(color, depthLinear, frameTimeCounter);
    }
    
    FRAG_OUT_0 = vec4(color, 1.0);
    FRAG_OUT_1 = vec4(normal, roughness);
    FRAG_OUT_2 = vec4(albedo, depthLinear * 0.01);
    FRAG_OUT_3 = vec4(0.0);
}