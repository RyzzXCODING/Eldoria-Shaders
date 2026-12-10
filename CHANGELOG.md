# Changelog

All notable changes to Eldoria Shaders will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-10

### Added
- **ULTRA Quality Preset** (NEW)
  - Shadow resolution 8192, 4 cascades, 32 PCF samples, 128 block distance
  - 32 fog samples, water wave quality 4, 4 post-process passes
  - Enhanced lighting (sun intensity 1.15, full color grading)
  - Maximum water reflections with SSR
  - Full volumetric fog and atmospheric effects
  - High-intensity bloom (0.5) and post-processing
- **CUSTOM Quality Preset** (NEW)
  - Full manual control over every shader option
  - All settings exposed as user-configurable uniforms
  - Select CUSTOM to unlock complete manual tuning
- New profile files: `profiles/ultra.properties`, `profiles/custom.properties`
- Runtime quality helpers: `isUltraQuality()`, `isCustomQuality()`, `isPresetQuality()`
- Updated quality preset enum: LOW, BALANCED, HIGH, ULTRA, CUSTOM

### Changed
- Shadow quality system expanded from 3 to 5 tiers
- Quality helper functions now support ULTRA (3) and CUSTOM (4) presets
- Compile-time defaults for ULTRA/CUSTOM use maximum settings (8192 shadow map, 32 PCF samples)
- MobileGlues cascade cap still applies (max 2 cascades)
- Helper macros: `QUALITY_ULTRA`, `QUALITY_CUSTOM`, `IS_HIGH_QUALITY`, `IS_CUSTOM_QUALITY`

### Fixed
- Profile enum values now match shaders.properties (LOW, BALANCED, HIGH, ULTRA, CUSTOM)

## [1.0.1] - 2026-12-10

### Fixed
- **CRITICAL**: Fixed GLSL `#version` directive placement - moved from included file to each shader file preamble
- **CRITICAL**: Added missing `common/` directory files to build script (lighting.glsl, shadows.glsl, fog.glsl, water.glsl, atmosphere.glsl, colorgrading.glsl, utilities.glsl)
- **CRITICAL**: Removed excessive `iris.features.required` (CUSTOM_IMAGES, COMPUTE_SHADERS, SSBO) that prevented loading on standard Iris configurations
- **CRITICAL**: Fixed water entity detection in composite.fsh - now uses `renderStage == RENDER_STAGE_WATER` instead of hardcoded entity ID range
- **CRITICAL**: Added `viewWidth`/`viewHeight` uniforms (via `viewSize`) for film grain in colorgrading.glsl
- **CRITICAL**: Fixed ZIP packaging structure - shaders/ and common/ now at root of ZIP archive

### Changed
- Refactored compatibility layer to use `PLATFORM_DESKTOP`/`PLATFORM_MOBILE` defines instead of `#version` in included file
- Added runtime quality preset detection via `qualityPreset` uniform with helper functions (`getQualityPreset()`, `isLowQuality()`, etc.)
- Added MobileGlues-specific adjustments in settings.glsl (cascade limit, SSR/volumetric fog disable)
- Updated profile files to use correct enum values (LOW, BALANCED, HIGH) for qualityPreset
- Updated build script to include common/ directory and create proper ZIP structure

### Added
- Runtime quality scaling functions in settings.glsl for dynamic quality adjustment
- MobileGlues compatibility improvements (cascade limit, feature fallbacks)
- Comprehensive audit report (AUDIT_REPORT.md)

### Technical
- All shader files now have `#version 330 compatibility` as first line
- Compatibility layer detects `GL_ES` for MobileGlues automatically
- Removed duplicate precision qualifier definitions between compatibility.glsl and settings.glsl

## [1.0.0] - 2026-12-09

### Added
- **Medieval Lighting System**
  - Warm sunlight with natural color temperature shifts
  - Soft directional shadows with PCF filtering
  - Ambient lighting with sky/ground contributions
  - Torch flickering and lantern glow effects
  - Sunrise/sunset golden hour transitions
  - Configurable brightness, contrast, and warmth

- **Atmospheric Rendering**
  - Exponential distance fog with height falloff
  - Biome-aware fog tinting (14+ biome categories)
  - Morning mist at dawn near sea level
  - Mountain haze at high elevations
  - Rain/storm atmosphere enhancement
  - Smooth weather transitions
  - Underwater fog with biome-specific colors

- **Enhanced Water**
  - Multi-layered animated wave displacement
  - Depth-based water color (shallow to deep)
  - Planar reflections (BALANCED) + SSR (HIGH)
  - Fresnel-based specular highlights
  - Sun glint on wave crests
  - Underwater caustics and color absorption
  - Shoreline foam effects

- **Sky & Clouds**
  - Procedural sky gradient with time-of-day blending
  - Physically-sized sun/moon with glow
  - Moon phase rendering (8 phases)
  - Twinkling star field (3 layers)
  - Volumetric clouds with silver lining
  - Custom Nether/End dimension skies

- **Shadow Rendering**
  - Cascaded shadow mapping (1-4 cascades)
  - PCF filtering (4/8/16 samples by preset)
  - Slope-scaled bias for acne prevention
  - Contact hardening shadows (HIGH)
  - Colored shadows for stained glass

- **Environmental Effects**
  - Foliage wind animation
  - Enhanced rain/snow particles
  - Fire/smoke appearance improvements
  - Volumetric light shafts (HIGH)

- **Post Processing**
  - ACES filmic tone mapping
  - Medieval color grading (Lift/Gamma/Gain)
  - Bloom extraction and additive blend
  - Configurable vignette
  - Saturation, contrast, gamma controls
  - Subtle film grain

- **Quality Presets**
  - LOW: Performance-focused (1024 shadows, no soft shadows)
  - BALANCED: Default (2048 shadows, 2 cascades, PCF8)
  - HIGH: Quality-focused (4096 shadows, 4 cascades, PCF16, SSR)

- **Compatibility**
  - Iris Shaders 1.6+ (Minecraft 1.21.11, 26.3)
  - MobileGlues (OpenGL ES 3.0+/3.2)
  - Sodium compatibility
  - Fabric rendering environment
  - Resource pack support
  - Connected Textures (CTM) via Iris

- **Configuration**
  - 25+ user-configurable shader options
  - Organized into 6 categories (Quality, Lighting, Shadows, Water, Atmosphere, Post Process)
  - Profile system (low/balanced/high.properties)

- **Documentation**
  - Comprehensive README.md
  - This CHANGELOG.md
  - MIT LICENSE

### Technical
- Modular GLSL architecture with 7 shared modules
- Compatibility layer for Desktop/OpenGL ES
- Iris feature detection (IS_IRIS, feature flags)
- Minecraft version detection macros
- Renderer vendor detection for workarounds
- Precision qualifiers for MobileGlues

## [Unreleased]

### Planned
- Distant Horizons compatibility shaders
- PBR resource pack support (optional)
- Custom noise textures for clouds/fog
- More biome-specific atmosphere variants
- Shader option for colorblind modes
- Automated screenshot comparison testing