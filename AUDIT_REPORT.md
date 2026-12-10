# Eldoria Shaders v1.0.0 - Technical Audit Report

## Executive Summary

The Eldoria Shaders v1.0.0 project has a well-structured GLSL architecture with modular shared libraries and comprehensive feature implementation. However, **critical build and compatibility issues** prevent the shader pack from functioning correctly. The most severe issue is the GLSL `#version` directive placement in an included file, which violates the GLSL specification and will cause compilation failures.

---

## Critical Issues (Must Fix)

### 1. INVALID GLSL #version Directive Placement
**File:** `shaders/lib/compatibility.glsl` (lines 12-20)
**Problem:** The `#version 310 es` and `#version 330 compatibility` directives are inside an included file. Per GLSL specification, `#version` must be the **first non-comment line** in a shader file. This will cause compilation errors on all platforms.
**Impact:** Complete shader compilation failure.
**Fix:** Move version declarations to each shader file's preamble, or use a preprocessor-based approach.

### 2. MISSING COMMON MODULE FILES IN BUILD
**File:** `build.sh` (SHADER_FILES array)
**Problem:** The build script does not include any files from the `common/` directory:
- `common/lighting.glsl`
- `common/shadows.glsl`
- `common/fog.glsl`
- `common/water.glsl`
- `common/atmosphere.glsl`
- `common/colorgrading.glsl`
- `common/utilities.glsl`
**Impact:** All shader passes that `#include "common/..."` will fail to compile with "file not found" errors.

### 3. EXCESSIVE IRIS FEATURE REQUIREMENTS
**File:** `shaders/shaders.properties` (line 18)
**Problem:** `iris.features.required = CUSTOM_IMAGES COMPUTE_SHADERS SSBO`
The shader pack does not use:
- Compute shaders (no `.comp` files)
- SSBO (no `buffer` blocks in GLSL)
- Custom images (no `customTexture*` sampling in shader code)
**Impact:** Shader pack will fail to load on Iris configurations lacking these optional features.

### 4. UNDEFINED UNIFORMS IN COLORGRADING
**File:** `common/colorgrading.glsl` (line 152)
**Problem:** `filmGrain` function uses `viewWidth` and `viewHeight` which are not declared as uniforms anywhere.
**Impact:** Compilation error on final pass.

### 5. WATER ENTITY ID DETECTION IS BROKEN
**File:** `shaders/composite.fsh` (line 33)
**Problem:** Hardcoded check `entityID > 0.5 && entityID < 0.51` assumes water entities have IDs in this range. Entity IDs are assigned by Minecraft/Iris at runtime and are not predictable.
**Impact:** Water rendering will not trigger correctly.

---

## Major Issues (Should Fix)

### 6. PROFILE QUALITY_PRESET NOT CONNECTED
**Files:** `profiles/*.properties` vs `shaders/shaders.properties`
**Problem:** Profile files set `QUALITY_PRESET = 0/1/2` but this is a GLSL preprocessor macro. The `shaders.properties` uses `qualityPreset` enum which becomes a uniform. There's no mechanism to translate the profile setting to the GLSL define.
**Impact:** Quality presets won't work as intended via profile files.

### 7. FOG DENSITY SCALE MISMATCH
**Files:** `shaders/shaders.properties` (line 239) vs profiles
**Problem:** Internal setting `fogDensity = 0.008` vs profile values `0.3/0.4/0.5`. Different scales.
**Impact:** Fog appearance won't match profile settings.

### 8. WATER REFLECTION QUALITY DISCONNECT
**Files:** `shaders/shaders.properties` (uniform `waterReflectionQuality`) vs `settings.glsl` (compile-time `ENABLE_WATER_REFLECTIONS`)
**Problem:** Runtime uniform cannot control compile-time feature flags.
**Impact:** Water reflection quality option has no effect.

### 9. MISSING SKY/TEXTURED SHADER FILES
**Files:** `shaders/gbuffers_skybasic.vsh/fsh`, `shaders/gbuffers_skytextured.vsh/fsh`
**Problem:** These exist but the sky rendering pipeline may not be properly connected to the composite passes.

