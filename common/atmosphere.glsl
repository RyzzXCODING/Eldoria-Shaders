// Eldoria Shaders - Atmosphere Module
// Sky, clouds, sun, moon, stars, and atmospheric effects

#ifndef ELDORIA_ATMOSPHERE_GLSL
#define ELDORIA_ATMOSPHERE_GLSL

// ============================================================================
// SKY CONSTANTS
// ============================================================================
const vec3 SKY_ZENITH_DAY = vec3(0.4, 0.6, 0.9);
const vec3 SKY_HORIZON_DAY = vec3(0.7, 0.8, 0.95);
const vec3 SKY_ZENITH_NIGHT = vec3(0.02, 0.02, 0.08);
const vec3 SKY_HORIZON_NIGHT = vec3(0.08, 0.06, 0.12);
const vec3 SKY_ZENITH_SUNRISE = vec3(0.6, 0.3, 0.25);
const vec3 SKY_HORIZON_SUNRISE = vec3(1.0, 0.55, 0.3);
const vec3 SKY_ZENITH_SUNSET = vec3(0.5, 0.25, 0.2);
const vec3 SKY_HORIZON_SUNSET = vec3(0.95, 0.45, 0.25);

// Sun
const float SUN_ANGULAR_SIZE = 0.53; // degrees
const vec3 SUN_CORE_COLOR = vec3(1.0, 0.95, 0.8);
const vec3 SUN_GLOW_COLOR = vec3(1.0, 0.6, 0.2);

// Moon
const float MOON_ANGULAR_SIZE = 0.52;
const vec3 MOON_COLOR_FULL = vec3(0.9, 0.88, 0.8);
const vec3 MOON_COLOR_PHASE = vec3(0.6, 0.55, 0.5);

// Stars
const int STAR_LAYERS = 3;
const float STAR_BRIGHTNESS = 1.2;

// Clouds
const vec3 CLOUD_COLOR_DAY = vec3(0.95, 0.95, 0.98);
const vec3 CLOUD_COLOR_SUNRISE = vec3(1.0, 0.7, 0.5);
const vec3 CLOUD_COLOR_SUNSET = vec3(1.0, 0.6, 0.4);
const vec3 CLOUD_COLOR_NIGHT = vec3(0.25, 0.22, 0.2);
const vec3 CLOUD_SHADOW_COLOR = vec3(0.6, 0.55, 0.5);

// ============================================================================
// SKY GRADIENT
// ============================================================================
vec3 getSkyColor(vec3 viewDir, float sunHeight) {
    float height = viewDir.y; // -1 to 1
    
    if (sunHeight > 0.15) {
        // Day
        float t = smoothstep(-0.2, 0.8, height);
        return mix(SKY_HORIZON_DAY, SKY_ZENITH_DAY, t);
    } else if (sunHeight > -0.15) {
        // Twilight
        if (sunHeight > 0.0) {
            // Sunset
            float t = smoothstep(-0.2, 0.8, height);
            vec3 zenith = mix(SKY_ZENITH_DAY, SKY_ZENITH_SUNSET, 1.0 - sunHeight / 0.15);
            vec3 horizon = mix(SKY_HORIZON_DAY, SKY_HORIZON_SUNSET, 1.0 - sunHeight / 0.15);
            return mix(horizon, zenith, t);
        } else {
            // Sunrise
            float t = smoothstep(-0.2, 0.8, height);
            vec3 zenith = mix(SKY_ZENITH_NIGHT, SKY_ZENITH_SUNRISE, -sunHeight / 0.15);
            vec3 horizon = mix(SKY_HORIZON_NIGHT, SKY_HORIZON_SUNRISE, -sunHeight / 0.15);
            return mix(horizon, zenith, t);
        }
    } else {
        // Night
        float t = smoothstep(-0.5, 0.5, height);
        return mix(SKY_HORIZON_NIGHT, SKY_ZENITH_NIGHT, t);
    }
}

// ============================================================================
// SUN RENDERING
// ============================================================================
vec3 renderSun(vec3 viewDir, float sunHeight, float sunAngle) {
    vec3 sunDir = getSunDir();
    float sunDot = max(dot(viewDir, sunDir), 0.0);
    
    // Angular size falloff
    float angularRadius = radians(SUN_ANGULAR_SIZE) * 0.5;
    float sunDisk = smoothstep(cos(angularRadius), cos(angularRadius * 0.1), sunDot);
    
    // Glow
    float glowRadius = radians(SUN_ANGULAR_SIZE * 8.0);
    float sunGlow = smoothstep(cos(glowRadius), cos(glowRadius * 0.3), sunDot);
    
    vec3 color = vec3(0.0);
    
    if (sunHeight > -0.2) {
        // Sun disk
        color += SUN_CORE_COLOR * sunDisk * getSunIntensity(sunHeight, getTwilightFactor()) * sunIntensity * 5.0;
        
        // Glow
        vec3 glowCol = getSunColor(sunHeight, getTwilightFactor());
        color += glowCol * sunGlow * getSunIntensity(sunHeight, getTwilightFactor()) * sunIntensity * 2.0;
    }
    
    return color;
}

