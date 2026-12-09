// Eldoria Shaders - Water Module
// Enhanced water rendering with reflections, waves, and underwater effects

#ifndef ELDORIA_WATER_GLSL
#define ELDORIA_WATER_GLSL

// ============================================================================
// WATER CONSTANTS
// ============================================================================
const vec3 WATER_COLOR_SHALLOW = vec3(0.15, 0.45, 0.55);
const vec3 WATER_COLOR_DEEP = vec3(0.05, 0.2, 0.35);
const vec3 WATER_COLOR_TROPICAL = vec3(0.1, 0.5, 0.55);
const vec3 WATER_COLOR_COLD = vec3(0.1, 0.3, 0.45);
const vec3 WATER_COLOR_SWAMP = vec3(0.2, 0.35, 0.25);
const vec3 WATER_SPECULAR_COLOR = vec3(1.0, 0.95, 0.9);
const vec3 WATER_FRESNEL_COLOR = vec3(0.3, 0.5, 0.7);

// Wave parameters
const float WAVE_SPEED_MAJOR = 0.3;
const float WAVE_SPEED_MINOR = 0.8;
const float WAVE_FREQUENCY_MAJOR = 0.08;
const float WAVE_FREQUENCY_MINOR = 0.25;
const float WAVE_AMPLITUDE_MAJOR = 0.08;
const float WAVE_AMPLITUDE_MINOR = 0.02;

// ============================================================================
// WATER WAVE DISPLACEMENT
// ============================================================================
vec2 calculateWaterWaves(vec2 worldXZ, float time) {
    // Major waves (large scale)
    float majorWave = sin(worldXZ.x * WAVE_FREQUENCY_MAJOR + time * WAVE_SPEED_MAJOR) * 
                      cos(worldXZ.y * WAVE_FREQUENCY_MAJOR * 0.7 + time * WAVE_SPEED_MAJOR * 0.8);
    
    // Minor waves (detail)
    float minorWave = sin(worldXZ.x * WAVE_FREQUENCY_MINOR + time * WAVE_SPEED_MINOR + 2.3) * 
                      cos(worldXZ.y * WAVE_FREQUENCY_MINOR * 1.3 + time * WAVE_SPEED_MINOR * 1.1 + 1.7);
    
    // Micro detail
    float microWave = noise(worldXZ * 2.0 + time * 0.5) * 0.5;
    
    float height = majorWave * WAVE_AMPLITUDE_MAJOR + 
                   minorWave * WAVE_AMPLITUDE_MINOR + 
                   microWave * 0.005;
    
    // Normal from height derivatives (approximate)
    float eps = 0.1;
    float hx = sin((worldXZ.x + eps) * WAVE_FREQUENCY_MAJOR + time * WAVE_SPEED_MAJOR) * 
               cos(worldXZ.y * WAVE_FREQUENCY_MAJOR * 0.7 + time * WAVE_SPEED_MAJOR * 0.8) * WAVE_AMPLITUDE_MAJOR * WAVE_FREQUENCY_MAJOR +
               sin((worldXZ.x + eps) * WAVE_FREQUENCY_MINOR + time * WAVE_SPEED_MINOR + 2.3) * 
               cos(worldXZ.y * WAVE_FREQUENCY_MINOR * 1.3 + time * WAVE_SPEED_MINOR * 1.1 + 1.7) * WAVE_AMPLITUDE_MINOR * WAVE_FREQUENCY_MINOR;
    
    float hy = sin(worldXZ.x * WAVE_FREQUENCY_MAJOR + time * WAVE_SPEED_MAJOR) * 
               cos((worldXZ.y + eps) * WAVE_FREQUENCY_MAJOR * 0.7 + time * WAVE_SPEED_MAJOR * 0.8) * WAVE_AMPLITUDE_MAJOR * WAVE_FREQUENCY_MAJOR * 0.7 +
               sin(worldXZ.x * WAVE_FREQUENCY_MINOR + time * WAVE_SPEED_MINOR + 2.3) * 
               cos((worldXZ.y + eps) * WAVE_FREQUENCY_MINOR * 1.3 + time * WAVE_SPEED_MINOR * 1.1 + 1.7) * WAVE_AMPLITUDE_MINOR * WAVE_FREQUENCY_MINOR * 1.3;
    
    return vec2(hx, hy) * waterWaveStrength;
}

