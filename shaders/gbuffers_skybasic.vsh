// Eldoria Shaders - GBuffer Sky Basic Vertex Shader
// Renders sky dome

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"

VARYING_OUT vec3 viewDir;
VARYING_OUT vec3 worldPos;

void main() {
    // Sky is rendered as a large sphere/cube
    gl_Position = ftransform();
    
    worldPos = (gbufferModelViewInverse * gl_ModelViewMatrix * gl_Vertex).xyz;
    viewDir = normalize((gl_ModelViewMatrix * gl_Vertex).xyz);
}
