// Eldoria Shaders - Shadow Fragment Shader
// Outputs depth and colored shadows

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/water.glsl"

VARYING_IN vec4 shadowCoord[4];

void main() {
    // Alpha test for cutout geometry
    vec4 texColor = TEXTURE2D(texture0, (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy);
    
    if (texColor.a < alphaTestRef) {
        discard;
    }
    
    // Output depth to all cascades (handled by Iris)
    // Colored shadows for stained glass, etc.
    FRAG_OUT_0 = vec4(texColor.rgb, 1.0);
}
