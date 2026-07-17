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
    set(GODOT_CPP_SYSTEM_HEADERS ON CACHE BOOL "Treat godot-cpp headers as system headers" FORCE)
    set(GODOT_CPP_BUILD_TESTS OFF CACHE BOOL "Disable godot-cpp tests" FORCE)
    FetchContent_Declare(
        godot_cpp
        GIT_REPOSITORY https://github.com/godotengine/godot-cpp.git
        GIT_TAG 4.5
        GIT_SHALLOW TRUE
        GIT_PROGRESS TRUE
    )
    FetchContent_MakeAvailable(godot_cpp)
    if(ANDROID)
        FetchContent_Declare(
            oboe
            GIT_REPOSITORY https://github.com/google/oboe.git
            GIT_TAG 1.10.0
            GIT_SHALLOW TRUE
            GIT_PROGRESS TRUE
        )
        set(OBOE_BUILD_SAMPLES OFF CACHE BOOL "Disable Oboe samples" FORCE)
        set(OBOE_BUILD_TESTS OFF CACHE BOOL "Disable Oboe tests" FORCE)
        FetchContent_MakeAvailable(oboe)
    endif()
    add_subdirectory(godot_extension)
endif()
