// Eldoria Shaders - Settings & Configuration
// User-configurable shader options and quality presets

#ifndef ELDORIA_SETTINGS_GLSL
#define ELDORIA_SETTINGS_GLSL

// ============================================================================
// QUALITY PRESET DEFINITIONS
// ============================================================================
// These are overridden by shaders.properties profile files
// LOW = 0, BALANCED = 1, HIGH = 2

#ifndef QUALITY_PRESET
#define QUALITY_PRESET 1
#endif

// ============================================================================
// QUALITY-DEPENDENT SETTINGS
// ============================================================================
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

// MobileGlues compatibility
#ifdef GL_ES
    #define MOBILE_GLUES 1
    #define PRECISION_HIGH highp
    #define PRECISION_MED mediump
    #define PRECISION_LOW lowp
#else
    #define MOBILE_GLUES 0
    #define PRECISION_HIGH
    #define PRECISION_MED
    #define PRECISION_LOW
#endif

#endif // ELDORIA_SETTINGS_GLSL