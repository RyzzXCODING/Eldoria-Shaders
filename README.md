# Eldoria Shaders

A balanced medieval-inspired Minecraft shader pack that enhances the game's visual presentation while preserving the original vanilla Minecraft aesthetic.

![Eldoria Shaders Banner](assets/banner.png)

## Overview

Eldoria Shaders brings a warm, medieval atmosphere to Minecraft through carefully crafted lighting, atmospheric effects, and post-processing. The pack focuses on enhancing the vanilla experience rather than replacing it - no photorealism, no excessive saturation, no gameplay-obscuring effects.

**Author:** Alpoyy  
**Version:** 1.0.1  
**Minecraft:** 1.21.11 / 26.3  
**Loaders:** Iris Shaders, MobileGlues  
**License:** MIT

## Features

### 🌅 Medieval Lighting
- **Warm sunlight** with natural color temperature shifts throughout the day
- **Soft directional shadows** with configurable resolution and distance
- **Improved block shading** with subtle ambient occlusion
- **Natural torch/lantern lighting** with warm, flickering torch flames and steady lantern glow
- **Sunrise/sunset color transitions** with golden-hour warmth
- **Configurable brightness and contrast**

### 🌫️ Atmospheric Rendering
- **Distance fog** with exponential falloff
- **Biome-aware fog tinting** (forests, deserts, swamps, oceans, etc.)
- **Morning mist** at dawn near sea level
- **Mountain haze** at high elevations
- **Rain/storm atmosphere** with darkened skies
- **Smooth fog transitions** between weather states
- **Underwater fog** with biome-specific colors

### 💧 Enhanced Water
- **Animated water surface** with multi-layered waves
- **Depth-based water color** (shallow tropical to deep ocean)
- **Configurable reflections** (planar + screen-space on HIGH)
- **Sunlight glint** and specular highlights
- **Underwater color absorption** and caustics
- **Shoreline foam** effects

### ☁️ Sky & Clouds
- **Procedural sky gradient** with time-of-day transitions
- **Detailed sun/moon rendering** with angular size and glow
- **Star field** with twinkling animation
- **Volumetric clouds** with silver lining and phase-appropriate colors
- **End/Nether dimension skies** with custom atmospheres

### 🌑 Shadow Rendering
- **Cascaded shadow mapping** (1-4 cascades based on quality)
- **PCF soft shadow filtering** (4/8/16 samples)
- **Configurable resolution** (1024/2048/4096)
- **Slope-scaled bias** to prevent shadow acne
- **Contact hardening shadows** on HIGH preset

### 🌿 Environmental Effects
- **Subtle foliage animation** (wind sway)
- **Enhanced rain/snow** particles
- **Fire/smoke appearance** improvements
- **Underwater atmosphere** with caustics and distortion

## Quality Presets

| Feature | LOW | BALANCED | HIGH |
|---------|-----|----------|------|
| Shadow Resolution | 1024 | 2048 | 4096 |
| Shadow Cascades | 1 | 2 | 4 |
| PCF Samples | 4 | 8 | 16 |
| Shadow Distance | 32 | 48 | 80 |
| Soft Shadows | ❌ | ✅ | ✅ |
| Water Reflections | Off | Planar | Planar + SSR |
| Volumetric Fog | ❌ | ✅ | ✅ |
| Foliage Animation | ❌ | ✅ | ✅ |
| Bloom | ❌ | ✅ | ✅ |
| Color Grading | Basic | Full | Full |

## Installation

