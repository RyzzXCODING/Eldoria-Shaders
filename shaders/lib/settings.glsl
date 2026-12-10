// Eldoria Shaders - Settings & Configuration
// User-configurable shader options and quality presets

#ifndef ELDORIA_SETTINGS_GLSL
#define ELDORIA_SETTINGS_GLSL

// ============================================================================
// QUALITY PRESET DEFINITIONS
// ============================================================================
// LOW = 0, BALANCED = 1, HIGH = 2
// Controlled at runtime via qualityPreset uniform (set by profile files)

#ifndef QUALITY_PRESET
#define QUALITY_PRESET 1  // Default to BALANCED if not overridden
#endif

// ============================================================================
// QUALITY-DEPENDENT SETTINGS (compile-time defaults, can be overridden at runtime)
// ============================================================================
// These are compile-time defaults; runtime values come from uniforms
#if QUALITY_PRESET == 0 // LOW
#define SHADOW_MAP_SIZE 1024
#define SHADOW_CASCADES 1
#define SHADOW_PCF_SAMPLES 4
#define SHADOW_DISTANCE 32.0
#define ENABLE_SOFT_SHADOWS 0
#define ENABLE_WATER_REFLECTIONS 0
#define ENABLE_SSR 0
#define ENABLE_VOLUMETRIC_FOG 0
#define ENABLE_FOLIAGE_ANIMATION 0
#define ENABLE_BLOOM 0
#define ENABLE_COLOR_GRADING 1
#define FOG_SAMPLES 4
#define WATER_WAVE_QUALITY 1
#define POST_PROCESS_PASSES 1
#elif QUALITY_PRESET == 1 // BALANCED
#define SHADOW_MAP_SIZE 2048
#define SHADOW_CASCADES 2
#define SHADOW_PCF_SAMPLES 8
#define SHADOW_DISTANCE 48.0
#define ENABLE_SOFT_SHADOWS 1
#define ENABLE_WATER_REFLECTIONS 1
#define ENABLE_SSR 0
#define ENABLE_VOLUMETRIC_FOG 1
#define ENABLE_FOLIAGE_ANIMATION 1
#define ENABLE_BLOOM 1
#define ENABLE_COLOR_GRADING 1
#define FOG_SAMPLES 8
#define WATER_WAVE_QUALITY 2
#define POST_PROCESS_PASSES 2
#else // HIGH
#define SHADOW_MAP_SIZE 4096
#define SHADOW_CASCADES 4
#define SHADOW_PCF_SAMPLES 16
#define SHADOW_DISTANCE 80.0
#define ENABLE_SOFT_SHADOWS 1
#define ENABLE_WATER_REFLECTIONS 1
#define ENABLE_SSR 1
#define ENABLE_VOLUMETRIC_FOG 1
#define ENABLE_FOLIAGE_ANIMATION 1
#define ENABLE_BLOOM 1
#define ENABLE_COLOR_GRADING 1
#define FOG_SAMPLES 16
#define WATER_WAVE_QUALITY 3
#define POST_PROCESS_PASSES 3
#endif

// ============================================================================
// MOBILEGLUES ADJUSTMENTS
// ============================================================================
#ifdef MOBILE_GLUES
// MobileGlues: limit cascades, disable SSR
#undef SHADOW_CASCADES
#define SHADOW_CASCADES 2
#undef ENABLE_SSR
#define ENABLE_SSR 0
#undef ENABLE_VOLUMETRIC_FOG
#define ENABLE_VOLUMETRIC_FOG 0
#endif

// ============================================================================
// RUNTIME QUALITY HELPERS
// ============================================================================
// These functions allow runtime quality scaling based on qualityPreset uniform
// (0=LOW, 1=BALANCED, 2=HIGH)

int getQualityPreset() {
    return int(qualityPreset + 0.5); // qualityPreset is a float uniform
}

bool isLowQuality() {
    return getQualityPreset() == 0;
}

bool isBalancedQuality() {
    return getQualityPreset() == 1;
}

bool isHighQuality() {
    return getQualityPreset() == 2;
}

float getShadowMapSize() {
    int q = getQualityPreset();
    return q == 0 ? 1024.0 : (q == 1 ? 2048.0 : 4096.0);
}

