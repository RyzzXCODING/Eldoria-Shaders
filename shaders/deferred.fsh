// Eldoria Shaders - Deferred Lighting Fragment Shader
// Main lighting pass: applies sun/moon lighting, shadows, ambient

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/lighting.glsl"
#include "common/shadows.glsl"
#include "common/fog.glsl"
#include "common/utilities.glsl"

VARYING_IN vec2 texcoord;

void main() {
    // Read G-buffers
    vec4 gbuffer0 = TEXTURE2D(colortex0, texcoord); // Albedo, EntityID
    vec4 gbuffer1 = TEXTURE2D(colortex1, texcoord); // Normal, Roughness
    vec4 gbuffer2 = TEXTURE2D(colortex2, texcoord); // Material, Metallic, AO, Emissive
    vec4 gbuffer3 = TEXTURE2D(colortex3, texcoord); // Lightmap, Depth
    
    // Sky pixels have no geometry - pass through
    if (gbuffer0.a == 0.0 && length(gbuffer0.rgb) < 0.001) {
        FRAG_OUT_0 = vec4(0.0);
        FRAG_OUT_1 = vec4(0.0);
        FRAG_OUT_2 = vec4(0.0);
        FRAG_OUT_3 = vec4(0.0);
        return;
    }
    
    // Decode G-buffer data
    vec3 albedo = gbuffer0.rgb;
    vec3 normal = decodeNormal(gbuffer1.xy);
    float roughness = gbuffer1.w;
    float metallic = gbuffer2.g;
    float ao = gbuffer2.b;
    float emissive = gbuffer2.a;
    vec2 lightmapUV = gbuffer3.rg;
    float depthLinear = gbuffer3.b * 100.0;
    
    // Reconstruct world position
    vec3 worldPos = reconstructWorldPos(texcoord, TEXTURE2D(depthtex0, texcoord).r);
    vec3 viewDir = normalize(worldPos - cameraPosition);
    vec3 viewPos = worldToView(worldPos);
    
    // Lighting calculations
    float sunHeight = getSunHeight();
    float twilightFactor = getTwilightFactor();
    
    vec3 sunDir = getSunDir();
    vec3 moonDir = getMoonDir();
    
    vec3 sunColor = getSunColor(sunHeight, twilightFactor);
    float sunInt = getSunIntensity(sunHeight, twilightFactor) * sunIntensity;
    
    vec3 moonCol = getMoonColor(sunHeight);
    float moonInt = getMoonIntensity(sunHeight);
    
    // Shadow
    float shadow = 1.0;
    if (sunInt > 0.01) {
        shadow = calculateShadow(worldPos, normal, depthLinear);
    }
    
    // Ambient
    vec3 ambient = getAmbientLight(normal, sunHeight) * albedo * ao;
    
    // Direct lighting
    vec3 directSun = calculateDirectionalLight(normal, viewDir, sunDir, sunColor, sunInt, roughness) * albedo * shadow;
    vec3 directMoon = calculateDirectionalLight(normal, viewDir, moonDir, moonCol, moonInt, roughness) * albedo * 0.5;
    
    // Emissive
    vec3 emissiveColor = albedo * emissive;
    
    // Lightmap
    vec4 lightmapColor = TEXTURE2D(lightmap, lightmapUV);
    vec3 lightmapLight = lightmapColor.rgb * vec3(1.0, 0.95, 0.85); // Warm lightmap
    
    // Combine
    vec3 lighting = ambient + directSun + directMoon + emissiveColor + lightmapLight * 0.5;
    
    // Apply fog
    lighting = applyFog(lighting, depthLinear, worldPos.y, biome, isEyeInWater, sunHeight, rainStrength);
    
    // Output to deferred buffers
    // colortex4: Lit color
    // colortex5: Normal (for later passes)
    // colortex6: Material/Depth
    FRAG_OUT_0 = vec4(0.0); // Will be combined in composite
    FRAG_OUT_1 = vec4(normal, roughness);
    FRAG_OUT_2 = vec4(lighting, depthLinear * 0.01);
    FRAG_OUT_3 = vec4(0.0);
    
    // Actually write lighting to colortex4
    FRAG_OUT_4 = vec4(lighting, 1.0);
    FRAG_OUT_5 = vec4(normal, roughness);
    FRAG_OUT_6 = vec4(albedo, depthLinear * 0.01);
    FRAG_OUT_7 = vec4(gbuffer0.a, 0.0, 0.0, 0.0); // Entity ID
}
