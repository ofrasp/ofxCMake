
# ============================================================================
# ------------------------------ Compiler Flags ------------------------------

# ofRasp uses EnTT and other modern C++ features that require C++17.
set( OF_CXX_STANDARD "-std=c++17" )

# ARM-specific flags matching the Makefile platform configs.
set( OF_PLATFORM_CFLAGS "" )
if( CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64" )
    set( OF_PLATFORM_CFLAGS "-march=armv8-a -mcpu=cortex-a72 -mtune=cortex-a72 -fPIC -ftree-vectorize -Wno-psabi" )
elseif( CMAKE_SYSTEM_PROCESSOR MATCHES "armv7" )
    set( OF_PLATFORM_CFLAGS "-march=armv7 -mtune=cortex-a8 -mfpu=neon -mfloat-abi=hard -fPIC -ftree-vectorize -Wno-psabi" )
elseif( CMAKE_SYSTEM_PROCESSOR MATCHES "armv6" OR
        CMAKE_SYSTEM_PROCESSOR STREQUAL "arm" )
    set( OF_PLATFORM_CFLAGS "-marm -mfpu=vfp -mfloat-abi=hard -fPIC -ftree-vectorize -Wno-psabi" )
else()
    set( OF_PLATFORM_CFLAGS "-fPIC" )
endif()

set_source_files_properties( ${OF_SOURCE_FILES} PROPERTIES
    COMPILE_FLAGS "${OF_CXX_STANDARD} -Wall ${OF_PLATFORM_CFLAGS}" )

# ============================================================================
# ------------------------------ Compile and Link ----------------------------
add_executable( ${APP_NAME} ${${APP_NAME}_SOURCE_FILES} )

set_target_properties( ${APP_NAME} PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON )

set_target_properties( of_shared PROPERTIES POSITION_INDEPENDENT_CODE TRUE )
target_link_libraries( ${APP_NAME}
                        $<TARGET_FILE:of_shared>
                        ${OFX_ADDONS_ACTIVE}
                    )
