// Eldoria Shaders - Uniforms
// Centralized uniform declarations for all shader stages

#ifndef ELDORIA_UNIFORMS_GLSL
#define ELDORIA_UNIFORMS_GLSL

// ============================================================================
// CAMERA & PLAYER
// ============================================================================
uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;
uniform vec3 cameraPositionFract;
uniform vec3 cameraPositionInt;
uniform float eyeAltitude;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform float sunAngle;
uniform float shadowAngle;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferPreviousModelView;
uniform mat4 gbufferPreviousProjection;
uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;
uniform mat4 shadowProjection;
uniform mat4 shadowProjectionInverse;
uniform float near;
uniform float far;
uniform float aspectRatio;
uniform ivec2 viewSize;

// ============================================================================
// WORLD & WEATHER
// ============================================================================
uniform float worldTime;
uniform int worldDay;
uniform float rainStrength;
uniform float wetness;
uniform float thunderStrength;
uniform int moonPhase;
uniform vec3 fogColor;
uniform vec3 skyColor;
uniform float fogDensity;
uniform float fogStart;
uniform float fogEnd;
uniform int fogMode;
uniform int fogShape;
uniform float cloudHeight;
uniform bool hasSkylight;
uniform bool hasCeiling;
uniform float ambientLight;
uniform int biome;
uniform int biome_category;
uniform int biome_precipitation;
uniform float rainfall;
uniform float temperature;

// ============================================================================
// PLAYER STATUS
// ============================================================================
uniform int isEyeInWater;
uniform float blindness;
uniform float darknessFactor;
uniform float darknessLightFactor;
uniform float nightVision;
uniform ivec2 eyeBrightness;
uniform ivec2 eyeBrightnessSmooth;
uniform float centerDepthSmooth;
uniform bool firstPersonCamera;

// ============================================================================
// TEXTURES & SAMPLERS
// ============================================================================
uniform sampler2D texture0;      // Main texture atlas
uniform sampler2D texture1;      // Lightmap
uniform sampler2D lightmap;      // Lightmap (alias)
uniform sampler2D normalmap;     // Normal map (if available)
uniform sampler2D specularmap;   // Specular map (if available)

// G-Buffer textures
uniform sampler2D colortex0;     // Main color
uniform sampler2D colortex1;     // Normal / depth
uniform sampler2D colortex2;     // Material / entity ID
uniform sampler2D colortex3;     // Lightmap / emission
uniform sampler2D colortex4;     // Deferred lighting buffer
uniform sampler2D colortex5;     // Deferred normal buffer
uniform sampler2D colortex6;     // Deferred material buffer
uniform sampler2D colortex7;     // Entity ID / mask

// Depth textures
uniform sampler2D depthtex0;     // Main depth
uniform sampler2D depthtex1;     // Shadow depth (cascade 0)
uniform sampler2D depthtex2;     // Shadow depth (cascade 1)
uniform sampler2D depthtex3;     // Shadow depth (cascade 2)
uniform sampler2D depthtex4;     // Shadow depth (cascade 3)

// Shadow color textures
uniform sampler2D shadowcolor0;
uniform sampler2D shadowcolor1;
uniform sampler2D shadowcolor2;
uniform sampler2D shadowcolor3;

// Noise texture
uniform sampler2D noisetex;

// Custom textures (Iris)
uniform sampler2D customTexture0;
uniform sampler2D customTexture1;
uniform sampler2D customTexture2;
uniform sampler2D customTexture3;

// ============================================================================
// SHADOW UNIFORMS
// ============================================================================
uniform float shadowMapResolution;
uniform float shadowDistanceRenderMul;
uniform float shadowFarPlane;
uniform float shadowNearPlane;
uniform float shadowMapFov;
uniform float shadowHardwareFiltering;
uniform float shadowIntervalSize;
uniform vec4 shadowSplitDistances; // x=cascade0, y=cascade1, z=cascade2, w=cascade3
uniform mat4 shadowMatrix[4];      // Shadow view-projection matrices per cascade

// ============================================================================
// LIGHTMAP
// ============================================================================
uniform vec2 lightmapSize;
uniform sampler2D lightmapTexture;

// ============================================================================
// TIME & ANIMATION
// ============================================================================
uniform int frameCounter;
uniform float frameTime;
uniform float frameTimeCounter;
uniform ivec3 currentDate;
uniform ivec3 currentTime;

// ============================================================================
// ENTITY & BLOCK
// ============================================================================
uniform int entityId;
uniform int blockEntityId;
uniform int renderStage;
uniform vec4 entityColor;
uniform ivec4 blendFunc;
uniform ivec2 atlasSize;
uniform float alphaTestRef;
uniform vec3 chunkOffset;

// ============================================================================
// DIMENSION
// ============================================================================
uniform int bedrockLevel;
uniform int heightLimit;
uniform int logicalHeightLimit;

// ============================================================================
// HELPER FUNCTIONS FOR UNIFORM ACCESS
// ============================================================================

// Get sun direction in view space
vec3 getSunDir() {
    return normalize(sunPosition);
}

// Get moon direction in view space
vec3 getMoonDir() {
    return normalize(moonPosition);
}

// Get shadow light direction
vec3 getShadowLightDir() {
    return normalize(shadowLightPosition);
}

// Get time of day [0, 1]
float getTimeOfDay() {
    return fract(worldTime / 24000.0);
}

// Get sun height [-1, 1] (1 = noon, -1 = midnight)
float getSunHeight() {
    return sin(getTimeOfDay() * TAU - HALF_PI);
}

// Check if it's day
bool isDay() {
    return getSunHeight() > 0.0;
}

// Check if it's night
bool isNight() {
    return getSunHeight() < -0.1;
}

// Check if sunrise/sunset transition
bool isTwilight() {
    float h = getSunHeight();
    return h > -0.2 && h < 0.2;
}

// Get sunrise/sunset factor [0, 1]
float getTwilightFactor() {
    float h = getSunHeight();
    return 1.0 - smoothstep(-0.2, 0.2, abs(h));
}

// Get rain factor
float getRainFactor() {
    return rainStrength;
}

// Get thunder factor
float getThunderFactor() {
    return thunderStrength;
}

#endif // ELDORIA_UNIFORMS_GLSL