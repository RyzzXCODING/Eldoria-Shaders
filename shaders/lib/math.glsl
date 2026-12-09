// Eldoria Shaders - Math Utilities
// Shared mathematical functions for the shader pipeline

#ifndef ELDORIA_MATH_GLSL
#define ELDORIA_MATH_GLSL

// ============================================================================
// CONSTANTS
// ============================================================================
const float PI = 3.14159265359;
const float TAU = 6.28318530718;
const float HALF_PI = 1.57079632679;
const float INV_PI = 0.31830988618;
const float DEG2RAD = PI / 180.0;
const float RAD2DEG = 180.0 / PI;
const float EPSILON = 1e-5;
const float GOLDEN_RATIO = 1.61803398875;

// ============================================================================
// INTERPOLATION
// ============================================================================
float lerp(float a, float b, float t) {
    return a + (b - a) * t;
}

vec2 lerp(vec2 a, vec2 b, float t) {
    return a + (b - a) * t;
}

vec3 lerp(vec3 a, vec3 b, float t) {
    return a + (b - a) * t;
}

vec4 lerp(vec4 a, vec4 b, float t) {
    return a + (b - a) * t;
}

float smoothstep(float edge0, float edge1, float x) {
    float t = clamp((x - edge0) / (edge1 - edge0), 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
}

float smootherstep(float edge0, float edge1, float x) {
    float t = clamp((x - edge0) / (edge1 - edge0), 0.0, 1.0);
    return t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
}

float inverseLerp(float a, float b, float v) {
    return clamp((v - a) / (b - a), 0.0, 1.0);
}

// ============================================================================
// EASING FUNCTIONS
// ============================================================================
float easeInQuad(float t) { return t * t; }
float easeOutQuad(float t) { return 1.0 - (1.0 - t) * (1.0 - t); }
float easeInOutQuad(float t) { return t < 0.5 ? 2.0 * t * t : 1.0 - pow(-2.0 * t + 2.0, 2.0) / 2.0; }

float easeInCubic(float t) { return t * t * t; }
float easeOutCubic(float t) { return 1.0 - pow(1.0 - t, 3.0); }
float easeInOutCubic(float t) { return t < 0.5 ? 4.0 * t * t * t : 1.0 - pow(-2.0 * t + 2.0, 3.0) / 2.0; }

float easeInExpo(float t) { return t == 0.0 ? 0.0 : pow(2.0, 10.0 * t - 10.0); }
float easeOutExpo(float t) { return t == 1.0 ? 1.0 : 1.0 - pow(2.0, -10.0 * t); }

// ============================================================================
// NOISE FUNCTIONS
// ============================================================================
float hash(float n) {
    return fract(sin(n) * 43758.5453);
}

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float hash(vec3 p) {
    return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float hash(vec4 p) {
    return fract(sin(dot(p, vec4(127.1, 311.7, 74.7, 269.3))) * 43758.5453);
}

float noise(float x) {
    float i = floor(x);
    float f = fract(x);
    float u = f * f * (3.0 - 2.0 * f);
    return mix(hash(i), hash(i + 1.0), u);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(hash(i + vec2(0.0, 0.0)), hash(i + vec2(1.0, 0.0)), u.x),
        mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),
        u.y
    );
}

float noise(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(
            mix(hash(i + vec3(0.0, 0.0, 0.0)), hash(i + vec3(1.0, 0.0, 0.0)), u.x),
            mix(hash(i + vec3(0.0, 1.0, 0.0)), hash(i + vec3(1.0, 1.0, 0.0)), u.x),
            u.y
        ),
        mix(
            mix(hash(i + vec3(0.0, 0.0, 1.0)), hash(i + vec3(1.0, 0.0, 1.0)), u.x),
            mix(hash(i + vec3(0.0, 1.0, 1.0)), hash(i + vec3(1.0, 1.0, 1.0)), u.x),
            u.y
        ),
        u.z
    );
}

