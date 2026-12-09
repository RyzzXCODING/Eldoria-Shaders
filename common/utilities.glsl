// Eldoria Shaders - Utilities Module
// Common helper functions and utilities

#ifndef ELDORIA_UTILITIES_GLSL
#define ELDORIA_UTILITIES_GLSL

// ============================================================================
// COORDINATE SPACE CONVERSIONS
// ============================================================================
vec3 viewToWorld(vec3 viewPos) {
    return (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;
}

vec3 worldToView(vec3 worldPos) {
    return (gbufferModelView * vec4(worldPos, 1.0)).xyz;
}

vec3 viewToClip(vec3 viewPos) {
    return (gbufferProjection * vec4(viewPos, 1.0)).xyz;
}

vec2 worldToScreen(vec3 worldPos) {
    vec4 clip = gbufferProjection * gbufferModelView * vec4(worldPos, 1.0);
    return clip.xy / clip.w * 0.5 + 0.5;
}

float linearizeDepth(float depth) {
    return near * far / (far - depth * (far - near));
}

vec3 reconstructWorldPos(vec2 screenPos, float depth) {
    vec4 clipPos = vec4(screenPos * 2.0 - 1.0, depth, 1.0);
    vec4 viewPos = gbufferProjectionInverse * clipPos;
    viewPos /= viewPos.w;
    return viewToWorld(viewPos.xyz);
}

// ============================================================================
// NORMAL RECONSTRUCTION
// ============================================================================
vec3 decodeNormal(vec2 encoded) {
    // Octahedral encoding decode
    vec3 normal = vec3(encoded, 1.0 - abs(encoded.x) - abs(encoded.y));
    float t = max(-normal.z, 0.0);
    normal.xy += normal.xy >= 0.0 ? -t : t;
    return normalize(normal);
}

vec2 encodeNormal(vec3 normal) {
    // Octahedral encoding
    normal = normal / (abs(normal.x) + abs(normal.y) + abs(normal.z));
    float t = max(-normal.z, 0.0);
    normal.xy += normal.xy >= 0.0 ? -t : t;
    return normal.xy;
}

// ============================================================================
// DEPTH RECONSTRUCTION
// ============================================================================
float readDepth(sampler2D depthTex, vec2 uv) {
    return TEXTURE2D(depthTex, uv).r;
}

float readLinearDepth(sampler2D depthTex, vec2 uv) {
    return linearizeDepth(readDepth(depthTex, uv));
}

vec3 getWorldPosFromDepth(sampler2D depthTex, vec2 uv) {
    float depth = readDepth(depthTex, uv);
    return reconstructWorldPos(uv, depth);
}

// ============================================================================
// TEXTURE SAMPLING HELPERS
// ============================================================================
vec3 sampleTexture(sampler2D tex, vec2 uv) {
    return TEXTURE2D(tex, uv).rgb;
}

vec4 sampleTexture4(sampler2D tex, vec2 uv) {
    return TEXTURE2D(tex, uv);
}

vec3 sampleTextureLod(sampler2D tex, vec2 uv, float lod) {
    return TEXTURE2D_LOD(tex, uv, lod).rgb;
}

// ============================================================================
// MATH HELPERS
// ============================================================================
float rectangularFalloff(float dist, float radius, float feather) {
    if (dist >= radius) return 0.0;
    if (dist <= radius - feather) return 1.0;
    return smoothstep(radius, radius - feather, dist);
}

float sphericalFalloff(float dist, float radius) {
    if (dist >= radius) return 0.0;
    float t = dist / radius;
    return (1.0 - t * t) * (1.0 - t * t);
}

vec3 hsvToRgb(vec3 hsv) {
    vec3 rgb = clamp(abs(mod(hsv.x * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
    return hsv.z * mix(vec3(1.0), rgb, hsv.y);
}

vec3 rgbToHsv(vec3 rgb) {
    vec3 hsv = vec3(0.0);
    float maxC = max(max(rgb.r, rgb.g), rgb.b);
    float minC = min(min(rgb.r, rgb.g), rgb.b);
    float delta = maxC - minC;
    
    hsv.z = maxC;
    hsv.y = maxC > 0.0 ? delta / maxC : 0.0;
    
    if (delta > 0.0) {
        if (rgb.r == maxC) hsv.x = (rgb.g - rgb.b) / delta;
        else if (rgb.g == maxC) hsv.x = 2.0 + (rgb.b - rgb.r) / delta;
        else hsv.x = 4.0 + (rgb.r - rgb.g) / delta;
        hsv.x /= 6.0;
        if (hsv.x < 0.0) hsv.x += 1.0;
    }
    
    return hsv;
}

// ============================================================================
// SCREEN-SPACE DERIVATIVES
// ============================================================================
vec3 getScreenNormal(sampler2D normalTex, vec2 uv) {
    vec2 encoded = TEXTURE2D(normalTex, uv).xy;
    return decodeNormal(encoded);
}

float getScreenDepth(sampler2D depthTex, vec2 uv) {
    return readLinearDepth(depthTex, uv);
}

// ============================================================================
// ENTITY/BLOCK ID HELPERS
// ============================================================================
bool isWaterEntity(int entityId) {
    // Check if entity is water-based (squid, fish, etc.)
    return false; // Would need entity.properties
}

bool isLuminousBlock(int blockEntityId) {
    // Check if block emits light (glowstone, sea lantern, etc.)
    return false; // Would need block.properties
}

bool isTransparentBlock(int renderStage) {
    return renderStage == RENDER_STAGE_WATER || 
           renderStage == RENDER_STAGE_TRANSLUCENT ||
           renderStage == RENDER_STAGE_HAND_WATER;
}

// ============================================================================
// TIME HELPERS
// ============================================================================
float getGameTime() {
    return frameTimeCounter;
}

float getDayProgress() {
    return fract(worldTime / 24000.0);
}

float getMoonPhaseFloat() {
    return float(moonPhase) / 8.0;
}

// ============================================================================
// RANDOM HELPERS
// ============================================================================
float rand(vec2 co) {
    return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

vec2 rand2(vec2 co) {
    return fract(sin(vec2(dot(co.xy, vec2(12.9898, 78.233)),
                          dot(co.xy, vec2(39.346, 11.135)))) * 43758.5453);
}

vec3 rand3(vec3 co) {
    return fract(sin(vec3(dot(co.xyz, vec3(12.9898, 78.233, 53.539)),
                          dot(co.xyz, vec3(39.346, 11.135, 83.155)),
                          dot(co.xyz, vec3(73.156, 52.235, 9.876)))) * 43758.5453);
}

// ============================================================================
// BRANCHING HELPERS
// ============================================================================
float select(float a, float b, bool condition) {
    return condition ? a : b;
}

vec3 select(vec3 a, vec3 b, bool condition) {
    return condition ? a : b;
}

vec2 select(vec2 a, vec2 b, bool condition) {
    return condition ? a : b;
}

// ============================================================================
// DEBUG HELPERS
// ============================================================================
vec3 debugColor(float value) {
    // Visualize float as color
    return vec3(
        fract(value * 10.0),
        fract(value * 100.0),
        fract(value * 1000.0)
    );
}

vec3 debugNormal(vec3 normal) {
    // Visualize normal as color
    return normal * 0.5 + 0.5;
}

vec3 debugDepth(float depth, float near, float far) {
    float normalized = (depth - near) / (far - near);
    return vec3(normalized);
}

#endif // ELDORIA_UTILITIES_GLSL