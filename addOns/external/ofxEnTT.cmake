# ofxEnTT — header-only EnTT ECS library
# Headers live in addons/ofxEnTT/libs/ (single-file entt/entt.hpp style).

set( NAME_ADDON ofxEnTT )
set( PATH_LIBS  ${OF_DIRECTORY_ABSOLUTE}/addons/${NAME_ADDON}/libs )

include_directories( ${PATH_LIBS} )

# Header-only: create an INTERFACE target so other addons can depend on it.
if( NOT TARGET ${NAME_ADDON} )
    add_library( ${NAME_ADDON} INTERFACE )
    target_include_directories( ${NAME_ADDON} INTERFACE ${PATH_LIBS} )
endif()
