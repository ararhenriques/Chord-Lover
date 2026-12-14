cmake_minimum_required(VERSION 3.19)

project(chord_lover VERSION 0.1.0 LANGUAGES CXX)

option(CHORD_LOVER_BUILD_TESTS "Build native unit tests" ON)
option(CHORD_LOVER_BUILD_DEMO "Build the offline audio demo renderer" ON)
option(CHORD_LOVER_BUILD_GODOT_EXTENSION "Build the Godot GDExtension adapter" ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(CHORD_LOVER_BUILD_TESTS)
    enable_testing()
endif()

add_subdirectory(native)

if(CHORD_LOVER_BUILD_GODOT_EXTENSION)
    include(FetchContent)
    find_package(Python3 REQUIRED COMPONENTS Interpreter)
    set(ENV{PYTHONDONTWRITEBYTECODE} 1)
    # Check existing sources before FetchContent can replace a foreign directory.
    function(verified_dependency name label url pin)
        string(TOUPPER "${name}" key)
        set(source "${FETCHCONTENT_SOURCE_DIR_${key}}")
        if(NOT source)
            set(source "${FETCHCONTENT_BASE_DIR}/${name}-src")
        endif()
        if(EXISTS "${source}" OR IS_SYMLINK "${source}" OR FETCHCONTENT_SOURCE_DIR_${key})
            execute_process(
                COMMAND "${Python3_EXECUTABLE}" -B "${PROJECT_SOURCE_DIR}/scripts/provenance.py"
                        "${label}" "${source}" "${pin}"
                OUTPUT_FILE "${CMAKE_BINARY_DIR}/${name}-inputs.json"
                COMMAND_ERROR_IS_FATAL ANY)
            set(FETCHCONTENT_SOURCE_DIR_${key} "${source}")
        endif()
        FetchContent_Declare(${name} GIT_REPOSITORY "${url}" GIT_TAG "${pin}")
        FetchContent_MakeAvailable(${name})
        execute_process(
            COMMAND "${Python3_EXECUTABLE}" -B "${PROJECT_SOURCE_DIR}/scripts/provenance.py"
                    "${label}" "${${name}_SOURCE_DIR}" "${pin}"
            OUTPUT_FILE "${CMAKE_BINARY_DIR}/${name}-inputs.json"
            COMMAND_ERROR_IS_FATAL ANY)
    endfunction()
    set(GODOT_CPP_SYSTEM_HEADERS ON CACHE BOOL "Treat godot-cpp headers as system headers" FORCE)
    set(GODOT_CPP_BUILD_TESTS OFF CACHE BOOL "Disable godot-cpp tests" FORCE)
    verified_dependency(godot_cpp godot-cpp https://github.com/godotengine/godot-cpp.git
        60b5a4196de8442b43b32ba68ebe1e79cfcb762f)
    if(ANDROID)
        set(OBOE_BUILD_SAMPLES OFF CACHE BOOL "Disable Oboe samples" FORCE)
        set(OBOE_BUILD_TESTS OFF CACHE BOOL "Disable Oboe tests" FORCE)
        verified_dependency(oboe oboe https://github.com/google/oboe.git
            a81bb9f87d4105b84b682685d3bfbb5beca371d1)
    endif()
    add_subdirectory(godot_extension)
endif()