// ============================================================================
// MOON RENDERING
// ============================================================================
vec3 renderMoon(vec3 viewDir, float sunHeight) {
    vec3 moonDir = getMoonDir();
    float moonDot = max(dot(viewDir, moonDir), 0.0);
    
    float angularRadius = radians(MOON_ANGULAR_SIZE) * 0.5;
    float moonDisk = smoothstep(cos(angularRadius), cos(angularRadius * 0.1), moonDot);
    
    float moonHeight = -sunHeight;
    float moonIntensity = getMoonIntensity(sunHeight);
    
    // Moon phase coloring
    float phase = float(moonPhase) / 8.0;
    vec3 moonCol = mix(MOON_COLOR_PHASE, MOON_COLOR_FULL, smoothstep(0.0, 0.5, abs(phase - 0.5) * 2.0));
    
    vec3 color = moonCol * moonDisk * moonIntensity * 3.0;
    
    // Moon glow
    float glowRadius = radians(MOON_ANGULAR_SIZE * 4.0);
    float moonGlow = smoothstep(cos(glowRadius), cos(glowRadius * 0.2), moonDot);
    color += moonCol * moonGlow * moonIntensity * 0.5;
    
    return color;
}

// ============================================================================
// STAR RENDERING
// ============================================================================
float hash13(vec3 p) {
    p = fract(p * 0.3183099);
    p *= dot(p, p + 33.33);
    p += dot(p, p.yxz + 19.19);
    return fract(p.x * p.y * p.z * 1113.564);
}

vec3 renderStars(vec3 viewDir, float sunHeight) {
    if (sunHeight > -0.1) return vec3(0.0);
    
    float nightFactor = smoothstep(-0.1, -0.3, sunHeight);
    vec3 color = vec3(0.0);
    
    // Multiple star layers for depth
    for (int i = 0; i < STAR_LAYERS; i++) {
        float layerScale = 100.0 + float(i) * 50.0;
        vec3 starCoord = viewDir * layerScale + vec3(float(i) * 123.456);
        
        // Quantize to get discrete stars
        vec3 cell = floor(starCoord);
        vec3 starPos = fract(starCoord);
        
        // Random star properties per cell
        float starId = hash13(cell);
        float brightness = pow(starId, 2.0) * STAR_BRIGHTNESS;
        float size = 0.001 + starId * 0.002;
        
        // Star shape (round)
        float dist = length(starPos - 0.5);
        float star = smoothstep(size, 0.0, dist) * brightness;
        
        // Twinkle
        star *= 0.8 + 0.2 * sin(frameTimeCounter * 2.0 + cell.x * 10.0 + cell.y * 13.0);
        
        // Color variation (subtle)
        vec3 starColor = mix(
            vec3(1.0, 0.95, 0.9),
            vec3(0.9, 0.9, 1.0),
            starId
        );
        
        color += starColor * star * nightFactor;
    }
    
    return color;
}

// ============================================================================
// CLOUD RENDERING
// ============================================================================
float cloudNoise(vec3 p) {
    // Layered noise for clouds
    float n = 0.0;
    n += 0.5 * noise(p);
    n += 0.25 * noise(p * 2.0);
    n += 0.125 * noise(p * 4.0);
    n += 0.0625 * noise(p * 8.0);
    return n;
}

vec3 getCloudColor(float sunHeight, float cloudHeight) {
    if (sunHeight > 0.15) {
        return CLOUD_COLOR_DAY;
    } else if (sunHeight > -0.15) {
        if (sunHeight > 0.0) {
            return mix(CLOUD_COLOR_DAY, CLOUD_COLOR_SUNSET, 1.0 - sunHeight / 0.15);
        } else {
            return mix(CLOUD_COLOR_NIGHT, CLOUD_COLOR_SUNRISE, -sunHeight / 0.15);
        }
    } else {
        return CLOUD_COLOR_NIGHT;
    }
}

