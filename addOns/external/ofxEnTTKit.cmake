# ofxEnTTKit — ECS components and systems for openFrameworks types.
# Depends on ofxEnTT.

set( NAME_ADDON ofxEnTTKit )
set( PATH_SRC   ${OF_DIRECTORY_ABSOLUTE}/addons/${NAME_ADDON}/src )

file( GLOB_RECURSE OFX_ADDON_CPP "${PATH_SRC}/*.cpp" )
add_library( ${NAME_ADDON} STATIC ${OFX_ADDON_CPP} )

OF_find_header_directories( HEADERS_SOURCE ${PATH_SRC} )
target_include_directories( ${NAME_ADDON} PUBLIC ${HEADERS_SOURCE} )

target_compile_features( ${NAME_ADDON} PUBLIC cxx_std_17 )

# ofxEnTTKit requires EnTT headers
if( TARGET ofxEnTT )
    target_link_libraries( ${NAME_ADDON} PUBLIC ofxEnTT )
else()
    message( WARNING "ofxEnTTKit: ofxEnTT target not found — add ofxEnTT to OFX_ADDONS_ACTIVE" )
endif()
