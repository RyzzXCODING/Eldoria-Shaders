// Eldoria Shaders - Lighting Module
// Medieval-inspired lighting calculations

#ifndef ELDORIA_LIGHTING_GLSL
#define ELDORIA_LIGHTING_GLSL

// ============================================================================
// LIGHTING CONSTANTS
// ============================================================================
const vec3 SUN_COLOR_NOON = vec3(1.0, 0.95, 0.85);
const vec3 SUN_COLOR_SUNRISE = vec3(1.0, 0.65, 0.35);
const vec3 SUN_COLOR_SUNSET = vec3(1.0, 0.55, 0.25);
const vec3 MOON_COLOR = vec3(0.7, 0.75, 0.9);
const vec3 AMBIENT_SKY_COLOR = vec3(0.4, 0.5, 0.7);
const vec3 AMBIENT_GROUND_COLOR = vec3(0.2, 0.18, 0.15);

// Medieval torch/lantern colors
const vec3 TORCH_COLOR = vec3(1.0, 0.55, 0.25);
const vec3 LANTERN_COLOR = vec3(1.0, 0.75, 0.4);
const vec3 FIRE_COLOR = vec3(1.0, 0.45, 0.15);
const vec3 LAVA_COLOR = vec3(1.0, 0.35, 0.05);

// ============================================================================
// SUN & MOON LIGHTING
// ============================================================================
vec3 getSunColor(float sunHeight, float twilightFactor) {
    if (sunHeight > 0.2) {
        // Daytime
        return mix(SUN_COLOR_SUNRISE, SUN_COLOR_NOON, smoothstep(0.2, 0.8, sunHeight));
    } else if (sunHeight > -0.2) {
        // Twilight
        return mix(SUN_COLOR_SUNSET, SUN_COLOR_SUNRISE, twilightFactor);
    } else {
        // Night - no sun
        return vec3(0.0);
    }
}

float getSunIntensity(float sunHeight, float twilightFactor) {
    if (sunHeight > 0.15) {
        return smoothstep(0.15, 0.5, sunHeight);
    } else if (sunHeight > -0.15) {
        return twilightFactor * 0.5;
    }
    return 0.0;
}

vec3 getMoonColor(float sunHeight) {
    float moonHeight = -sunHeight;
    if (moonHeight > 0.15) {
        return MOON_COLOR * smoothstep(0.15, 0.5, moonHeight);
    } else if (moonHeight > -0.15) {
        return MOON_COLOR * smoothstep(-0.15, 0.15, moonHeight) * 0.3;
    }
    return vec3(0.0);
}

float getMoonIntensity(float sunHeight) {
    float moonHeight = -sunHeight;
    if (moonHeight > 0.15) {
        return smoothstep(0.15, 0.5, moonHeight) * 0.3;
    } else if (moonHeight > -0.15) {
        return smoothstep(-0.15, 0.15, moonHeight) * 0.1;
    }
    return 0.0;
}

// ============================================================================
// AMBIENT LIGHTING
// ============================================================================
vec3 getAmbientSkyLight(vec3 normal, float sunHeight) {
    // Sky contribution based on normal Y
    float skyFactor = max(0.0, normal.y * 0.5 + 0.5);
    vec3 skyColor = AMBIENT_SKY_COLOR;
    
    // Adjust sky color for time of day
    if (sunHeight < 0.0) {
        skyColor = mix(AMBIENT_SKY_COLOR, MOON_COLOR * 0.3, smoothstep(0.0, -0.3, sunHeight));
    } else if (sunHeight < 0.3) {
        skyColor = mix(AMBIENT_SKY_COLOR, SUN_COLOR_SUNRISE * 0.4, smoothstep(0.0, 0.3, sunHeight));
    }
    
    return skyColor * skyFactor * ambientIntensity;
}

vec3 getAmbientGroundLight(vec3 normal) {
    // Ground bounce light
    float groundFactor = max(0.0, -normal.y * 0.5 + 0.5);
    return AMBIENT_GROUND_COLOR * groundFactor * ambientIntensity * 0.5;
}

vec3 getAmbientLight(vec3 normal, float sunHeight) {
    return getAmbientSkyLight(normal, sunHeight) + getAmbientGroundLight(normal);
}

// ============================================================================
// DIRECTIONAL LIGHTING (Sun/Moon)
// ============================================================================
vec3 calculateDirectionalLight(vec3 normal, vec3 viewDir, vec3 lightDir, vec3 lightColor, float lightIntensity, float roughness) {
    float NdotL = max(dot(normal, lightDir), 0.0);
    if (NdotL <= 0.0) return vec3(0.0);
    
    // Diffuse (Lambert)
    vec3 diffuse = lightColor * NdotL * lightIntensity;
    
    // Specular (GGX approximation for medieval look - subtle)
    vec3 halfDir = normalize(lightDir + viewDir);
    float NdotH = max(dot(normal, halfDir), 0.0);
    float spec = pow(NdotH, 32.0 * (1.0 - roughness) + 2.0);
    vec3 specular = lightColor * spec * lightIntensity * 0.1 * (1.0 - roughness);
    
    return diffuse + specular;
}

