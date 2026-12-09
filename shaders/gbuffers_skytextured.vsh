// Eldoria Shaders - GBuffer Sky Textured Vertex Shader
// Renders sun, moon

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"

VARYING_OUT vec2 texcoord;
VARYING_OUT vec3 viewDir;

void main() {
    gl_Position = ftransform();
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    viewDir = normalize((gl_ModelViewMatrix * gl_Vertex).xyz);
}