float fbm(vec2 p, int octaves) {
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;
    for (int i = 0; i < octaves; i++) {
        value += amplitude * noise(p * frequency);
        amplitude *= 0.5;
        frequency *= 2.0;
    }
    return value;
}

float fbm(vec3 p, int octaves) {
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;
    for (int i = 0; i < octaves; i++) {
        value += amplitude * noise(p * frequency);
        amplitude *= 0.5;
        frequency *= 2.0;
    }
    return value;
}

// ============================================================================
// VECTOR OPERATIONS
// ============================================================================
vec3 saturate(vec3 v) {
    return clamp(v, 0.0, 1.0);
}

float saturate(float v) {
    return clamp(v, 0.0, 1.0);
}

vec3 safeNormalize(vec3 v) {
    float len = length(v);
    return len > EPSILON ? v / len : vec3(0.0, 1.0, 0.0);
}

vec3 reflectSafe(vec3 I, vec3 N) {
    return I - 2.0 * dot(N, I) * N;
}

float schlick(float cosTheta, float f0) {
    return f0 + (1.0 - f0) * pow(1.0 - cosTheta, 5.0);
}

// ============================================================================
// COLOR SPACE
// ============================================================================
vec3 srgbToLinear(vec3 c) {
    return (c <= vec3(0.04045)) ? c / 12.92 : pow((c + 0.055) / 1.055, vec3(2.4));
}

vec3 linearToSrgb(vec3 c) {
    return (c <= vec3(0.0031308)) ? c * 12.92 : 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055;
}

vec3 acesFilmic(vec3 x) {
    float a = 2.51;
    float b = 0.03;
    float c = 2.43;
    float d = 0.59;
    float e = 0.14;
    return saturate((x * (a * x + b)) / (x * (c * x + d) + e));
}

vec3 reinhard(vec3 color) {
    return color / (color + vec3(1.0));
}

vec3 uncharted2Tonemap(vec3 x) {
    float A = 0.15;
    float B = 0.50;
    float C = 0.10;
    float D = 0.20;
    float E = 0.02;
    float F = 0.30;
    return ((x * (A * x + C * B) + D * E) / (x * (A * x + B) + D * F)) - E / F;
}

// ============================================================================
// MATRIX OPERATIONS
// ============================================================================
mat3 transpose3(mat3 m) {
    return mat3(m[0][0], m[1][0], m[2][0],
                m[0][1], m[1][1], m[2][1],
                m[0][2], m[1][2], m[2][2]);
}

mat4 inverseTranspose(mat4 m) {
    return transpose(mat3(m));
}

// ============================================================================
// GEOMETRY
// ============================================================================
float planeIntersection(vec3 rayOrigin, vec3 rayDir, vec3 planeNormal, vec3 planePoint) {
    float denom = dot(rayDir, planeNormal);
    if (abs(denom) < EPSILON) return -1.0;
    return dot(planePoint - rayOrigin, planeNormal) / denom;
}

vec3 triplanarWeights(vec3 normal, float blend) {
    vec3 w = abs(normal);
    w = pow(w, vec3(blend));
    return w / (w.x + w.y + w.z);
}

// ============================================================================
// RANDOM
// ============================================================================
float random(vec2 co) {
    return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

float random(vec3 co) {
    return fract(sin(dot(co.xyz, vec3(12.9898, 78.233, 53.539))) * 43758.5453);
}

vec2 random2(vec2 co) {
    return fract(sin(vec2(dot(co.xy, vec2(12.9898, 78.233)),
                          dot(co.xy, vec2(39.346, 11.135)))) * 43758.5453);
}

vec3 random3(vec3 co) {
    return fract(sin(vec3(dot(co.xyz, vec3(12.9898, 78.233, 53.539)),
                          dot(co.xyz, vec3(39.346, 11.135, 83.155)),
                          dot(co.xyz, vec3(73.156, 52.235, 9.876)))) * 43758.5453);
}

#endif // ELDORIA_MATH_GLSL