// ============================================================================
// TORCH & LANTERN LIGHTING (Point Lights)
// ============================================================================
vec3 calculatePointLight(vec3 worldPos, vec3 normal, vec3 viewDir, vec3 lightPos, vec3 lightColor, float radius, float falloff) {
    vec3 toLight = lightPos - worldPos;
    float dist = length(toLight);
    vec3 lightDir = toLight / max(dist, EPSILON);
    
    float attenuation = 1.0 / max(1.0 + falloff * dist * dist, 0.001);
    // Smooth cutoff at radius
    attenuation *= smoothstep(radius, radius * 0.7, dist);
    
    if (attenuation <= 0.001) return vec3(0.0);
    
    float NdotL = max(dot(normal, lightDir), 0.0);
    if (NdotL <= 0.0) return vec3(0.0);
    
    vec3 diffuse = lightColor * NdotL * attenuation;
    
    vec3 halfDir = normalize(lightDir + viewDir);
    float NdotH = max(dot(normal, halfDir), 0.0);
    float spec = pow(NdotH, 16.0);
    vec3 specular = lightColor * spec * attenuation * 0.05;
    
    return diffuse + specular;
}

// Medieval torch light - warm, flickering
vec3 getTorchLight(vec3 worldPos, vec3 normal, vec3 viewDir, vec3 torchPos, float time) {
    // Add subtle flicker
    float flicker = 0.95 + 0.05 * sin(time * 15.0 + torchPos.x * 10.0) * sin(time * 11.0 + torchPos.z * 13.0);
    vec3 color = TORCH_COLOR * (1.0 + torchWarmth * 0.5) * flicker;
    return calculatePointLight(worldPos, normal, viewDir, torchPos, color, 10.0, 0.15);
}

// Medieval lantern light - steadier, warmer
vec3 getLanternLight(vec3 worldPos, vec3 normal, vec3 viewDir, vec3 lanternPos, float time) {
    // Very subtle breathing
    float breathe = 0.98 + 0.02 * sin(time * 2.0 + lanternPos.x * 5.0);
    vec3 color = LANTERN_COLOR * (1.0 + lanternWarmth * 0.3) * breathe;
    return calculatePointLight(worldPos, normal, viewDir, lanternPos, color, 14.0, 0.08);
}

// ============================================================================
// EMISSIVE LIGHTING
// ============================================================================
vec3 calculateEmissive(vec3 emissiveColor, float emissiveStrength) {
    return emissiveColor * emissiveStrength;
}

// ============================================================================
// SUBSURFACE SCATTERING (for organic materials)
// ============================================================================
vec3 calculateSubsurface(vec3 normal, vec3 lightDir, vec3 viewDir, vec3 color, float thickness) {
    // Simple wrapped lighting for leaves/grass
    float NdotL = dot(normal, lightDir);
    float wrapped = (NdotL * 0.5 + 0.5);
    vec3 transmittance = color * (1.0 - exp(-thickness * 2.0));
    return transmittance * wrapped * 0.3;
}

// ============================================================================
// MAIN LIGHTING FUNCTION
// ============================================================================
struct LightingResult {
    vec3 directDiffuse;
    vec3 directSpecular;
    vec3 ambient;
    vec3 emissive;
    vec3 pointLights;
};

LightingResult calculateLighting(
    vec3 worldPos,
    vec3 normal,
    vec3 viewDir,
    vec3 albedo,
    float roughness,
    float metallic,
    vec3 emissive,
    float sunHeight,
    float twilightFactor
) {
    LightingResult result;
    
    vec3 sunDir = getSunDir();
    vec3 moonDir = getMoonDir();
    
    vec3 sunColor = getSunColor(sunHeight, twilightFactor);
    float sunInt = getSunIntensity(sunHeight, twilightFactor) * sunIntensity;
    
    vec3 moonCol = getMoonColor(sunHeight);
    float moonInt = getMoonIntensity(sunHeight);
    
    // Ambient
    result.ambient = getAmbientLight(normal, sunHeight) * albedo;
    
    // Direct sun
    result.directDiffuse = calculateDirectionalLight(normal, viewDir, sunDir, sunColor, sunInt, roughness).rgb * albedo;
    
    // Direct moon
    result.directSpecular = calculateDirectionalLight(normal, viewDir, moonDir, moonCol, moonInt, roughness).rgb * albedo * 0.5;
    
    // Emissive
    result.emissive = calculateEmissive(emissive, 1.0);
    
    // Point lights would be added here if we had light positions
    // (typically handled in composite pass with light buffers)
    result.pointLights = vec3(0.0);
    
    return result;
}

// ============================================================================
// BLOCK-SPECIFIC LIGHTING MODIFIERS
// ============================================================================
vec3 applyBlockLighting(vec3 color, int blockId, vec3 normal, vec3 viewDir, float sunHeight) {
    // This would be expanded with block.properties lookup
    // For now, return unchanged
    return color;
}

#endif // ELDORIA_LIGHTING_GLSL