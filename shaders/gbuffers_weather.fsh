// Eldoria Shaders - GBuffer Weather Fragment Shader
// Renders rain and snow

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"

VARYING_IN vec2 texcoord;
VARYING_IN vec4 glcolor;
VARYING_IN float depthLinear;

void main() {
    vec4 texColor = TEXTURE2D(texture0, texcoord);
    vec4 color = texColor * glcolor;
    
    if (color.a < 0.01) {
        discard;
    }
    
    FRAG_OUT_0 = color;
    FRAG_OUT_1 = vec4(0.0);
    FRAG_OUT_2 = vec4(0.0);
    FRAG_OUT_3 = vec4(0.0, 0.0, depthLinear * 0.01, 0.0);
}
