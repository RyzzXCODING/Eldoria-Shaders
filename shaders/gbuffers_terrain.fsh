// Eldoria Shaders - GBuffer Terrain Fragment Shader
// Outputs albedo, normal, material data to G-buffers

#version 330 compatibility
#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/utilities.glsl"

VARYING_IN vec2 lmcoord;
VARYING_IN vec2 texcoord;
VARYING_IN vec3 normal;
VARYING_IN vec3 viewPos;
VARYING_IN vec3 worldPos;
VARYING_IN vec4 glcolor;
VARYING_IN float depthLinear;

// G-Buffer outputs
// colortex0: Albedo (RGB), Entity ID (A)
// colortex1: Normal (RGB), Roughness (A)
// colortex2: Material ID (R), Metallic (G), AO (B), Emissive (A)
// colortex3: Lightmap (RG), Depth (B), Unused (A)

void main() {
    // Sample textures
    vec4 texColor = TEXTURE2D(texture0, texcoord);
    vec4 lightmapColor = TEXTURE2D(lightmap, lmcoord);
    
    // Alpha test for cutout geometry
    if (texColor.a < alphaTestRef) {
        discard;
    }
    
    // Albedo with vertex color
    vec3 albedo = texColor.rgb * glcolor.rgb;
    
    // Normal mapping (if available)
    vec3 finalNormal = normal;
    #ifdef NORMAL_MAP
    vec3 normalMap = TEXTURE2D(normalmap, texcoord).rgb * 2.0 - 1.0;
    // Perturb normal (simplified - would need TBN matrix)
    finalNormal = normalize(finalNormal + normalMap * 0.5);
    #endif
    
    // Encode normal for G-buffer
    vec2 encodedNormal = encodeNormal(finalNormal);
    
    // Material properties (default values)
    float roughness = 0.9; // Most blocks are rough
    float metallic = 0.0;
    float ao = 1.0;
    float emissive = 0.0;
    
    // Check for special blocks via entity color or render stage
    // (In practice, would use block.properties)
    if (entityColor.r > 0.5) {
        // Custom block properties could go here
    }
    
    // Output to G-buffers
    FRAG_OUT_0 = vec4(albedo, float(entityId) / 65535.0);
    FRAG_OUT_1 = vec4(encodedNormal, roughness);
    FRAG_OUT_2 = vec4(0.0, metallic, ao, emissive);
    FRAG_OUT_3 = vec4(lightmapColor.rg, depthLinear * 0.01, 0.0);
}