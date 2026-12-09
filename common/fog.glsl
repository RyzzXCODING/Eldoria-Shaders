// Eldoria Shaders - Fog & Atmosphere Module
// Distance fog, biome-aware fog, morning mist, mountain haze

#ifndef ELDORIA_FOG_GLSL
#define ELDORIA_FOG_GLSL

// ============================================================================
// FOG CONSTANTS
// ============================================================================
const vec3 FOG_COLOR_DEFAULT = vec3(0.6, 0.65, 0.75);
const vec3 FOG_COLOR_NETHER = vec3(0.4, 0.15, 0.1);
const vec3 FOG_COLOR_END = vec3(0.05, 0.05, 0.15);
const vec3 FOG_COLOR_UNDERWATER = vec3(0.1, 0.3, 0.5);
const vec3 FOG_COLOR_RAIN = vec3(0.5, 0.55, 0.65);
const vec3 FOG_COLOR_SNOW = vec3(0.8, 0.85, 0.95);
const vec3 FOG_COLOR_SUNRISE = vec3(0.9, 0.55, 0.35);
const vec3 FOG_COLOR_SUNSET = vec3(0.85, 0.45, 0.3);

// Biome fog tints
const vec3 BIOME_FOG_PLAINS = vec3(0.65, 0.7, 0.6);
const vec3 BIOME_FOG_FOREST = vec3(0.45, 0.55, 0.4);
const vec3 BIOME_FOG_JUNGLE = vec3(0.35, 0.5, 0.35);
const vec3 BIOME_FOG_DESERT = vec3(0.8, 0.7, 0.55);
const vec3 BIOME_FOG_TAIGA = vec3(0.5, 0.55, 0.65);
const vec3 BIOME_FOG_SWAMP = vec3(0.4, 0.45, 0.35);
const vec3 BIOME_FOG_SAVANNA = vec3(0.7, 0.6, 0.45);
const vec3 BIOME_FOG_MUSHROOM = vec3(0.6, 0.4, 0.55);
const vec3 BIOME_FOG_BEACH = vec3(0.7, 0.75, 0.8);
const vec3 BIOME_FOG_OCEAN = vec3(0.4, 0.55, 0.7);
const vec3 BIOME_FOG_RIVER = vec3(0.5, 0.6, 0.7);
const vec3 BIOME_FOG_MOUNTAIN = vec3(0.55, 0.6, 0.7);
const vec3 BIOME_FOG_BASALT_DELTAS = vec3(0.2, 0.15, 0.2);
const vec3 BIOME_FOG_CRIMSON_FOREST = vec3(0.4, 0.15, 0.15);
const vec3 BIOME_FOG_WARPED_FOREST = vec3(0.15, 0.3, 0.35);
const vec3 BIOME_FOG_SOUL_SAND_VALLEY = vec3(0.3, 0.25, 0.35);

// ============================================================================
// FOG CALCULATION
// ============================================================================
float calculateFogFactor(float distance, float density, float start, float end) {
    // Exponential fog with start/end control
    float fogStart = start;
    float fogEnd = end;
    float fogRange = max(fogEnd - fogStart, 0.001);
    
    if (distance <= fogStart) return 0.0;
    if (distance >= fogEnd) return 1.0;
    
    // Exponential falloff
    float exponent = density * fogRange;
    float t = (distance - fogStart) / fogRange;
    return 1.0 - exp(-exponent * t * t);
}

float calculateFogFactorHeight(float distance, float worldY, float density, float heightFalloff) {
    // Height-based fog density variation
    float heightFactor = 1.0 - smoothstep(-32.0, 128.0, worldY) * heightFalloff;
    return calculateFogFactor(distance, density * max(heightFactor, 0.1), fogStart, fogEnd);
}