// ============================================================================
// WATER NORMAL CALCULATION
// ============================================================================
vec3 calculateWaterNormal(vec2 worldXZ, float time) {
    vec2 slopes = calculateWaterWaves(worldXZ, time);
    // Reconstruct normal from slopes
    vec3 normal = normalize(vec3(-slopes.x, 1.0, -slopes.y));
    return normal;
}

// ============================================================================
// WATER COLOR BY DEPTH & BIOME
// ============================================================================
vec3 getWaterColor(float depth, int biomeId, float sunHeight) {
    vec3 baseColor;
    
    // Biome-specific water color
    if (biomeId >= 40 && biomeId < 50) { // Ocean biomes
        if (biomeId == 44 || biomeId == 45) { // Warm ocean
            baseColor = WATER_COLOR_TROPICAL;
        } else if (biomeId == 46 || biomeId == 47) { // Cold/frozen ocean
            baseColor = WATER_COLOR_COLD;
        } else {
            baseColor = mix(WATER_COLOR_SHALLOW, WATER_COLOR_DEEP, smoothstep(0.0, 30.0, depth));
        }
    } else if (biomeId == 12 || biomeId == 134) { // Swamp
        baseColor = WATER_COLOR_SWAMP;
    } else if (biomeId == 16 || biomeId == 25 || biomeId == 26) { // Beach/River
        baseColor = WATER_COLOR_SHALLOW;
    } else {
        baseColor = mix(WATER_COLOR_SHALLOW, WATER_COLOR_DEEP, smoothstep(0.0, 20.0, depth));
    }
    
    // Time of day tint
    if (sunHeight < 0.0) {
        baseColor *= 0.5 + 0.5 * max(sunHeight + 1.0, 0.0);
        baseColor = mix(baseColor, vec3(0.05, 0.1, 0.2), 0.4);
    } else if (sunHeight < 0.3) {
        baseColor = mix(baseColor, vec3(0.4, 0.3, 0.2), 0.3);
    }
    
    return baseColor;
}

// ============================================================================
// FRESNEL EFFECT
// ============================================================================
float calculateFresnel(vec3 viewDir, vec3 normal, float ior) {
    float cosTheta = max(dot(-viewDir, normal), 0.0);
    float r0 = pow((1.0 - ior) / (1.0 + ior), 2.0);
    return r0 + (1.0 - r0) * pow(1.0 - cosTheta, 5.0);
}

// ============================================================================
// WATER REFLECTION (Screen-space or planar)
// ============================================================================
vec3 calculateWaterReflection(vec3 worldPos, vec3 viewDir, vec3 normal, vec3 reflectionColor) {
    #if ENABLE_WATER_REFLECTIONS
    // Simple planar reflection approximation
    // In practice, this would sample from a reflection texture
    vec3 reflectDir = reflectSafe(viewDir, normal);
    float fresnel = calculateFresnel(viewDir, normal, 1.33);
    
    // Sky reflection
    vec3 skyReflection = reflectionColor * fresnel;
    
    // Sun glint
    vec3 sunDir = getSunDir();
    float sunGlint = pow(max(dot(reflectDir, sunDir), 0.0), 64.0) * fresnel * 2.0;
    vec3 sunColor = getSunColor(getSunHeight(), getTwilightFactor());
    
    return skyReflection + sunColor * sunGlint;
    #else
    return vec3(0.0);
    #endif
}

