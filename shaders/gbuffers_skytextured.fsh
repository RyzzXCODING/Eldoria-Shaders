// Eldoria Shaders - GBuffer Sky Textured Fragment Shader
// Renders sun and moon disks

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/atmosphere.glsl"

VARYING_IN vec2 texcoord;
VARYING_IN vec3 viewDir;

void main() {
    float sunHeight = getSunHeight();
    
    SkyResult sky = composeSky(
        viewDir,
        vec3(0.0), // worldPos not needed for sun/moon only
        sunHeight,
        sunAngle,
        frameTimeCounter,
        hasSkylight,
        hasCeiling,
        endFlashIntensity
    );
    
    // Only output sun/moon (sky.color already has base sky)
    vec3 sunMoonColor = sky.color - getSkyColor(viewDir, sunHeight);
    
    if (length(sunMoonColor) > 0.001) {
        FRAG_OUT_0 = vec4(sunMoonColor, 1.0);
    } else {
        discard;
    }
}
