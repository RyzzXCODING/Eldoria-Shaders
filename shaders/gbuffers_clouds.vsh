// Eldoria Shaders - GBuffer Clouds Vertex Shader
// Renders cloud layer

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"

VARYING_OUT vec2 texcoord;
VARYING_OUT vec3 viewDir;
VARYING_OUT vec3 worldPos;

void main() {
    gl_Position = ftransform();
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    worldPos = (gbufferModelViewInverse * gl_ModelViewMatrix * gl_Vertex).xyz;
    viewDir = normalize((gl_ModelViewMatrix * gl_Vertex).xyz);
}
