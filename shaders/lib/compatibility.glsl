// Eldoria Shaders - Compatibility Layer
// Handles differences between Iris, OptiFine, MobileGlues, and GLSL versions

#ifndef ELDORIA_COMPATIBILITY_GLSL
#define ELDORIA_COMPATIBILITY_GLSL

// ============================================================================
// GLSL VERSION & PROFILE
// ============================================================================
// Use compatibility profile for maximum compatibility
// Version 330 for desktop, 310 es for MobileGlues
#if defined(GL_ES) || defined(MOBILE_GLUES)
    #version 310 es
    #define COMPATIBILITY_PROFILE 0
    #define GLSL_VERSION 310
#else
    #version 330 compatibility
    #define COMPATIBILITY_PROFILE 1
    #define GLSL_VERSION 330
#endif

// ============================================================================
// IRIS FEATURE DETECTION
// ============================================================================
#ifdef IS_IRIS
    #define HAS_IRIS_FEATURES 1
    #define HAS_CUSTOM_IMAGES 1
    #define HAS_COMPUTE_SHADERS 1
    #define HAS_SSBO 1
    #define HAS_REVERSED_CULLING 1
    #define HAS_SEPARATE_ENTITY_DRAWS 1
    #define HAS_BEGIN_PASS 1
    #define HAS_SETUP_PASS 1
    #define HAS_SHADOW_TRANSLUCENT 1
    #define HAS_ENTITY_SHADOW_DISTANCE_MUL 1
    #define IRIS_VERSION_NUM 10600 // 1.6.0+
#else
    #define HAS_IRIS_FEATURES 0
    #define HAS_CUSTOM_IMAGES 0
    #define HAS_COMPUTE_SHADERS 0
    #define HAS_SSBO 0
    #define HAS_REVERSED_CULLING 0
    #define HAS_SEPARATE_ENTITY_DRAWS 0
    #define HAS_BEGIN_PASS 0
    #define HAS_SETUP_PASS 0
    #define HAS_SHADOW_TRANSLUCENT 0
    #define HAS_ENTITY_SHADOW_DISTANCE_MUL 0
    #define IRIS_VERSION_NUM 0
#endif

// ============================================================================
// MINECRAFT VERSION DETECTION
// ============================================================================
// MC_VERSION is provided by Iris/OptiFine as integer (e.g., 12111 for 1.21.11)
#ifndef MC_VERSION
    #define MC_VERSION 12111
#endif

#define MC_VERSION_MAJOR (MC_VERSION / 10000)
#define MC_VERSION_MINOR ((MC_VERSION / 100) % 100)
#define MC_VERSION_PATCH (MC_VERSION % 100)

#define IS_MC_1_21 (MC_VERSION_MAJOR == 1 && MC_VERSION_MINOR >= 21)
#define IS_MC_1_21_11 (MC_VERSION == 12111)
#define IS_MC_26_3 (MC_VERSION == 2603)

// ============================================================================
// RENDERER DETECTION
// ============================================================================
#ifdef GL_VENDOR
    #define VENDOR_NVIDIA (gl_Vendor == "NVIDIA Corporation")
    #define VENDOR_AMD (gl_Vendor == "ATI Technologies Inc." || gl_Vendor == "Advanced Micro Devices, Inc.")
    #define VENDOR_INTEL (gl_Vendor == "Intel" || gl_Vendor == "Intel Inc.")
    #define VENDOR_APPLE (gl_Vendor == "Apple")
    #define VENDOR_MESA (gl_Vendor == "Mesa" || gl_Vendor == "Mesa/X.org")
    #define VENDOR_MOBILE (gl_Vendor == "Qualcomm" || gl_Vendor == "ARM" || gl_Vendor == "Imagination Technologies" || gl_Vendor == "Mali")
#else
    #define VENDOR_NVIDIA 0
    #define VENDOR_AMD 0
    #define VENDOR_INTEL 0
    #define VENDOR_APPLE 0
    #define VENDOR_MESA 0
    #define VENDOR_MOBILE 0
#endif

// ============================================================================
// EXTENSION HANDLING
// ============================================================================
#if COMPATIBILITY_PROFILE
    // Desktop compatibility profile - most extensions available
    #extension GL_ARB_gpu_shader5 : enable
    #extension GL_ARB_shader_texture_lod : enable
    #extension GL_ARB_texture_cube_map_array : enable
    #extension GL_ARB_shading_language_420pack : enable
    #extension GL_ARB_explicit_attrib_location : enable
    #extension GL_ARB_explicit_uniform_location : enable
    #extension GL_ARB_separate_shader_objects : enable
