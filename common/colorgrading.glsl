// Eldoria Shaders - Color Grading Module
// Medieval-inspired color grading, tone mapping, and post-processing

#ifndef ELDORIA_COLORGRADING_GLSL
#define ELDORIA_COLORGRADING_GLSL

// ============================================================================
// COLOR GRADING CONSTANTS
// ============================================================================
// Medieval color palette - warm, earthy tones
const vec3 MEDIEVAL_SHADOWS = vec3(0.15, 0.12, 0.1);
const vec3 MEDIEVAL_MIDTONES = vec3(0.6, 0.5, 0.4);
const vec3 MEDIEVAL_HIGHLIGHTS = vec3(1.0, 0.95, 0.85);

const vec3 WARM_TINT = vec3(1.05, 1.0, 0.92);
const vec3 COOL_TINT = vec3(0.95, 0.98, 1.05);

// LUT-like color grading (3D texture would be better but we use math)
// Medieval film look
const mat3 COLOR_GRADE_MATRIX = mat3(
    1.05, 0.02, -0.02,
    0.01, 1.02, -0.01,
    -0.03, 0.0, 1.03
);

// ============================================================================
// TONE MAPPING
// ============================================================================
vec3 tonemapACES(vec3 color) {
    float a = 2.51;
    float b = 0.03;
    float c = 2.43;
    float d = 0.59;
    float e = 0.14;
    return saturate((color * (a * color + b)) / (color * (c * color + d) + e));
}

vec3 tonemapReinhard(vec3 color) {
    return color / (color + vec3(1.0));
}

vec3 tonemapUncharted2(vec3 color) {
    float A = 0.15;
    float B = 0.50;
    float C = 0.10;
    float D = 0.20;
    float E = 0.02;
    float F = 0.30;
    return ((color * (A * color + C * B) + D * E) / (color * (A * color + B) + D * F)) - E / F;
}

vec3 tonemapFilmic(vec3 color) {
    // Simplified filmic curve
    color = color * 1.2; // Exposure
    color = pow(color, vec3(0.9)); // Soft toe
    return saturate(color);
}

vec3 applyToneMapping(vec3 color) {
    // Use ACES for medieval look
    return tonemapACES(color);
}

// ============================================================================
// COLOR GRADING
// ============================================================================
vec3 applyColorGrading(vec3 color, float strength) {
    if (strength <= 0.0) return color;
    
    // Lift/Gamma/Gain (simplified)
    vec3 lift = MEDIEVAL_SHADOWS;
    vec3 gamma = MEDIEVAL_MIDTONES;
    vec3 gain = MEDIEVAL_HIGHLIGHTS;
    
    // Apply grading
    vec3 graded = color;
    
    // Shadows lift
    float shadowMask = 1.0 - smoothstep(0.0, 0.3, max(max(color.r, color.g), color.b));
    graded = mix(graded, lift, shadowMask * strength * 0.3);
    
    // Midtones gamma
    float midMask = smoothstep(0.2, 0.5, max(max(color.r, color.g), color.b)) * 
                    (1.0 - smoothstep(0.5, 0.8, max(max(color.r, color.g), color.b)));
    graded = mix(graded, graded * gamma, midMask * strength * 0.2);
    
    // Highlights gain
    float highlightMask = smoothstep(0.6, 0.9, max(max(color.r, color.g), color.b));
    graded = mix(graded, graded * gain, highlightMask * strength * 0.2);
    
    // Global warmth
    graded *= mix(vec3(1.0), WARM_TINT, strength * 0.5);
    
    // Contrast
    graded = (graded - 0.5) * (1.0 + contrast * 0.5) + 0.5;
    
    // Saturation
    float luminance = dot(graded, vec3(0.2126, 0.7152, 0.0722));
    graded = mix(vec3(luminance), graded, saturation);
    
    return saturate(graded);
}

