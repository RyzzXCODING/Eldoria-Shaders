// Eldoria Shaders - Composite1 Fragment Shader
// Atmospheric effects, volumetric fog, distance fog

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/fog.glsl"
#include "common/atmosphere.glsl"
#include "common/utilities.glsl"

VARYING_IN vec2 texcoord;

void main() {
    vec4 color = TEXTURE2D(colortex0, texcoord);
    vec4 normal = TEXTURE2D(colortex1, texcoord);
    vec4 material = TEXTURE2D(colortex2, texcoord);
    
    vec3 worldPos = reconstructWorldPos(texcoord, TEXTURE2D(depthtex0, texcoord).r);
    float depthLinear = material.a * 100.0;
    
    float sunHeight = getSunHeight();
    
    // Apply atmospheric fog (already done in deferred, but enhance here)
    vec3 foggedColor = applyFog(
        color.rgb,
        depthLinear,
        worldPos.y,
        biome,
        isEyeInWater,
        sunHeight,
        rainStrength
    );
    
    // Volumetric light shafts (simplified)
    #if ENABLE_VOLUMETRIC_FOG
    vec3 viewDir = normalize(worldPos - cameraPosition);
    vec3 lightDir = getSunDir();
    float volFog = calculateVolumetricFog(worldPos, cameraPosition, lightDir, fogDensity * 0.5, 16);
    if (volFog > 0.0) {
        vec3 lightColor = getSunColor(sunHeight, getTwilightFactor());
        foggedColor += lightColor * volFog * getSunIntensity(sunHeight, getTwilightFactor()) * 0.3;
    }
    #endif
    
    FRAG_OUT_0 = vec4(foggedColor, 1.0);
    FRAG_OUT_1 = vec4(0.0);
    FRAG_OUT_2 = vec4(0.0);
    FRAG_OUT_3 = vec4(0.0);
}