vec3 renderClouds(vec3 viewDir, vec3 worldPos, float sunHeight, float time) {
    // Project view ray to cloud plane
    float cloudPlaneY = cloudHeight;
    float t = (cloudPlaneY - worldPos.y) / viewDir.y;
    
    if (t <= 0.0) return vec3(0.0);
    
    vec3 cloudPos = worldPos + viewDir * t;
    
    // Cloud noise coordinates (moving slowly)
    vec2 cloudUV = cloudPos.xz * 0.003 + time * 0.0002;
    float cloudLayer1 = cloudNoise(vec3(cloudUV, time * 0.0001));
    float cloudLayer2 = cloudNoise(vec3(cloudUV * 2.0 + 100.0, time * 0.00005)) * 0.5;
    
    float cloudDensity = cloudLayer1 + cloudLayer2;
    cloudDensity = smoothstep(0.3, 0.7, cloudDensity);
    
    if (cloudDensity <= 0.01) return vec3(0.0);
    
    // Cloud shading
    vec3 sunDir = getSunDir();
    vec3 moonDir = getMoonDir();
    
    // Simple normal from density gradient
    float eps = 0.1;
    float dx = cloudNoise(vec3(cloudUV + vec2(eps, 0.0), time * 0.0001)) - cloudLayer1;
    float dz = cloudNoise(vec3(cloudUV + vec2(0.0, eps), time * 0.0001)) - cloudLayer1;
    vec3 cloudNormal = normalize(vec3(-dx, eps * 2.0, -dz));
    
    float sunLight = max(dot(cloudNormal, sunDir), 0.0);
    float moonLight = max(dot(cloudNormal, moonDir), 0.0) * 0.3;
    
    vec3 cloudColor = getCloudColor(sunHeight, cloudPlaneY);
    vec3 shadedColor = cloudColor * (0.3 + sunLight * 0.7 + moonLight) * cloudDensity;
    
    // Silver lining effect
    float rimLight = pow(max(dot(-viewDir, cloudNormal), 0.0), 4.0);
    shadedColor += cloudColor * rimLight * 0.3 * cloudDensity;
    
    return shadedColor;
}

// ============================================================================
// ATMOSPHERIC SCATTERING (Simplified)
// ============================================================================
vec3 calculateAtmosphericScattering(vec3 viewDir, float sunHeight) {
    // Rayleigh scattering approximation for horizon glow
    float height = viewDir.y;
    
    if (sunHeight > -0.3 && sunHeight < 0.3) {
        // Twilight glow on horizon
        float horizonGlow = smoothstep(0.0, -0.15, height) * smoothstep(0.0, 0.15, height);
        horizonGlow = pow(horizonGlow, 2.0);
        
        vec3 twilightColor = sunHeight > 0.0 ? 
            mix(SKY_HORIZON_DAY, vec3(1.0, 0.4, 0.15), 1.0 - sunHeight / 0.15) :
            mix(vec3(0.6, 0.3, 0.2), SKY_HORIZON_NIGHT, -sunHeight / 0.15);
        
        return twilightColor * horizonGlow * 0.5;
    }
    
    return vec3(0.0);
}

// ============================================================================
// END DIMENSION SKY
// ============================================================================
vec3 renderEndSky(vec3 viewDir, float endFlashIntensity) {
    // Dark purple sky with end flash
    float height = viewDir.y;
    float t = smoothstep(-0.5, 0.5, height);
    vec3 color = mix(vec3(0.1, 0.0, 0.15), vec3(0.02, 0.0, 0.05), t);
    
    // End flash
    if (endFlashIntensity > 0.0) {
        color += vec3(1.0, 0.8, 0.6) * endFlashIntensity * 2.0;
    }
    
    return color;
}

// ============================================================================
// NETHER SKY
// ============================================================================
vec3 renderNetherSky(vec3 viewDir, float time) {
    // Red/orange glow with fog
    float height = viewDir.y;
    float t = smoothstep(-0.5, 0.5, height);
    
    vec3 baseColor = mix(vec3(0.4, 0.1, 0.05), vec3(0.6, 0.2, 0.1), t);
    
    // Animated glow
    float glow = 0.5 + 0.5 * sin(time * 0.5 + height * 3.0);
    baseColor += vec3(0.3, 0.1, 0.0) * glow * 0.3;
    
    return baseColor;
}

// ============================================================================
// MAIN SKY COMPOSITION
// ============================================================================
struct SkyResult {
    vec3 color;
    float sunMask;
    float moonMask;
};

SkyResult composeSky(
    vec3 viewDir,
    vec3 worldPos,
    float sunHeight,
    float sunAngle,
    float time,
    bool hasSkylight,
    bool hasCeiling,
    float endFlashIntensity
) {
    SkyResult result;
    result.color = vec3(0.0);
    result.sunMask = 0.0;
    result.moonMask = 0.0;
    
    if (!hasSkylight) {
        if (hasCeiling) {
            // Nether
            result.color = renderNetherSky(viewDir, time);
        } else {
            // End
            result.color = renderEndSky(viewDir, endFlashIntensity);
        }
        return result;
    }
    
    // Base sky gradient
    result.color = getSkyColor(viewDir, sunHeight);
    
    // Atmospheric scattering
    result.color += calculateAtmosphericScattering(viewDir, sunHeight);
    
    // Sun
    vec3 sunColor = renderSun(viewDir, sunHeight, sunAngle);
    result.color += sunColor;
    result.sunMask = length(sunColor) > 0.01 ? 1.0 : 0.0;
    
    // Moon
    vec3 moonColor = renderMoon(viewDir, sunHeight);
    result.color += moonColor;
    result.moonMask = length(moonColor) > 0.01 ? 1.0 : 0.0;
    
    // Stars
    result.color += renderStars(viewDir, sunHeight);
    
    // Clouds
    result.color += renderClouds(viewDir, worldPos, sunHeight, time);
    
    return result;
}

#endif // ELDORIA_ATMOSPHERE_GLSL