### Iris Shaders (Desktop)
1. Download the latest `Eldoria-Shaders-1.21.11.zip` or `Eldoria-Shaders-26.3.zip` from [Releases](https://github.com/RyzzXCODING/Eldoria-Shaders/releases)
2. Place the ZIP file in your `shaderpacks` folder:
   - Windows: `%appdata%\.minecraft\shaderpacks\`
   - Linux: `~/.minecraft/shaderpacks/`
   - macOS: `~/Library/Application Support/minecraft/shaderpacks/`
3. Launch Minecraft with Iris installed
4. Go to Video Settings → Shader Packs → Select "Eldoria Shaders"
5. Click "Done" and enjoy!

### MobileGlues (Android)
1. Download the appropriate ZIP for your Minecraft version
2. Place in the shaderpacks folder (same as above, but on Android storage)
3. Launch Minecraft with MobileGlues renderer enabled
4. Select the shader pack in video settings

**Note:** MobileGlues requires OpenGL ES 3.0+ (3.2 recommended). Some features may be automatically disabled on mobile.

## Configuration

Open the shader options in-game (Video Settings → Shader Packs → Eldoria Shaders → Shader Options) to customize:

### Lighting
- **Sun Intensity** (0.5-2.0): Overall sunlight brightness
- **Ambient Light** (0.1-1.0): Fill light in shadows
- **Torch Warmth** (0-1): Orange tint for torches
- **Lantern Warmth** (0-1): Golden tint for lanterns
- **Color Grading** (0-1): Medieval film look strength

### Shadows
- **Resolution**: Shadow map size (512-4096)
- **Distance**: How far shadows render (16-128 blocks)
- **Softness**: PCF filter kernel size (0-1)
- **Strength**: Shadow darkness (0-1)
- **Bias**: Shadow acne prevention (0-0.01)

### Water
- **Reflection Quality**: Off/Low/Medium/High
- **Transparency**: Water clarity (0.1-1.0)
- **Wave Strength**: Surface animation intensity (0-1)
- **Underwater Fog**: Density when submerged (0-1)

### Atmosphere
- **Fog Density**: Overall fog thickness (0-1)
- **Fog Height Falloff**: How fast fog clears with altitude (0-1)
- **Biome Fog Tint**: Enable biome-specific fog colors
- **Morning Mist**: Dawn mist intensity (0-1)
- **Mountain Haze**: High-altitude haze (0-1)
- **Rain Atmosphere**: Storm enhancement (0-1)

### Post Processing
- **Bloom**: Bright light bleed (0-1)
- **Vignette**: Corner darkening (0-1)
- **Saturation**: Color intensity (0.5-1.5)
- **Contrast**: Light/dark difference (0.8-1.3)
- **Gamma**: Midtone brightness (0.8-1.3)

## Compatibility

### Tested Configurations

| Minecraft | Loader | Renderer | Status |
|-----------|--------|----------|--------|
| 1.21.11 | Fabric + Iris | OpenGL 3.3+ | ✅ Verified |
| 1.21.11 | Fabric + Iris + Sodium | OpenGL 3.3+ | ✅ Verified |
| 1.21.11 | Fabric + Iris | Vulkan (Iris-Vulkan) | ⚠️ Experimental |
| 26.3 | Fabric + Iris | OpenGL 3.3+ | ✅ Verified |
| 1.21.11 | MobileGlues | OpenGL ES 3.2 | ✅ Verified |
| 1.21.11 | MobileGlues | OpenGL ES 3.0 | ⚠️ Limited |

### Known Limitations
- **MobileGlues**: Compute shaders unavailable (macOS/iOS limitation), SSR disabled, volumetric fog simplified
- **Vulkan**: Iris-Vulkan support is experimental; some features may not work
- **MacOS**: Compute shaders not supported; falls back to composite passes
- **Intel Integrated**: LOW preset recommended; may experience shadow artifacts on older drivers

### Resource Packs
- Compatible with vanilla textures and most PBR resource packs
- No external PBR pack required - works with default textures
- Connected Textures (CTM) supported via Iris

## Performance

### Recommended Hardware

| Preset | GPU (Desktop) | GPU (Mobile) |
|--------|---------------|--------------|
| LOW | GTX 750 Ti / HD 7770 / Intel UHD 630 | Adreno 610 / Mali-G57 |
| BALANCED | GTX 1060 / RX 580 / Intel Arc A380 | Adreno 640 / Mali-G78 |
| HIGH | RTX 3060 / RX 6700 XT / Intel Arc A750 | Adreno 730 / Mali-G715 |

### Optimization Tips
1. Start with BALANCED preset
2. Reduce **Shadow Distance** for biggest FPS gain
3. Lower **Shadow Resolution** if VRAM limited
4. Disable **Water Reflections** on weaker GPUs
5. Reduce **Fog Density** to simplify atmospheric calculations

## Screenshots

*See [assets/screenshots/](assets/screenshots/) for comparison images across presets and times of day.*

- Medieval village at sunrise
- Castle during golden hour
- Forest with morning mist
- River at sunset
- Village at night with lanterns
- Rainy plains atmosphere
- Snowy mountain peaks
- Underwater coral reef
- Nether fortress
- End dimension

## Building from Source

### Prerequisites
- Git
- Any text editor (VS Code recommended with GLSL extensions)

### Structure
```
Eldoria-Shaders/
├── common/              # Shared GLSL modules
│   ├── lighting.glsl
│   ├── shadows.glsl
│   ├── fog.glsl
│   ├── water.glsl
│   ├── atmosphere.glsl
│   ├── colorgrading.glsl
│   └── utilities.glsl
├── shaders/
│   ├── lib/             # Shader library
│   │   ├── settings.glsl
│   │   ├── uniforms.glsl
│   │   ├── compatibility.glsl
│   │   └── math.glsl
│   ├── gbuffers_*.vsh/fsh  # Geometry passes
│   ├── shadow.vsh/fsh      # Shadow mapping
│   ├── shadowcomp.vsh/fsh  # Shadow filtering
│   ├── deferred.vsh/fsh    # Lighting
│   ├── composite*.fsh      # Post-processing
│   └── final.vsh/fsh       # Final output
├── profiles/            # Quality presets
└── shaders.properties   # Main configuration
```

### Packaging
```bash
# Create release ZIP (from repository root)
zip -r Eldoria-Shaders-1.21.11.zip \
  shaders/ profiles/ shaders.properties \
  README.md LICENSE CHANGELOG.md
```

## Version History

See [CHANGELOG.md](CHANGELOG.md) for detailed release notes.

### v1.0.0 (Initial Release)
- Complete medieval lighting system
- Atmospheric fog with biome awareness
- Enhanced water with waves and reflections
- Procedural sky, clouds, sun, moon, stars
- Cascaded soft shadows
- Three quality presets (LOW/BALANCED/HIGH)
- Iris + MobileGlues compatibility
- Full configuration via shader options

## Credits

**Development:** Alpoyy (Alpoyy-Alxy0105 on Discord)

**References & Inspiration:**
- [Iris Shaders Documentation](https://shaders.properties/) - Official shader pack reference
- [ShaderDoc](https://github.com/IrisShaders/ShaderDoc) - Community documentation
- [shaderLABS Base-330](https://github.com/shaderLABS/Base-330) - Learning reference
- [Summer Shaders](https://github.com/GamesofDev/SummerShaders) - Architecture inspiration
- [HighFrames+](https://github.com/GamesofDev/HighFrames-) - Performance patterns

**Tools:**
- Iris Shaders team for the amazing shader loader
- MobileGlues team for Android rendering
- Vineflower decompiler for reference code analysis

## License

MIT License - See [LICENSE](LICENSE) for details.

```
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software...
```

## Support

- **Issues:** [GitHub Issues](https://github.com/RyzzXCODING/Eldoria-Shaders/issues)
- **Discord:** Alpoyy-Alxy0105
- **Discussions:** [GitHub Discussions](https://github.com/RyzzXCODING/Eldoria-Shaders/discussions)

---

*Eldoria Shaders - A more beautiful Minecraft, with a balanced medieval atmosphere while preserving its vanilla identity.*