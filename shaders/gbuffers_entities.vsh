// Eldoria Shaders - GBuffer Entities Vertex Shader
// Renders entities (mobs, players, items)

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"

VARYING_OUT vec2 texcoord;
VARYING_OUT vec2 lmcoord;
VARYING_OUT vec3 normal;
VARYING_OUT vec3 viewPos;
VARYING_OUT vec3 worldPos;
VARYING_OUT vec4 glcolor;
VARYING_OUT float depthLinear;

void main() {
    gl_Position = ftransform();
    
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    
    glcolor = gl_Color;
    
    worldPos = (gbufferModelViewInverse * gl_ModelViewMatrix * gl_Vertex).xyz;
    viewPos = (gl_ModelViewMatrix * gl_Vertex).xyz;
    normal = normalize(gl_NormalMatrix * gl_Normal);
    
    depthLinear = -viewPos.z;
}
