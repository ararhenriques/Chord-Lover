add_library(chord_lover_core STATIC
    src/harmony.cpp
    src/sample_data.cpp
    src/synth_engine.cpp
    src/wav_recorder.cpp
)

set_target_properties(chord_lover_core PROPERTIES POSITION_INDEPENDENT_CODE ON)

target_include_directories(chord_lover_core
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/include
)

target_compile_features(chord_lover_core PUBLIC cxx_std_17)

if(MSVC)
    target_compile_options(chord_lover_core PRIVATE /W4 /permissive-)
else()
    target_compile_options(chord_lover_core PRIVATE -Wall -Wextra -Wpedantic)
endif()

if(CHORD_LOVER_BUILD_TESTS)
    add_executable(chord_lover_core_tests tests/core_tests.cpp)
    target_link_libraries(chord_lover_core_tests PRIVATE chord_lover_core)
    add_test(NAME chord_lover_core_tests COMMAND chord_lover_core_tests)
endif()

if(CHORD_LOVER_BUILD_DEMO)
    add_executable(chord_lover_render_demo tools/render_demo.cpp)
    target_link_libraries(chord_lover_render_demo PRIVATE chord_lover_core)
endif()
