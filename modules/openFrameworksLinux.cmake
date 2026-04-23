# ============================================================================
# ---------------------------- Source Files ----------------------------------
list( APPEND OF_SOURCE_FILES
        ${OF_DIRECTORY_ABSOLUTE}/libs/openFrameworks/video/ofGstUtils.cpp
        ${OF_DIRECTORY_ABSOLUTE}/libs/openFrameworks/video/ofGstVideoGrabber.cpp
        ${OF_DIRECTORY_ABSOLUTE}/libs/openFrameworks/video/ofGstVideoPlayer.cpp
        )

# ============================================================================
# ----------------------- Platform / Architecture Detection ------------------

# Map CMAKE_SYSTEM_PROCESSOR to the OF lib sub-folder name used by download_libs
# and apothecary (linux64, linuxarmv6l, linuxarmv7l, linuxaarch64).
if( CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64" )
    set( OF_LIBS_PLATFORM "linuxaarch64" )
    set( OF_TARGET_ARM    TRUE )
    set( OF_TARGET_ARM64  TRUE )
elseif( CMAKE_SYSTEM_PROCESSOR MATCHES "armv7" )
    set( OF_LIBS_PLATFORM "linuxarmv7l" )
    set( OF_TARGET_ARM    TRUE )
elseif( CMAKE_SYSTEM_PROCESSOR MATCHES "armv6" OR
        CMAKE_SYSTEM_PROCESSOR STREQUAL "arm" )
    set( OF_LIBS_PLATFORM "linuxarmv6l" )
    set( OF_TARGET_ARM    TRUE )
else()
    set( OF_LIBS_PLATFORM "linux64" )
    set( OF_TARGET_ARM    FALSE )
endif()

message( STATUS "ofxCMake: OF_LIBS_PLATFORM = ${OF_LIBS_PLATFORM}" )

# ============================================================================
# --------------------------- Include Folders --------------------------------

list( APPEND OF_CORE_HEADERS ${OF_DIRECTORY_ABSOLUTE}/libs/kiss/include )

# ============================================================================
# ------------------------------ Prebuilt Libraries --------------------------

# Helper: resolve a prebuilt .a, falling back to a system library name.
# Usage: of_resolve_lib( <outvar> <full-path-to-.a> <fallback-lib-name> )
macro( of_resolve_lib outvar prebuilt_path fallback_name )
    if( EXISTS "${prebuilt_path}" )
        set( ${outvar} "${prebuilt_path}" )
    else()
        find_library( _ofl_${outvar} NAMES ${fallback_name} )
        if( _ofl_${outvar} )
            set( ${outvar} "${_ofl_${outvar}}" )
        else()
            message( WARNING "ofxCMake: could not find '${prebuilt_path}' or system lib '${fallback_name}'" )
            set( ${outvar} "" )
        endif()
    endif()
endmacro()

of_resolve_lib( _LIB_KISS
    "${OF_DIRECTORY_ABSOLUTE}/libs/kiss/lib/${OF_LIBS_PLATFORM}/libkiss.a"
    "kiss_fft" )

of_resolve_lib( _LIB_TESS2
    "${OF_DIRECTORY_ABSOLUTE}/libs/tess2/lib/${OF_LIBS_PLATFORM}/libtess2.a"
    "tess2" )

set( OF_CORE_LIBS ${_LIB_KISS} ${_LIB_TESS2} )

# Poco — prefer prebuilt, fall back to system poco libs
set( _POCO_COMPONENTS
    PocoCrypto PocoFoundation PocoNet PocoNetSSL PocoUtil PocoXML PocoJSON )
set( _POCO_LIB_DIR
    "${OF_DIRECTORY_ABSOLUTE}/libs/poco/lib/${OF_LIBS_PLATFORM}" )

foreach( _pc ${_POCO_COMPONENTS} )
    if( EXISTS "${_POCO_LIB_DIR}/lib${_pc}.a" )
        list( APPEND OF_CORE_LIBS "${_POCO_LIB_DIR}/lib${_pc}.a" )
    else()
        find_library( _ofl_${_pc} NAMES ${_pc} )
        if( _ofl_${_pc} )
            list( APPEND OF_CORE_LIBS "${_ofl_${_pc}}" )
        else()
            message( WARNING "ofxCMake: Poco component '${_pc}' not found" )
        endif()
    endif()
endforeach()

# glfw — prefer prebuilt, fall back to system
set( _GLFW_PREBUILT
    "${OF_DIRECTORY_ABSOLUTE}/libs/glfw/lib/${OF_LIBS_PLATFORM}/libglfw3.a" )
if( EXISTS "${_GLFW_PREBUILT}" )
    list( APPEND OF_CORE_LIBS "${_GLFW_PREBUILT}" )
else()
    find_package( glfw3 QUIET )
    if( glfw3_FOUND )
        list( APPEND OF_CORE_LIBS glfw )
    else()
        find_library( _ofl_glfw NAMES glfw glfw3 )
        if( _ofl_glfw )
            list( APPEND OF_CORE_LIBS "${_ofl_glfw}" )
        else()
            message( WARNING "ofxCMake: glfw not found as prebuilt or system library" )
        endif()
    endif()
endif()

# fmodex — x86/x64 only; skip on ARM
if( NOT OF_TARGET_ARM )
    set( _FMODEX_PATH
        "${OF_DIRECTORY_ABSOLUTE}/libs/fmodex/lib/linux64/libfmodex.so" )
    if( EXISTS "${_FMODEX_PATH}" )
        list( APPEND OF_CORE_LIBS "${_FMODEX_PATH}" )
    endif()
endif()

# ============================================================================
# ----------------------------- System Frameworks ----------------------------
set( CMAKE_MODULE_PATH
    "${CMAKE_MODULE_PATH}"
    "${CMAKE_CURRENT_LIST_DIR}" )

find_package( PkgConfig REQUIRED )
find_package( GStreamer REQUIRED )

PKG_SEARCH_MODULE( ALSA  REQUIRED alsa )
PKG_SEARCH_MODULE( CAIRO REQUIRED cairo )

include_directories( ${CAIRO_INCLUDE_DIRS} )
include_directories( ${ALSA_INCLUDE_DIRS} )
include_directories( ${GSTREAMER_APP_INCLUDE_DIRS} )
include_directories( ${GSTREAMER_BASE_INCLUDE_DIRS} )
include_directories( ${GSTREAMER_VIDEO_INCLUDE_DIRS} )

# Base frameworks shared by all Linux targets
set( OF_CORE_FRAMEWORKS
        z
        gstapp-1.0
        gstvideo-1.0
        gstbase-1.0
        gstreamer-1.0
        udev
        fontconfig
        freetype
        sndfile
        openal
        ssl
        crypto
        pulse-simple
        pulse
        asound
        pangocairo-1.0
        gdk_pixbuf-2.0
        cairo-gobject
        pango-1.0
        cairo
        gio-2.0
        gobject-2.0
        glib-2.0
        mpg123
        dl
        pthread
        freeimage
        boost_filesystem
        boost_system
        )

if( OF_TARGET_ARM )
    # Raspberry Pi / ARM: use GLES + EGL; desktop GL/GLEW/X11 extras are not needed.
    # GLESv2 and EGL are found via pkg-config on Raspbian/Pi OS.
    PKG_SEARCH_MODULE( GLESV2 REQUIRED glesv2 )
    PKG_SEARCH_MODULE( EGL    REQUIRED egl )
    include_directories( ${GLESV2_INCLUDE_DIRS} )
    include_directories( ${EGL_INCLUDE_DIRS} )
    list( APPEND OF_CORE_FRAMEWORKS
            GLESv2
            EGL
            X11
            dl
            )
    if( OF_TARGET_ARM64 )
        # aarch64 Pi 3/4/5: no -latomic needed in most toolchains but add rt
        list( APPEND OF_CORE_FRAMEWORKS rt )
    else()
        # armv6/v7: -latomic may be needed; add rt
        list( APPEND OF_CORE_FRAMEWORKS atomic rt )
    endif()
    add_compile_definitions(
        TARGET_RASPBERRY_PI
        TARGET_OPENGLES
        TARGET_OPENGLES2
        )
else()
    # Desktop Linux (x86_64): full OpenGL + X11 window stack
    list( APPEND OF_CORE_FRAMEWORKS
            GLEW
            GLU
            GL
            gtk-3
            gdk-3
            atk-1.0
            glut
            X11
            Xrandr
            Xxf86vm
            Xinerama
            Xcursor
            Xi
            )
endif()