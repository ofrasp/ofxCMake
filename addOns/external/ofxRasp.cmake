# ofxRasp — Runtime singleton, ShortcutManager, and Edit mode overlay.
# Depends on ofxEnTTKit, ofxEnTTInspector, and ofxImGui.

set( NAME_ADDON ofxRasp )
set( PATH_SRC   ${OF_DIRECTORY_ABSOLUTE}/addons/${NAME_ADDON}/src )

file( GLOB_RECURSE OFX_ADDON_CPP "${PATH_SRC}/*.cpp" )
add_library( ${NAME_ADDON} STATIC ${OFX_ADDON_CPP} )

OF_find_header_directories( HEADERS_SOURCE ${PATH_SRC} )
target_include_directories( ${NAME_ADDON} PUBLIC ${HEADERS_SOURCE} )

target_compile_features( ${NAME_ADDON} PUBLIC cxx_std_17 )

foreach( _dep ofxEnTT ofxEnTTKit ofxEnTTInspector ofxImGui )
    if( TARGET ${_dep} )
        target_link_libraries( ${NAME_ADDON} PUBLIC ${_dep} )
    else()
        message( WARNING "ofxRasp: dependency '${_dep}' not found — add it to OFX_ADDONS_ACTIVE" )
    endif()
endforeach()
