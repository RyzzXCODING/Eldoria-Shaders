# Changelog

All notable changes to Eldoria Shaders will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