int getShadowCascades() {
    int q = getQualityPreset();
    #ifdef MOBILE_GLUES
    return q >= 2 ? 2 : q; // Cap at 2 for MobileGlues
    #else
    return q == 0 ? 1 : (q == 1 ? 2 : 4);
    #endif
}

int getShadowPCFSamples() {
    int q = getQualityPreset();
    return q == 0 ? 4 : (q == 1 ? 8 : 16);
}

float getShadowDistance() {
    int q = getQualityPreset();
    return q == 0 ? 32.0 : (q == 1 ? 48.0 : 80.0);
}

bool getEnableSoftShadows() {
    return getQualityPreset() >= 1;
}

bool getEnableWaterReflections() {
    return getQualityPreset() >= 1;
}

bool getEnableSSR() {
    #ifdef MOBILE_GLUES
    return false;
    #else
    return getQualityPreset() >= 2;
    #endif
}

bool getEnableVolumetricFog() {
    #ifdef MOBILE_GLUES
    return false;
    #else
    return getQualityPreset() >= 1;
    #endif
}

bool getEnableFoliageAnimation() {
    return getQualityPreset() >= 1;
}

bool getEnableBloom() {
    return getQualityPreset() >= 1;
}

bool getEnableColorGrading() {
    return true; // Always enabled
}

int getFogSamples() {
    int q = getQualityPreset();
    return q == 0 ? 4 : (q == 1 ? 8 : 16);
}

int getWaterWaveQuality() {
    int q = getQualityPreset();
    return q == 0 ? 1 : (q == 1 ? 2 : 3);
}

// ============================================================================
// USER SETTINGS (from shaders.properties)
// ============================================================================
// These uniforms are automatically provided by Iris based on shaders.properties

// Lighting
uniform float sunIntensity;
uniform float ambientIntensity;
uniform float torchWarmth;
uniform float lanternWarmth;
uniform float colorGradingStrength;

// Shadows
uniform float shadowDistance;
uniform float shadowSoftness;
uniform float shadowStrength;
uniform float shadowBias;

// Water
uniform int waterReflectionQuality; // 0=OFF, 1=LOW, 2=MEDIUM, 3=HIGH
uniform float waterTransparency;
uniform float waterWaveStrength;
uniform float underwaterFogDensity;

// Atmosphere
uniform float fogDensity;
uniform float fogHeight;
uniform bool biomeFogTint;
uniform float morningMist;
uniform float mountainHaze;
uniform float rainAtmosphere;

// Post Processing
uniform float bloomStrength;
uniform float vignetteStrength;
uniform float saturation;
uniform float contrast;
uniform float gamma;

// ============================================================================
// INTERNAL CONSTANTS
// ============================================================================
const int RENDER_STAGE_TERRAIN = 0;
const int RENDER_STAGE_ENTITIES = 1;
const int RENDER_STAGE_WATER = 2;
const int RENDER_STAGE_SKY = 3;
const int RENDER_STAGE_CLOUDS = 4;
const int RENDER_STAGE_PARTICLES = 5;
const int RENDER_STAGE_HAND = 6;
const int RENDER_STAGE_WEATHER = 7;
const int RENDER_STAGE_BLOCK_ENTITIES = 8;
const int RENDER_STAGE_HAND_WATER = 9;
const int RENDER_STAGE_TRANSLUCENT = 10;

// ============================================================================
// FEATURE TOGGLES (compile-time)
// ============================================================================
#define ENABLE_MEDIEVAL_LIGHTING 1
#define ENABLE_ATMOSPHERIC_FOG 1
#define ENABLE_ENHANCED_WATER 1
#define ENABLE_IMPROVED_SKY 1
#define ENABLE_SOFT_SHADOWS_RUNTIME ENABLE_SOFT_SHADOWS
#define ENABLE_ENVIRONMENTAL_EFFECTS 1

// ============================================================================
// HELPER MACROS
// ============================================================================
#define QUALITY_LOW (QUALITY_PRESET == 0)
#define QUALITY_BALANCED (QUALITY_PRESET == 1)
#define QUALITY_HIGH (QUALITY_PRESET == 2)

#define IS_LOW_QUALITY QUALITY_LOW
#define IS_HIGH_QUALITY QUALITY_HIGH

// Viewport uniforms for film grain
uniform vec2 viewSize;
#define viewWidth viewSize.x
#define viewHeight viewSize.y

#endif // ELDORIA_SETTINGS_GLSL