### 10. GLSL ES PRECISION CONFLICTS
**Files:** `shaders/lib/settings.glsl` (lines 142-152) and `shaders/lib/compatibility.glsl` (lines 192-207)
**Problem:** Both files define `MOBILE_GLUES`, `PRECISION_HIGH`, etc. Duplicate definitions may cause conflicts.

### 11. BLOOM IMPLEMENTATION INCOMPLETE
**Files:** `shaders/final.fsh` (line 17), `common/colorgrading.glsl`
**Problem:** `extractBrightness` computes bloom color but there's no bloom blur/composite pass. The bloom texture (`colortex1`) is not populated with blurred bright pixels.
**Impact:** Bloom feature advertised but not functional.

---

## Minor Issues (Nice to Fix)

### 12. CHANGELOG VERSION MISMATCH
**File:** `CHANGELOG.md` shows v1.0.0 but project is being updated to v1.0.1

### 13. README ASSET REFERENCE
**File:** `README.md` line 5 references `assets/banner.png` which doesn't exist

### 14. COMPOSITE2.FSH REFERENCED BUT MISSING
**File:** Project structure mentions `composite2.fsh` but it's not in the build or source

### 15. UNUSED UNIFORMS
**File:** `shaders/lib/uniforms.glsl` declares many uniforms not used in shader code (e.g., `specularmap`, `customTexture*`, `shadowcolor*`, `noisetex`)

---

## MobileGlues Compatibility Assessment

### Current State
- GLSL ES 310 target in compatibility layer ✓
- Precision qualifiers defined ✓
- Texture function macros for ES ✓
- Fragment output layout for ES ✓

### Gaps
- No actual MobileGlues testing performed
- Compute shaders required in shaders.properties (not available on ES)
- 4 shadow cascades (ES recommends max 2)
- SSR enabled on HIGH (not supported on ES)
- 16-bit float textures (`RGBA16F`) may not be supported
- No fallback for missing extensions (`GL_EXT_color_buffer_float`, etc.)

---

## Build & Packaging Issues

### 16. ZIP STRUCTURE
The build script creates ZIP with internal directory `Eldoria-Shaders-1.21.11/` which becomes the root. Iris expects the ZIP root to contain `shaders/` directly. Current structure:
```
Eldoria-Shaders-1.21.11.zip
└── Eldoria-Shaders-1.21.11/
    └── shaders/
```
Should be:
```
Eldoria-Shaders-1.21.11.zip
└── shaders/
```

---

## Recommendations Priority Order

1. **Fix #version directive** - Move to shader file preambles
2. **Add common/ files to build.sh** - Critical for compilation
3. **Remove excessive iris.features.required** - Enable loading on standard Iris
4. **Add viewWidth/viewHeight uniforms** - Fix colorgrading compilation
5. **Fix water entity detection** - Use renderStage or material ID
6. **Connect profile QUALITY_PRESET to GLSL** - Via preprocessor or runtime
7. **Fix bloom implementation** - Add blur passes or remove feature
8. **Fix ZIP structure** - Ensure direct shaders/ at root
9. **Add MobileGlues fallbacks** - Disable compute/SSBO features, limit cascades
10. **Clean up unused uniforms** - Reduce shader complexity
11. **Update documentation** - Reflect actual implementation status

---

## Files Requiring Changes

| File | Priority | Issue |
|------|----------|-------|
| `shaders/lib/compatibility.glsl` | CRITICAL | #version directive |
| `build.sh` | CRITICAL | Missing common/ files |
| `shaders/shaders.properties` | CRITICAL | iris.features.required |
| `common/colorgrading.glsl` | CRITICAL | Missing uniforms |
| `shaders/composite.fsh` | CRITICAL | Water entity detection |
| `shaders/lib/settings.glsl` | HIGH | Precision conflicts, profile disconnect |
| `shaders/final.fsh` | HIGH | Bloom incomplete |
| `shaders/deferred.fsh` | HIGH | FRAG_OUT_4-7 ES compatibility |
| `profiles/*.properties` | HIGH | QUALITY_PRESET not connected |
| All `.vsh`/`.fsh` files | HIGH | Need explicit #version at top |

---

*Audit completed: 2026-12-10*
*Next: Begin Phase 2 - Fix build scripts and packaging*