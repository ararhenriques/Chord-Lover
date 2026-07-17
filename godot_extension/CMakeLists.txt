add_library(chord_lover_godot SHARED
    src/chord_synth_stream.cpp
    src/register_types.cpp
)

if(ANDROID)
    target_sources(chord_lover_godot PRIVATE src/android_audio_driver.cpp)
endif()

target_include_directories(chord_lover_godot PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_link_libraries(chord_lover_godot PRIVATE godot-cpp chord_lover_core)
if(ANDROID)
    target_link_libraries(chord_lover_godot PRIVATE oboe)
endif()
target_compile_features(chord_lover_godot PRIVATE cxx_std_17)

if(ANDROID)
    set_target_properties(chord_lover_godot PROPERTIES
        PREFIX "lib"
        LIBRARY_OUTPUT_DIRECTORY "${PROJECT_SOURCE_DIR}/godot/addons/chord_lover/bin/android/${CMAKE_BUILD_TYPE}/${ANDROID_ABI}"
    )
else()
    set_target_properties(chord_lover_godot PROPERTIES
        PREFIX ""
        RUNTIME_OUTPUT_DIRECTORY "${PROJECT_SOURCE_DIR}/godot/addons/chord_lover/bin"
        LIBRARY_OUTPUT_DIRECTORY "${PROJECT_SOURCE_DIR}/godot/addons/chord_lover/bin"
    )
endif()

if(MSVC)
    target_compile_options(chord_lover_godot PRIVATE /W4 /permissive- /experimental:external /external:anglebrackets /external:W0 /wd4189)
else()
    target_compile_options(chord_lover_godot PRIVATE
        -Wall
        -Wextra
        -Wpedantic
        -Wno-gnu-anonymous-struct
        -Wno-nested-anon-types
        -Wno-unused-parameter
        -Wno-unused-variable
    )
endif()
