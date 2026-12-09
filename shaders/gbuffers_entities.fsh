// Eldoria Shaders - GBuffer Entities Fragment Shader
// Outputs entity data to G-buffers

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/utilities.glsl"

VARYING_IN vec2 texcoord;
VARYING_IN vec2 lmcoord;
VARYING_IN vec3 normal;
VARYING_IN vec3 viewPos;
VARYING_IN vec3 worldPos;
VARYING_IN vec4 glcolor;
VARYING_IN float depthLinear;

void main() {
    vec4 texColor = TEXTURE2D(texture0, texcoord);
    vec4 lightmapColor = TEXTURE2D(lightmap, lmcoord);
    
    // Alpha test
    if (texColor.a < alphaTestRef) {
        discard;
    }
    
    vec3 albedo = texColor.rgb * glcolor.rgb * entityColor.rgb;
    
    vec3 finalNormal = normal;
    vec2 encodedNormal = encodeNormal(finalNormal);
    
    // Entities have slightly different material properties
    float roughness = 0.7;
    float metallic = 0.0;
    float ao = 1.0;
    float emissive = 0.0;
    
    // Check for glowing entities (spectral arrows, enderman eyes, etc.)
    if (renderStage == 13) { // gbuffers_entities_glowing
        emissive = 1.0;
        albedo *= 1.5;
    }
    
    // Spider/enderman eyes
    if (renderStage == 14) { // gbuffers_spidereyes
        emissive = 1.0;
        albedo = vec3(1.0, 0.2, 0.1);
    }
    
    FRAG_OUT_0 = vec4(albedo, float(entityId) / 65535.0);
    FRAG_OUT_1 = vec4(encodedNormal, roughness);
    FRAG_OUT_2 = vec4(0.0, metallic, ao, emissive);
    FRAG_OUT_3 = vec4(lightmapColor.rg, depthLinear * 0.01, 0.0);
}