#else
    // OpenGL ES 3.1 - limited extensions
    #extension GL_OES_standard_derivatives : enable
    #extension GL_OES_EGL_image_external : enable
    #extension GL_OES_EGL_image_external_essl3 : enable
    #extension GL_EXT_shader_texture_lod : enable
    #extension GL_EXT_shader_io_blocks : enable
    #extension GL_EXT_geometry_shader : enable
    #extension GL_EXT_tessellation_shader : enable
    #extension GL_EXT_shader_implicit_conversions : enable
    #extension GL_EXT_color_buffer_float : enable
    #extension GL_EXT_float_blend : enable
#endif

// ============================================================================
// TEXTURE FUNCTIONS COMPATIBILITY
// ============================================================================
// texture() vs texture2D() / textureCube() etc.
#if GLSL_VERSION >= 330 || defined(GL_ES)
    #define TEXTURE2D(tex, coord) texture(tex, coord)
    #define TEXTURE2D_LOD(tex, coord, lod) textureLod(tex, coord, lod)
    #define TEXTURE2D_GRAD(tex, coord, dPdx, dPdy) textureGrad(tex, coord, dPdx, dPdy)
    #define TEXTURE_CUBE(tex, coord) texture(tex, coord)
    #define TEXTURE_CUBE_LOD(tex, coord, lod) textureLod(tex, coord, lod)
    #define TEXTURE_2D_ARRAY(tex, coord) texture(tex, coord)
    #define TEXTURE_2D_ARRAY_LOD(tex, coord, lod) textureLod(tex, coord, lod)
    #define TEXTURE_SHADOW(tex, coord) texture(tex, coord)
    #define TEXTURE_SHADOW_LOD(tex, coord, lod) textureLod(tex, coord, lod)
#else
    #define TEXTURE2D(tex, coord) texture2D(tex, coord)
    #define TEXTURE2D_LOD(tex, coord, lod) texture2DLod(tex, coord, lod)
    #define TEXTURE2D_GRAD(tex, coord, dPdx, dPdy) texture2DGrad(tex, coord, dPdx, dPdy)
    #define TEXTURE_CUBE(tex, coord) textureCube(tex, coord)
    #define TEXTURE_CUBE_LOD(tex, coord, lod) textureCubeLod(tex, coord, lod)
    #define TEXTURE_2D_ARRAY(tex, coord) texture2DArray(tex, coord)
    #define TEXTURE_2D_ARRAY_LOD(tex, coord, lod) texture2DArrayLod(tex, coord, lod)
    #define TEXTURE_SHADOW(tex, coord) shadow2D(tex, coord)
    #define TEXTURE_SHADOW_LOD(tex, coord, lod) shadow2DLod(tex, coord, lod)
#endif

// ============================================================================
// FRAGMENT OUTPUT COMPATIBILITY
// ============================================================================
#if COMPATIBILITY_PROFILE
    // Desktop: use gl_FragData for multiple render targets
    #define FRAG_OUT_0 gl_FragData[0]
    #define FRAG_OUT_1 gl_FragData[1]
    #define FRAG_OUT_2 gl_FragData[2]
    #define FRAG_OUT_3 gl_FragData[3]
    #define FRAG_OUT_4 gl_FragData[4]
    #define FRAG_OUT_5 gl_FragData[5]
    #define FRAG_OUT_6 gl_FragData[6]
    #define FRAG_OUT_7 gl_FragData[7]
    #define FRAG_COLOR gl_FragColor
#else
    // ES: use layout locations
    #define FRAG_OUT_0 fragColor0
    #define FRAG_OUT_1 fragColor1
    #define FRAG_OUT_2 fragColor2
    #define FRAG_OUT_3 fragColor3
    #define FRAG_OUT_4 fragColor4
    #define FRAG_OUT_5 fragColor5
    #define FRAG_OUT_6 fragColor6
    #define FRAG_OUT_7 fragColor7
    #define FRAG_COLOR fragColor
    
    layout(location = 0) out vec4 fragColor0;
    layout(location = 1) out vec4 fragColor1;
    layout(location = 2) out vec4 fragColor2;
    layout(location = 3) out vec4 fragColor3;
    layout(location = 4) out vec4 fragColor4;
    layout(location = 5) out vec4 fragColor5;
    layout(location = 6) out vec4 fragColor6;
    layout(location = 7) out vec4 fragColor7;
#endif

