// Eldoria Shaders - Shadow Composite Fragment Shader
// Applies PCF filtering to shadow maps

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/shadows.glsl"

VARYING_IN vec2 texcoord;

void main() {
    // This pass processes shadow maps for filtering
    // Iris handles cascade selection, we just do PCF
    
    // Read shadow depth
    float shadowDepth = TEXTURE2D(depthtex1, texcoord).r;
    
    // PCF filter
    float filteredDepth = shadowDepth;
    #if ENABLE_SOFT_SHADOWS_RUNTIME
    float texelSize = 1.0 / shadowMapResolution;
    
    for (int i = 0; i < 4; i++) {
        vec2 offset = PCF_OFFSETS_4[i] * texelSize * shadowSoftness * 0.5;
        filteredDepth += TEXTURE2D(depthtex1, texcoord + offset).r;
    }
    
    filteredDepth /= 5.0; // Original + 4 samples
    #endif
    
    // Write back filtered depth
    FRAG_OUT_0 = vec4(filteredDepth);
    FRAG_OUT_1 = vec4(0.0);
    FRAG_OUT_2 = vec4(0.0);
    FRAG_OUT_3 = vec4(0.0);
}
