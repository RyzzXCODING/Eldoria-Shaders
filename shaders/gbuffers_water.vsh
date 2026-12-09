// Eldoria Shaders - GBuffer Water Vertex Shader
// Renders water with wave displacement

#include "lib/compatibility.glsl"
#include "lib/settings.glsl"
#include "lib/uniforms.glsl"
#include "lib/math.glsl"
#include "common/water.glsl"

VARYING_OUT vec2 texcoord;
VARYING_OUT vec2 lmcoord;
VARYING_OUT vec3 normal;
VARYING_OUT vec3 viewPos;
VARYING_OUT vec3 worldPos;
VARYING_OUT vec4 glcolor;
VARYING_OUT float depthLinear;
VARYING_OUT vec2 waveOffset;

void main() {
    // Base transform
    vec4 vertex = gl_Vertex;
    
    // Apply wave displacement to vertex
    vec2 worldXZ = (gbufferModelViewInverse * gl_ModelViewMatrix * vertex).xz;
    vec2 slopes = calculateWaterWaves(worldXZ, frameTimeCounter);
    vertex.y += slopes.x * 0.5 + slopes.y * 0.5; // Approximate height
    
    waveOffset = slopes;
    
    gl_Position = gl_ModelViewProjectionMatrix * vertex;
    
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    
    worldPos = (gbufferModelViewInverse * gl_ModelViewMatrix * vertex).xyz;
    viewPos = (gl_ModelViewMatrix * vertex).xyz;
    
    // Calculate animated normal
    normal = calculateWaterNormal(worldXZ, frameTimeCounter);
    normal = normalize(gl_NormalMatrix * normal);
    
    depthLinear = -viewPos.z;
}