// ============================================================================
// VARYING/IN/OUT COMPATIBILITY
// ============================================================================
#if GLSL_VERSION >= 330 || defined(GL_ES)
    #define VARYING_IN in
    #define VARYING_OUT out
    #define ATTRIBUTE in
    #define VARYING_CENTROID centroid in
#else
    #define VARYING_IN varying
    #define VARYING_OUT varying
    #define ATTRIBUTE attribute
    #define VARYING_CENTROID centroid varying
#endif

// ============================================================================
// PRECISION QUALIFIERS (MobileGlues / ES)
// ============================================================================
#ifdef GL_ES
    precision highp float;
    precision highp int;
    precision highp sampler2D;
    precision highp samplerCube;
    precision highp sampler2DArray;
    precision highp sampler2DShadow;
    precision highp samplerCubeShadow;
    #define PRECISION_HIGH highp
    #define PRECISION_MED mediump
    #define PRECISION_LOW lowp
#else
    #define PRECISION_HIGH
    #define PRECISION_MED
    #define PRECISION_LOW
#endif

// ============================================================================
// MATRIX FUNCTIONS COMPATIBILITY
// ============================================================================
#if GLSL_VERSION >= 420 || defined(GL_ES)
// inverse() and transpose() are built-in
#else
    // Older GLSL might need manual implementation
    // (handled by Iris patcher usually)
#endif

// ============================================================================
// DERIVATIVE FUNCTIONS
// ============================================================================
#if defined(GL_OES_standard_derivatives) || GLSL_VERSION >= 330
    #define HAS_DERIVATIVES 1
    #define DDX(x) dFdx(x)
    #define DDY(x) dFdy(x)
    #define FWDIDTH(x) fwidth(x)
#else
    #define HAS_DERIVATIVES 0
    #define DDX(x) vec3(0.0)
    #define DDY(x) vec3(0.0)
    #define FWDIDTH(x) vec3(0.0)
#endif

// ============================================================================
// INTEGER FUNCTIONS
// ============================================================================
#if GLSL_VERSION >= 330 || defined(GL_ES)
    #define HAS_BITWISE 1
    #define BITFIELD_EXTRACT(value, offset, bits) bitfieldExtract(value, offset, bits)
    #define BITFIELD_INSERT(base, insert, offset, bits) bitfieldInsert(base, insert, offset, bits)
    #define BIT_COUNT(x) bitCount(x)
    #define FIND_LSB(x) findLSB(x)
    #define FIND_MSB(x) findMSB(x)
#else
    #define HAS_BITWISE 0
    #define BITFIELD_EXTRACT(value, offset, bits) 0
    #define BITFIELD_INSERT(base, insert, offset, bits) 0
    #define BIT_COUNT(x) 0
    #define FIND_LSB(x) 0
    #define FIND_MSB(x) 0
#endif

// ============================================================================
// ATOMIC OPERATIONS (SSBO)
// ============================================================================
#if HAS_SSBO && (GLSL_VERSION >= 430 || defined(GL_ES))
    #define HAS_ATOMICS 1
#else
    #define HAS_ATOMICS 0
#endif

// ============================================================================
// SUBROUTINE / DYNAMIC DISPATCH
// ============================================================================
#if GLSL_VERSION >= 400
    #define HAS_SUBROUTINES 1
#else
    #define HAS_SUBROUTINES 0
#endif

// ============================================================================
// WORKAROUNDS & FIXES
// ============================================================================

// MobileGlues: some drivers have issues with non-constant loop bounds
// Use constant bounds where possible
#ifdef MOBILE_GLUES
    #define LOOP_UNROLL [unroll]
    #define BRANCH_FLATTEN [flatten]
    #define BRANCH_DONT_FLATTEN [branch]
#else
    #define LOOP_UNROLL
    #define BRANCH_FLATTEN
    #define BRANCH_DONT_FLATTEN
#endif

// Intel integrated graphics: avoid complex branching in fragment shaders
#ifdef VENDOR_INTEL
    #define AVOID_COMPLEX_BRANCHING 1
#else
    #define AVOID_COMPLEX_BRANCHING 0
#endif

// NVIDIA: supports conservative depth
#ifdef VENDOR_NVIDIA
    #define HAS_CONSERVATIVE_DEPTH 1
#else
    #define HAS_CONSERVATIVE_DEPTH 0
#endif

// ============================================================================
// SHADER PACK VERSION CHECK
// ============================================================================
#define ELDORIA_VERSION_MAJOR 1
#define ELDORIA_VERSION_MINOR 0
#define ELDORIA_VERSION_PATCH 0
#define ELDORIA_VERSION_STRING "1.0.0"

#endif // ELDORIA_COMPATIBILITY_GLSL