// ============================================================================
// VIGNETTE
// ============================================================================
vec3 applyVignette(vec3 color, vec2 uv, float strength) {
    if (strength <= 0.0) return color;
    
    vec2 center = vec2(0.5, 0.5);
    float dist = length(uv - center) * 1.4;
    float vignette = smoothstep(0.5, 1.2, dist);
    vignette = 1.0 - vignette;
    vignette = pow(vignette, 2.0);
    
    return mix(color, color * vec3(0.7, 0.65, 0.6), vignette * strength);
}

// ============================================================================
// BLOOM (Simple additive)
// ============================================================================
vec3 applyBloom(vec3 color, vec3 bloomColor, float strength) {
    if (strength <= 0.0) return color;
    return color + bloomColor * strength * 0.5;
}

// ============================================================================
// CHROMATIC ABERRATION (Subtle)
// ============================================================================
vec3 applyChromaticAberration(sampler2D tex, vec2 uv, float strength) {
    if (strength <= 0.0) return TEXTURE2D(tex, uv).rgb;
    
    vec2 center = vec2(0.5, 0.5);
    vec2 dir = uv - center;
    float dist = length(dir);
    
    float aberration = dist * strength * 0.005;
    
    float r = TEXTURE2D(tex, uv + dir * aberration).r;
    float g = TEXTURE2D(tex, uv).g;
    float b = TEXTURE2D(tex, uv - dir * aberration).b;
    
    return vec3(r, g, b);
}

// ============================================================================
// FILM GRAIN
// ============================================================================
float filmGrain(vec2 uv, float time, float strength) {
    if (strength <= 0.0) return 0.0;
    
    vec2 grainUV = uv * vec2(viewWidth, viewHeight) / 256.0 + time * 100.0;
    float grain = noise(grainUV) * 2.0 - 1.0;
    return grain * strength * 0.02;
}

vec3 applyFilmGrain(vec3 color, vec2 uv, float time, float strength) {
    float grain = filmGrain(uv, time, strength);
    return color + vec3(grain);
}

// ============================================================================
// MEDIEVAL LOOK PRESET
// ============================================================================
vec3 applyMedievalLook(vec3 color, vec2 uv, float time) {
    // Subtle color shift towards warm earth tones
    vec3 medievalColor = color * COLOR_GRADE_MATRIX;
    
    // Slight desaturation in shadows
    float lum = dot(color, vec3(0.2126, 0.7152, 0.0722));
    float shadowDesat = smoothstep(0.0, 0.3, lum);
    medievalColor = mix(medievalColor, vec3(lum), shadowDesat * 0.2);
    
    // Warm highlights
    float highlightWarmth = smoothstep(0.7, 1.0, lum);
    medievalColor *= mix(vec3(1.0), vec3(1.05, 1.02, 0.95), highlightWarmth * 0.3);
    
    return medievalColor;
}

// ============================================================================
// FINAL POST PROCESS
// ============================================================================
vec3 finalPostProcess(
    vec3 color,
    vec2 uv,
    float time,
    sampler2D bloomTex
) {
    // Tone mapping
    color = applyToneMapping(color);
    
    // Medieval color grading
    color = applyMedievalLook(color, uv, time);
    
    // User color grading
    color = applyColorGrading(color, colorGradingStrength);
    
    // Bloom
    #if ENABLE_BLOOM
    vec3 bloom = TEXTURE2D(bloomTex, uv).rgb;
    color = applyBloom(color, bloom, bloomStrength);
    #endif
    
    // Vignette
    color = applyVignette(color, uv, vignetteStrength);
    
    // Gamma correction
    color = pow(color, vec3(1.0 / gamma));
    
    // Subtle film grain
    color = applyFilmGrain(color, uv, time, 0.15);
    
    return saturate(color);
}

// ============================================================================
// BRIGHTNESS EXTRACTION FOR BLOOM
// ============================================================================
vec3 extractBrightness(vec3 color, float threshold) {
    float luminance = dot(color, vec3(0.2126, 0.7152, 0.0722));
    float brightness = max(luminance - threshold, 0.0) / max(1.0 - threshold, 0.001);
    return color * brightness;
}

#endif // ELDORIA_COLORGRADING_GLSL