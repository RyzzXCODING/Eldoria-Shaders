// Eldoria Shaders - GBuffer Sky Basic Fragment Shader
// Renders base sky color

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/atmosphere.glsl"

VARYING_IN vec3 viewDir;
VARYING_IN vec3 worldPos;

void main() {
    float sunHeight = getSunHeight();
    
    SkyResult sky = composeSky(
        viewDir,
        worldPos,
        sunHeight,
        sunAngle,
        frameTimeCounter,
        hasSkylight,
        hasCeiling,
        endFlashIntensity
    );
    
    FRAG_OUT_0 = vec4(sky.color, 1.0);
    FRAG_OUT_1 = vec4(0.0);
    FRAG_OUT_2 = vec4(0.0);
    FRAG_OUT_3 = vec4(0.0);
}
