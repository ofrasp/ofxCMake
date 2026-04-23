# ofxImGui — Dear ImGui integration for openFrameworks.
# Includes the bundled imgui sources (core + GLFW + OpenGL3/GLES backends).

set( NAME_ADDON  ofxImGui )
set( PATH_SRC    ${OF_DIRECTORY_ABSOLUTE}/addons/${NAME_ADDON}/src )
set( PATH_IMGUI  ${OF_DIRECTORY_ABSOLUTE}/addons/${NAME_ADDON}/libs/imgui )

# Core imgui sources
file( GLOB IMGUI_CORE_CPP  "${PATH_IMGUI}/src/*.cpp" )
# Backend sources (GLFW + OpenGL3/GLES)
file( GLOB IMGUI_BACKEND_CPP "${PATH_IMGUI}/backends/*.cpp" )
# ofxImGui wrapper sources
file( GLOB_RECURSE OFX_IMGUI_CPP "${PATH_SRC}/*.cpp" )

add_library( ${NAME_ADDON} STATIC
    ${IMGUI_CORE_CPP}
    ${IMGUI_BACKEND_CPP}
    ${OFX_IMGUI_CPP}
    )

target_include_directories( ${NAME_ADDON} PUBLIC
    ${PATH_SRC}
    ${PATH_IMGUI}/src
    ${PATH_IMGUI}/backends
    ${PATH_IMGUI}/extras
    )

target_compile_features( ${NAME_ADDON} PUBLIC cxx_std_17 )

# On Raspberry Pi (ARM / GLES) select the GLES2 backend at compile time
if( OF_TARGET_ARM )
    target_compile_definitions( ${NAME_ADDON} PUBLIC IMGUI_IMPL_OPENGL_ES2 )
endif()
