# ofxFft — FFT for audio-reactive sketches.
# Bundles a kiss_fft fallback; optionally links system fftw3 if available.

set( NAME_ADDON ofxFft )
set( PATH_SRC   ${OF_DIRECTORY_ABSOLUTE}/addons/${NAME_ADDON}/src )
set( PATH_KISS  ${OF_DIRECTORY_ABSOLUTE}/addons/${NAME_ADDON}/libs/kiss )

file( GLOB_RECURSE OFX_FFT_CPP  "${PATH_SRC}/*.cpp" )
file( GLOB         KISS_FFT_C   "${PATH_KISS}/*.c"   )

add_library( ${NAME_ADDON} STATIC ${OFX_FFT_CPP} ${KISS_FFT_C} )

OF_find_header_directories( HEADERS_SOURCE ${PATH_SRC} )
target_include_directories( ${NAME_ADDON} PUBLIC
    ${HEADERS_SOURCE}
    ${PATH_KISS}
    )

target_compile_features( ${NAME_ADDON} PUBLIC cxx_std_17 )

# Link system fftw3 if installed (enables ofxFftw); otherwise only kiss_fft is used.
find_library( FFTW3_LIB NAMES fftw3 )
if( FFTW3_LIB )
    target_link_libraries( ${NAME_ADDON} PUBLIC ${FFTW3_LIB} )
    target_compile_definitions( ${NAME_ADDON} PUBLIC OFX_FFTW_ENABLED )
endif()
