# ofxImGuiFileDialog — Dear ImGui file dialog wrapper for openFrameworks.
# Depends on ofxImGui.

set( NAME_ADDON ofxImGuiFileDialog )
set( PATH_ADDON ${OF_DIRECTORY_ABSOLUTE}/addons/${NAME_ADDON} )

set( OFX_ADDON_CPP
    "${PATH_ADDON}/libs/ImGuiFileDialog/ImGuiFileDialog.cpp"
)

add_library( ${NAME_ADDON} STATIC ${OFX_ADDON_CPP} )

target_include_directories( ${NAME_ADDON} PUBLIC
    "${PATH_ADDON}/src"
    "${PATH_ADDON}/libs/ImGuiFileDialog"
)

target_compile_features( ${NAME_ADDON} PUBLIC cxx_std_17 )

if( TARGET ofxImGui )
    target_link_libraries( ${NAME_ADDON} PUBLIC ofxImGui )
else()
    message( WARNING "ofxImGuiFileDialog: dependency 'ofxImGui' not found — add it to OFX_ADDONS_ACTIVE" )
endif()
