// Eldoria Shaders - GBuffer Terrain Vertex Shader
// Renders opaque terrain geometry

#version 330 compatibility
#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"

VARYING_OUT vec2 lmcoord;
VARYING_OUT vec2 texcoord;
VARYING_OUT vec3 normal;
VARYING_OUT vec3 viewPos;
VARYING_OUT vec3 worldPos;
VARYING_OUT vec4 glcolor;
VARYING_OUT float depthLinear;

void main() {
    // Standard transform
    gl_Position = ftransform();
    
    // Texture coordinates
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    
    // Color
    glcolor = gl_Color;
    
    // World position
    worldPos = (gbufferModelViewInverse * gl_ModelViewMatrix * gl_Vertex).xyz;
    
    // View position
    viewPos = (gl_ModelViewMatrix * gl_Vertex).xyz;
    
    // Normal in view space
    normal = normalize(gl_NormalMatrix * gl_Normal);
    
    // Linear depth for fog/shadows
    depthLinear = -viewPos.z;
}