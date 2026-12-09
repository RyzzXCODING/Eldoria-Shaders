// Eldoria Shaders - Shadow Module
// Soft shadow mapping with PCF filtering

#ifndef ELDORIA_SHADOWS_GLSL
#define ELDORIA_SHADOWS_GLSL

// ============================================================================
// SHADOW CONSTANTS
// ============================================================================
const float SHADOW_BIAS_MIN = 0.0001;
const float SHADOW_BIAS_MAX = 0.01;
const int MAX_CASCADES = 4;

// PCF kernel offsets for soft shadows
const vec2 PCF_OFFSETS_4[4] = vec2[](
    vec2(-0.5, -0.5), vec2(0.5, -0.5),
    vec2(-0.5, 0.5), vec2(0.5, 0.5)
);

const vec2 PCF_OFFSETS_8[8] = vec2[](
    vec2(-1.0, -1.0), vec2(0.0, -1.0), vec2(1.0, -1.0),
    vec2(-1.0, 0.0),  vec2(1.0, 0.0),
    vec2(-1.0, 1.0),  vec2(0.0, 1.0),  vec2(1.0, 1.0)
);

const vec2 PCF_OFFSETS_16[16] = vec2[](
    vec2(-1.5, -1.5), vec2(-0.5, -1.5), vec2(0.5, -1.5), vec2(1.5, -1.5),
    vec2(-1.5, -0.5), vec2(-0.5, -0.5), vec2(0.5, -0.5), vec2(1.5, -0.5),
    vec2(-1.5, 0.5),  vec2(-0.5, 0.5),  vec2(0.5, 0.5),  vec2(1.5, 0.5),
    vec2(-1.5, 1.5),  vec2(-0.5, 1.5),  vec2(0.5, 1.5),  vec2(1.5, 1.5)
);

// ============================================================================
// SHADOW COORDINATE CALCULATION
// ============================================================================
vec4 getShadowCoord(vec3 worldPos, int cascadeIndex) {
    vec4 clipPos = shadowMatrix[cascadeIndex] * vec4(worldPos, 1.0);
    // Convert to [0, 1] texture coordinates
    return clipPos * 0.5 + 0.5;
}

int selectCascade(float depth) {
    // Depth is in view space (negative Z)
    float absDepth = abs(depth);
    if (absDepth < shadowSplitDistances.x) return 0;
    if (absDepth < shadowSplitDistances.y) return 1;
    if (absDepth < shadowSplitDistances.z) return 2;
    return 3;
}

// ============================================================================
// PCF SHADOW SAMPLING
// ============================================================================
float sampleShadowPCF4(sampler2D shadowMap, vec3 shadowCoord, float bias) {
    float shadow = 0.0;
    float texelSize = 1.0 / shadowMapResolution;
    
    for (int i = 0; i < 4; i++) {
        vec2 offset = PCF_OFFSETS_4[i] * texelSize * shadowSoftness;
        float depth = TEXTURE2D(shadowMap, shadowCoord.xy + offset).r;
        shadow += step(shadowCoord.z - bias, depth);
    }
    return shadow / 4.0;
}

float sampleShadowPCF8(sampler2D shadowMap, vec3 shadowCoord, float bias) {
    float shadow = 0.0;
    float texelSize = 1.0 / shadowMapResolution;
    
    for (int i = 0; i < 8; i++) {
        vec2 offset = PCF_OFFSETS_8[i] * texelSize * shadowSoftness * 0.5;
        float depth = TEXTURE2D(shadowMap, shadowCoord.xy + offset).r;
        shadow += step(shadowCoord.z - bias, depth);
    }
    return shadow / 8.0;
}

float sampleShadowPCF16(sampler2D shadowMap, vec3 shadowCoord, float bias) {
    float shadow = 0.0;
    float texelSize = 1.0 / shadowMapResolution;
    
    for (int i = 0; i < 16; i++) {
        vec2 offset = PCF_OFFSETS_16[i] * texelSize * shadowSoftness * 0.35;
        float depth = TEXTURE2D(shadowMap, shadowCoord.xy + offset).r;
        shadow += step(shadowCoord.z - bias, depth);
    }
    return shadow / 16.0;
}

// ============================================================================
// VARIANCE SHADOW MAP (VSM) - Alternative for higher quality
// ============================================================================
vec2 sampleVSM(sampler2D shadowMap, vec2 coord) {
    return TEXTURE2D(shadowMap, coord).rg;
}

float vsmShadow(vec2 moments, float depth, float minVariance) {
    if (depth <= moments.x) return 1.0;
    
    float variance = max(moments.y - moments.x * moments.x, minVariance);
    float d = depth - moments.x;
    float p_max = variance / (variance + d * d);
    return saturate(p_max);
}

// ============================================================================
// EXPONENTIAL SHADOW MAP (ESM) - Good for soft shadows
// ============================================================================
float esmShadow(sampler2D shadowMap, vec2 coord, float depth, float bias) {
    float shadowMapDepth = TEXTURE2D(shadowMap, coord).r;
    float c = 40.0; // Controls softness
    return saturate(exp(-c * (depth - shadowMapDepth - bias)));
}

