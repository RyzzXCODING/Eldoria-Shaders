// Eldoria Shaders - GBuffer Water Fragment Shader
// Outputs water data to G-buffers

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/water.glsl"
#include "common/utilities.glsl"

VARYING_IN vec2 texcoord;
VARYING_IN vec2 lmcoord;
VARYING_IN vec3 normal;
VARYING_IN vec3 viewPos;
VARYING_IN vec3 worldPos;
VARYING_IN vec4 glcolor;
VARYING_IN float depthLinear;
VARYING_IN vec2 waveOffset;

void main() {
    vec4 texColor = TEXTURE2D(texture0, texcoord);
    vec4 lightmapColor = TEXTURE2D(lightmap, lmcoord);
    
    // Water base color (will be enhanced in composite)
    vec3 albedo = texColor.rgb * glcolor.rgb;
    
    // Use animated normal
    vec3 finalNormal = normal;
    vec2 encodedNormal = encodeNormal(finalNormal);
    
    // Water material properties
    float roughness = 0.02; // Very smooth
    float metallic = 0.0;
    float ao = 1.0;
    float emissive = 0.0;
    
    // Alpha based on water transparency setting
    float alpha = waterTransparency;
    
    // Store water depth in alpha of colortex2
    float waterDepth = 1.0; // Would be calculated from depth difference
    
    FRAG_OUT_0 = vec4(albedo, alpha);
    FRAG_OUT_1 = vec4(encodedNormal, roughness);
    FRAG_OUT_2 = vec4(waterDepth, metallic, ao, emissive);
    FRAG_OUT_3 = vec4(lightmapColor.rg, depthLinear * 0.01, 0.0);
}