// ============================================================================
// BIOME-AWARE FOG COLOR
// ============================================================================
vec3 getBiomeFogColor(int biomeId, float sunHeight, float rainStrength) {
    if (!biomeFogTint) return FOG_COLOR_DEFAULT;
    
    // Simplified biome detection based on biome ID ranges
    // In practice, this would use a more sophisticated biome lookup
    vec3 baseFog = FOG_COLOR_DEFAULT;
    
    // Overworld biomes (rough categorization)
    if (biomeId >= 0 && biomeId < 100) {
        // Plains, Forest, Jungle, etc.
        if (biomeId == 1 || biomeId == 4 || biomeId == 18) { // Plains variants
            baseFog = BIOME_FOG_PLAINS;
        } else if (biomeId == 5 || biomeId == 19 || biomeId == 27) { // Forest variants
            baseFog = BIOME_FOG_FOREST;
        } else if (biomeId == 21 || biomeId == 22 || biomeId == 23) { // Jungle variants
            baseFog = BIOME_FOG_JUNGLE;
        } else if (biomeId == 2 || biomeId == 17 || biomeId == 130) { // Desert variants
            baseFog = BIOME_FOG_DESERT;
        } else if (biomeId == 6 || biomeId == 19 || biomeId == 32) { // Taiga variants
            baseFog = BIOME_FOG_TAIGA;
        } else if (biomeId == 12 || biomeId == 134) { // Swamp variants
            baseFog = BIOME_FOG_SWAMP;
        } else if (biomeId == 35 || biomeId == 36) { // Savanna variants
            baseFog = BIOME_FOG_SAVANNA;
        } else if (biomeId == 14 || biomeId == 15) { // Mushroom variants
            baseFog = BIOME_FOG_MUSHROOM;
        } else if (biomeId == 16 || biomeId == 25 || biomeId == 26) { // Beach/River variants
            baseFog = BIOME_FOG_BEACH;
        } else if (biomeId >= 40 && biomeId < 50) { // Ocean variants
            baseFog = BIOME_FOG_OCEAN;
        } else if (biomeId >= 100 && biomeId < 130) { // Mountain variants
            baseFog = BIOME_FOG_MOUNTAIN;
        }
    }
    // Nether biomes
    else if (biomeId >= 160 && biomeId < 180) {
        if (biomeId == 171) baseFog = BIOME_FOG_CRIMSON_FOREST;
        else if (biomeId == 172) baseFog = BIOME_FOG_WARPED_FOREST;
        else if (biomeId == 173) baseFog = BIOME_FOG_SOUL_SAND_VALLEY;
        else if (biomeId == 174) baseFog = BIOME_FOG_BASALT_DELTAS;
        else baseFog = FOG_COLOR_NETHER;
    }
    // End biomes
    else if (biomeId >= 140 && biomeId < 150) {
        baseFog = FOG_COLOR_END;
    }
    
    // Time of day blending
    if (sunHeight > 0.1) {
        // Day - slight warm tint
        baseFog = mix(baseFog, FOG_COLOR_DEFAULT, 0.2);
    } else if (sunHeight > -0.1) {
        // Twilight
        if (sunHeight > 0.0) {
            baseFog = mix(baseFog, FOG_COLOR_SUNSET, 0.5);
        } else {
            baseFog = mix(baseFog, FOG_COLOR_SUNRISE, 0.5);
        }
    } else {
        // Night - cooler
        baseFog = mix(baseFog, vec3(0.3, 0.35, 0.5), 0.4);
    }
    
    // Weather blending
    if (rainStrength > 0.1) {
        baseFog = mix(baseFog, FOG_COLOR_RAIN, rainStrength);
    }
    
    return baseFog;
}

// ============================================================================
// MORNING MIST
// ============================================================================
float calculateMorningMist(float worldY, float sunHeight, float timeOfDay) {
    // Morning mist appears at dawn, low to ground
    if (sunHeight < -0.1 || sunHeight > 0.4) return 0.0;
    
    float mistTime = smoothstep(-0.1, 0.15, sunHeight) * smoothstep(0.15, -0.1, sunHeight);
    float heightFactor = smoothstep(0.0, 32.0, worldY - 64.0); // Around sea level
    heightFactor = 1.0 - heightFactor; // Stronger at lower Y
    
    return mistTime * heightFactor * morningMist;
}

// ============================================================================
// MOUNTAIN HAZE
// ============================================================================
float calculateMountainHaze(float worldY, float distance) {
    // Haze at high elevations, increases with distance
    float elevationFactor = smoothstep(128.0, 256.0, worldY);
    float distanceFactor = smoothstep(16.0, 96.0, distance);
    return elevationFactor * distanceFactor * mountainHaze;
}

// ============================================================================
// RAIN/STORM ATMOSPHERE
// ============================================================================
vec3 getRainFogColor(float rainStrength, float thunderStrength) {
    vec3 color = FOG_COLOR_RAIN;
    if (thunderStrength > 0.1) {
        color = mix(color, vec3(0.25, 0.25, 0.35), thunderStrength);
    }
    return color;
}