// ============================================================================
// MAIN SHADOW FUNCTION
// ============================================================================
float calculateShadow(vec3 worldPos, vec3 normal, float viewDepth) {
    #if ENABLE_SOFT_SHADOWS_RUNTIME == 0
        // Hard shadows for LOW preset
        int cascade = selectCascade(viewDepth);
        vec4 shadowCoord = getShadowCoord(worldPos, cascade);
        
        if (shadowCoord.w <= 0.0) return 1.0;
        shadowCoord.xyz /= shadowCoord.w;
        
        if (shadowCoord.x < 0.0 || shadowCoord.x > 1.0 ||
            shadowCoord.y < 0.0 || shadowCoord.y > 1.0 ||
            shadowCoord.z < 0.0 || shadowCoord.z > 1.0) {
            return 1.0;
        }
        
        sampler2D shadowMap;
        if (cascade == 0) shadowMap = depthtex1;
        else if (cascade == 1) shadowMap = depthtex2;
        else if (cascade == 2) shadowMap = depthtex3;
        else shadowMap = depthtex4;
        
        float bias = shadowBias * (1.0 - max(dot(normal, getShadowLightDir()), 0.0)) * 0.5 + 0.001;
        float shadow = step(shadowCoord.z - bias, TEXTURE2D(shadowMap, shadowCoord.xy).r);
        return shadow;
    #else
        // Soft shadows for BALANCED/HIGH
        int cascade = selectCascade(viewDepth);
        vec4 shadowCoord = getShadowCoord(worldPos, cascade);
        
        if (shadowCoord.w <= 0.0) return 1.0;
        shadowCoord.xyz /= shadowCoord.w;
        
        if (shadowCoord.x < 0.0 || shadowCoord.x > 1.0 ||
            shadowCoord.y < 0.0 || shadowCoord.y > 1.0 ||
            shadowCoord.z < 0.0 || shadowCoord.z > 1.0) {
            return 1.0;
        }
        
        sampler2D shadowMap;
        if (cascade == 0) shadowMap = depthtex1;
        else if (cascade == 1) shadowMap = depthtex2;
        else if (cascade == 2) shadowMap = depthtex3;
        else shadowMap = depthtex4;
        
        // Slope-scaled bias
        float bias = shadowBias * (1.0 - max(dot(normal, getShadowLightDir()), 0.0)) * 0.5 + 0.001;
        
        float shadow;
        #if SHADOW_PCF_SAMPLES <= 4
            shadow = sampleShadowPCF4(shadowMap, shadowCoord.xyz, bias);
        #elif SHADOW_PCF_SAMPLES <= 8
            shadow = sampleShadowPCF8(shadowMap, shadowCoord.xyz, bias);
        #else
            shadow = sampleShadowPCF16(shadowMap, shadowCoord.xyz, bias);
        #endif
        
        return mix(1.0, shadow, shadowStrength);
    #endif
}

// ============================================================================
// COLORED SHADOWS (for stained glass, etc.)
// ============================================================================
vec3 calculateColoredShadow(vec3 worldPos, float viewDepth) {
    int cascade = selectCascade(viewDepth);
    vec4 shadowCoord = getShadowCoord(worldPos, cascade);
    
    if (shadowCoord.w <= 0.0) return vec3(1.0);
    shadowCoord.xyz /= shadowCoord.w;
    
    if (shadowCoord.x < 0.0 || shadowCoord.x > 1.0 ||
        shadowCoord.y < 0.0 || shadowCoord.y > 1.0 ||
        shadowCoord.z < 0.0 || shadowCoord.z > 1.0) {
        return vec3(1.0);
    }
    
    sampler2D shadowColorMap;
    if (cascade == 0) shadowColorMap = shadowcolor0;
    else if (cascade == 1) shadowColorMap = shadowcolor1;
    else if (cascade == 2) shadowColorMap = shadowcolor2;
    else shadowColorMap = shadowcolor3;
    
    return TEXTURE2D(shadowColorMap, shadowCoord.xy).rgb;
}

// ============================================================================
// CONTACT HARDENING SHADOWS (CHS) - Higher quality
// ============================================================================
float calculateCHSShadow(vec3 worldPos, vec3 normal, float viewDepth, float receiverPlaneDepth) {
    #if QUALITY_HIGH
    int cascade = selectCascade(viewDepth);
    vec4 shadowCoord = getShadowCoord(worldPos, cascade);
    
    if (shadowCoord.w <= 0.0) return 1.0;
    shadowCoord.xyz /= shadowCoord.w;
    
    if (shadowCoord.x < 0.0 || shadowCoord.x > 1.0 ||
        shadowCoord.y < 0.0 || shadowCoord.y > 1.0 ||
        shadowCoord.z < 0.0 || shadowCoord.z > 1.0) {
        return 1.0;
    }
    
    sampler2D shadowMap;
    if (cascade == 0) shadowMap = depthtex1;
    else if (cascade == 1) shadowMap = depthtex2;
    else if (cascade == 2) shadowMap = depthtex3;
    else shadowMap = depthtex4;
    
    // Penumbra size based on distance from occluder
    float occluderDepth = TEXTURE2D(shadowMap, shadowCoord.xy).r;
    float penumbra = (receiverPlaneDepth - occluderDepth) * 0.5;
    penumbra = clamp(penumbra, 0.0, 0.05);
    
    float texelSize = 1.0 / shadowMapResolution;
    float shadow = 0.0;
    int samples = 12;
    
    for (int i = 0; i < samples; i++) {
        float angle = float(i) * TAU / float(samples);
        vec2 offset = vec2(cos(angle), sin(angle)) * penumbra * texelSize;
        float depth = TEXTURE2D(shadowMap, shadowCoord.xy + offset).r;
        shadow += step(shadowCoord.z - shadowBias, depth);
    }
    
    return mix(1.0, shadow / float(samples), shadowStrength);
    #else
    return calculateShadow(worldPos, normal, viewDepth);
    #endif
}

#endif // ELDORIA_SHADOWS_GLSL