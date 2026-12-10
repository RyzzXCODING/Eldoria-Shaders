#!/bin/bash
# Eldoria Shaders - Build & Release Script
# Creates release ZIP files for Minecraft 1.21.11 and 26.3

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RELEASE_DIR="$PROJECT_ROOT/release"
VERSION="1.0.1"
MC_VERSIONS=("1.21.11" "26.3")

echo "========================================"
echo "Eldoria Shaders Build Script v$VERSION"
echo "========================================"

# Clean and create release directory
rm -rf "$RELEASE_DIR"
mkdir -p "$RELEASE_DIR"

# Files to include in the shader pack
SHADER_FILES=(
    "shaders/shaders.properties"
    "README.md"
    "LICENSE"
    "CHANGELOG.md"
    "profiles/low.properties"
    "profiles/balanced.properties"
    "profiles/high.properties"
    "shaders/lib/settings.glsl"
    "shaders/lib/uniforms.glsl"
    "shaders/lib/compatibility.glsl"
    "shaders/lib/math.glsl"
    "shaders/gbuffers_terrain.vsh"
    "shaders/gbuffers_terrain.fsh"
    "shaders/gbuffers_entities.vsh"
    "shaders/gbuffers_entities.fsh"
    "shaders/gbuffers_water.vsh"
    "shaders/gbuffers_water.fsh"
    "shaders/gbuffers_skybasic.vsh"
    "shaders/gbuffers_skybasic.fsh"
    "shaders/gbuffers_skytextured.vsh"
    "shaders/gbuffers_skytextured.fsh"
    "shaders/gbuffers_clouds.vsh"
    "shaders/gbuffers_clouds.fsh"
    "shaders/gbuffers_hand.vsh"
    "shaders/gbuffers_hand.fsh"
    "shaders/gbuffers_weather.vsh"
    "shaders/gbuffers_weather.fsh"
    "shaders/shadow.vsh"
    "shaders/shadow.fsh"
    "shaders/shadowcomp.vsh"
    "shaders/shadowcomp.fsh"
    "shaders/deferred.vsh"
    "shaders/deferred.fsh"
    "shaders/composite.vsh"
    "shaders/composite.fsh"
    "shaders/composite1.fsh"
    "shaders/final.vsh"
    "shaders/final.fsh"
    "common/lighting.glsl"
    "common/shadows.glsl"
    "common/fog.glsl"
    "common/water.glsl"
    "common/atmosphere.glsl"
    "common/colorgrading.glsl"
    "common/utilities.glsl"
)

# Verify all files exist
echo "Verifying source files..."
for file in "${SHADER_FILES[@]}"; do
    if [[ ! -f "$PROJECT_ROOT/$file" ]]; then
        echo "ERROR: Missing file: $file"
        exit 1
    fi
done
echo "All source files present."

# Build for each Minecraft version
for MC_VER in "${MC_VERSIONS[@]}"; do
    echo ""
    echo "Building for Minecraft $MC_VER..."
    
    PACK_NAME="Eldoria-Shaders-$MC_VER"
    PACK_DIR="$RELEASE_DIR/$PACK_NAME"
    ZIP_PATH="$RELEASE_DIR/$PACK_NAME.zip"
    
    # Create pack directory structure (contents go directly in pack dir, no extra nesting)
    mkdir -p "$PACK_DIR"
    
    # Copy all shader files
    for file in "${SHADER_FILES[@]}"; do
        mkdir -p "$PACK_DIR/$(dirname "$file")"
        cp "$PROJECT_ROOT/$file" "$PACK_DIR/$file"
    done
    
    # Update shaders.properties with correct MC version
    sed -i "s/pack.minecraftVersion = .*/pack.minecraftVersion = $MC_VER/" "$PACK_DIR/shaders/shaders.properties"
    
    # Create ZIP with correct structure (shaders/ at root of ZIP)
    cd "$PACK_DIR"
    zip -r "$ZIP_PATH" . -x "*.DS_Store" "*/.git/*"
    
    # Verify ZIP integrity
    if unzip -t "$ZIP_PATH" > /dev/null; then
        echo "✓ ZIP integrity verified: $PACK_NAME.zip"
    else
        echo "✗ ZIP integrity check FAILED: $PACK_NAME.zip"
        exit 1
    fi
    
    # Generate checksums
    sha256sum "$ZIP_PATH" > "$ZIP_PATH.sha256"
    echo "✓ Checksum generated: $PACK_NAME.zip.sha256"
    
    # Clean up pack directory
    cd "$RELEASE_DIR"
    rm -rf "$PACK_NAME"
    
    echo "✓ Built: $ZIP_PATH"
done

echo ""
echo "========================================"
echo "Build Complete!"
echo "========================================"
echo ""
echo "Release artifacts in $RELEASE_DIR:"
ls -la "$RELEASE_DIR"/*.zip "$RELEASE_DIR"/*.sha256 2>/dev/null

echo ""
echo "To install:"
echo "  1. Copy the appropriate ZIP to your shaderpacks folder"
echo "  2. Select 'Eldoria Shaders' in Video Settings > Shader Packs"
echo ""
echo "Minecraft 1.21.11: Eldoria-Shaders-1.21.11.zip"
echo "Minecraft 26.3:    Eldoria-Shaders-26.3.zip"