// ============================================================================
// SCREEN-SPACE REFLECTIONS (SSR) - HIGH quality only
// ============================================================================
vec3 calculateSSR(vec3 worldPos, vec3 viewDir, vec3 normal, sampler2D colorTex, sampler2D depthTex) {
    #if ENABLE_SSR && QUALITY_HIGH
    // Basic SSR implementation
    vec3 reflectDir = reflectSafe(viewDir, normal);
    
    // March along reflection ray
    const int MAX_STEPS = 16;
    float stepSize = 0.5;
    float maxDistance = 32.0;
    
    vec3 currentPos = worldPos;
    float currentDepth = 0.0;
    
    for (int i = 0; i < MAX_STEPS; i++) {
        currentPos += reflectDir * stepSize;
        currentDepth += stepSize;
        
        if (currentDepth > maxDistance) break;
        
        // Project to screen space
        vec4 clipPos = gbufferProjection * gbufferModelView * vec4(currentPos, 1.0);
        vec2 screenPos = clipPos.xy / clipPos.w * 0.5 + 0.5;
        
        if (screenPos.x < 0.0 || screenPos.x > 1.0 || screenPos.y < 0.0 || screenPos.y > 1.0) break;
        
        float sceneDepth = TEXTURE2D(depthTex, screenPos).r;
        float linearDepth = near * far / (far - sceneDepth * (far - near));
        
        if (linearDepth > currentDepth - stepSize) {
            // Hit!
            float fresnel = calculateFresnel(viewDir, normal, 1.33);
            return TEXTURE2D(colorTex, screenPos).rgb * fresnel * 0.5;
        }
    }
    #endif
    return vec3(0.0);
}

// ============================================================================
// UNDERWATER EFFECTS
// ============================================================================
vec3 applyUnderwaterEffect(vec3 color, float depth, float time) {
    // Caustics
    vec2 causticUV = gl_FragCoord.xy * 0.02 + time * 0.05;
    float caustics = noise(causticUV) * 0.5 + 0.5;
    caustics = smoothstep(0.4, 0.8, caustics) * 0.3;
    
    // Color absorption (red absorbed first)
    vec3 absorption = vec3(0.8, 0.4, 0.15);
    vec3 transmitted = color * exp(-absorption * depth * 0.1);
    
    // Fog
    float fogFactor = calculateUnderwaterFog(depth, underwaterFogDensity);
    vec3 fogColor = getUnderwaterFogColor(biome);
    
    vec3 result = mix(transmitted + vec3(caustics), fogColor, fogFactor);
    
    // Distortion
    // (Applied in vertex shader typically)
    
    return result;
}

// ============================================================================
// WATER FOAM & SHORELINE
// ============================================================================
float calculateWaterFoam(float depth, vec3 normal, vec3 viewDir) {
    // Foam at shallow depth and steep angles
    float depthFoam = smoothstep(2.0, 0.0, depth);
    float angleFoam = 1.0 - max(dot(normal, viewDir), 0.0);
    angleFoam = smoothstep(0.3, 0.8, angleFoam);
    
    return max(depthFoam, angleFoam * 0.5);
}

vec3 applyWaterFoam(vec3 waterColor, float foam) {
    vec3 foamColor = vec3(0.95, 0.95, 1.0);
    return mix(waterColor, foamColor, foam * 0.7);
}

// ============================================================================
// MAIN WATER SHADER FUNCTION
// ============================================================================
struct WaterResult {
    vec3 color;
    float alpha;
    vec3 normal;
    float depth;
    float foam;
};

WaterResult calculateWater(
    vec3 worldPos,
    vec3 viewDir,
    float time,
    int biomeId,
    float sunHeight,
    float waterDepth
) {
    WaterResult result;
    
    // Calculate animated normal
    result.normal = calculateWaterNormal(worldPos.xz, time);
    
    // Base water color
    vec3 baseColor = getWaterColor(waterDepth, biomeId, sunHeight);
    
    // Fresnel
    float fresnel = calculateFresnel(viewDir, result.normal, 1.33);
    
    // Reflection
    vec3 reflection = calculateWaterReflection(worldPos, viewDir, result.normal, getSkyFogColor(0.0, sunHeight));
    
    // Specular highlight
    vec3 sunDir = getSunDir();
    vec3 halfDir = normalize(sunDir - viewDir);
    float spec = pow(max(dot(result.normal, halfDir), 0.0), 128.0);
    vec3 specular = WATER_SPECULAR_COLOR * spec * fresnel * 0.8;
    
    // Combine
    result.color = baseColor * (1.0 - fresnel * 0.5) * waterTransparency +
                   reflection * fresnel +
                   specular;
    
    // Foam
    result.foam = calculateWaterFoam(waterDepth, result.normal, viewDir);
    result.color = applyWaterFoam(result.color, result.foam);
    
    // Alpha
    result.alpha = waterTransparency * (1.0 - fresnel * 0.3);
    result.depth = waterDepth;
    
    return result;
}

#endif // ELDORIA_WATER_GLSL