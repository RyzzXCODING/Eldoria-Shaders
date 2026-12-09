// Eldoria Shaders - GBuffer Weather Vertex Shader
// Renders rain/snow particles

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"

VARYING_OUT vec2 texcoord;
VARYING_OUT vec4 glcolor;
VARYING_OUT float depthLinear;

void main() {
    gl_Position = ftransform();
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    glcolor = gl_Color;
    
    vec3 viewPos = (gl_ModelViewMatrix * gl_Vertex).xyz;
    depthLinear = -viewPos.z;
}
