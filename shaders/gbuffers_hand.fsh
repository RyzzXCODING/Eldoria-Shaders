// Eldoria Shaders - GBuffer Hand Fragment Shader
// Renders held items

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
    
    if (texColor.a < alphaTestRef) {
        discard;
    }
    
    vec3 albedo = texColor.rgb * glcolor.rgb;
    vec2 encodedNormal = encodeNormal(normal);
    
    float roughness = 0.5;
    float metallic = 0.0;
    float ao = 1.0;
    float emissive = 0.0;
    
    // Check for glowing items (enchanted, etc.)
    if (entityColor.r > 0.5) {
        emissive = entityColor.r;
    }
    
    FRAG_OUT_0 = vec4(albedo, float(entityId) / 65535.0);
    FRAG_OUT_1 = vec4(encodedNormal, roughness);
    FRAG_OUT_2 = vec4(0.0, metallic, ao, emissive);
    FRAG_OUT_3 = vec4(lightmapColor.rg, depthLinear * 0.01, 0.0);
}