// ============================================================================
// UNDERWATER FOG
// ============================================================================
vec3 getUnderwaterFogColor(int biomeId) {
    vec3 base = FOG_COLOR_UNDERWATER;
    
    // Biome variations underwater
    if (biomeId >= 40 && biomeId < 50) { // Ocean biomes
        if (biomeId == 44 || biomeId == 45) { // Warm ocean
            base = vec3(0.15, 0.4, 0.55);
        } else if (biomeId == 46 || biomeId == 47) { // Cold/frozen ocean
            base = vec3(0.1, 0.25, 0.45);
        }
    } else if (biomeId == 12 || biomeId == 134) { // Swamp
        base = vec3(0.15, 0.35, 0.25);
    }
    
    return base;
}

float calculateUnderwaterFog(float distance, float density) {
    return 1.0 - exp(-density * distance * distance * 0.5);
}

// ============================================================================
// VOLUMETRIC FOG (Light Shafts)
// ============================================================================
float calculateVolumetricFog(vec3 worldPos, vec3 viewPos, vec3 lightDir, float density, int steps) {
    #if ENABLE_VOLUMETRIC_FOG
    vec3 rayDir = normalize(worldPos - viewPos);
    float rayLength = length(worldPos - viewPos);
    float stepSize = rayLength / float(steps);
    
    float fog = 0.0;
    vec3 samplePos = viewPos;
    
    for (int i = 0; i < steps; i++) {
        float sampleDist = float(i) * stepSize;
        samplePos = viewPos + rayDir * sampleDist;
        
        // Sample noise for volumetric variation
        float noiseVal = noise(samplePos * 0.05 + frameTimeCounter * 0.1);
        float localDensity = density * (0.5 + noiseVal * 0.5);
        
        // Light scattering
        float phase = max(dot(rayDir, lightDir), 0.0);
        float scattering = pow(phase, 8.0) * 0.1;
        
        fog += (localDensity + scattering) * stepSize;
    }
    
    return saturate(fog);
    #else
    return 0.0;
    #endif
}

// ============================================================================
// MAIN FOG APPLICATION
// ============================================================================
vec3 applyFog(vec3 color, float distance, float worldY, int biomeId, int isEyeInWater, float sunHeight, float rainStrength) {
    vec3 fogColor;
    float fogFactor;
    
    if (isEyeInWater > 0) {
        // Underwater
        fogColor = getUnderwaterFogColor(biomeId);
        fogFactor = calculateUnderwaterFog(distance, underwaterFogDensity * fogDensity * 5.0);
    } else {
        // Atmospheric fog
        fogColor = getBiomeFogColor(biomeId, sunHeight, rainStrength);
        
        // Base fog factor
        fogFactor = calculateFogFactorHeight(distance, worldY, fogDensity, fogHeight);
        
        // Morning mist
        float timeOfDay = fract(worldTime / 24000.0);
        fogFactor += calculateMorningMist(worldY, sunHeight, timeOfDay) * (1.0 - fogFactor);
        
        // Mountain haze
        fogFactor += calculateMountainHaze(worldY, distance) * (1.0 - fogFactor);
        
        // Rain atmosphere
        if (rainStrength > 0.1) {
            fogColor = mix(fogColor, getRainFogColor(rainStrength, thunderStrength), rainStrength);
            fogFactor = mix(fogFactor, fogFactor + rainStrength * 0.3, rainStrength);
        }
    }
    
    fogFactor = clamp(fogFactor, 0.0, 1.0);
    return mix(color, fogColor, fogFactor);
}

// ============================================================================
// SKY FOG (for sky rendering)
// ============================================================================
vec3 getSkyFogColor(float height, float sunHeight) {
    // Horizon fog
    float horizonFactor = 1.0 - smoothstep(-0.1, 0.3, height);
    vec3 horizonColor = getBiomeFogColor(biome, sunHeight, rainStrength);
    vec3 zenithColor = vec3(0.4, 0.55, 0.8);
    
    if (sunHeight < -0.1) {
        zenithColor = vec3(0.05, 0.05, 0.15);
        horizonColor = mix(horizonColor, vec3(0.15, 0.1, 0.2), 0.5);
    } else if (sunHeight < 0.15) {
        zenithColor = mix(zenithColor, vec3(0.8, 0.4, 0.2), 0.5);
        horizonColor = mix(horizonColor, vec3(1.0, 0.5, 0.2), 0.7);
    }
    
    return mix(zenithColor, horizonColor, horizonFactor);
}

#endif // ELDORIA_FOG_GLSL