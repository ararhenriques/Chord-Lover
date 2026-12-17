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
    find_package(Python3 3.9 REQUIRED COMPONENTS Interpreter)
    set(ENV{PYTHONDONTWRITEBYTECODE} 1)
    set(verifier "${Python3_EXECUTABLE}" -B "${PROJECT_SOURCE_DIR}/scripts/build_inputs.py")
    set(deps "${CMAKE_BINARY_DIR}/_deps")
    if(DEFINED FETCHCONTENT_BASE_DIR AND NOT FETCHCONTENT_BASE_DIR STREQUAL deps)
        message(FATAL_ERROR "Use explicit absolute source overrides and a private build root")
    endif()
    if(GODOTCPP_CUSTOM_API_FILE OR GODOTCPP_BUILD_PROFILE OR
       (DEFINED GODOTCPP_GDEXTENSION_DIR AND NOT GODOTCPP_GDEXTENSION_DIR STREQUAL "gdextension") OR
       (DEFINED GODOTCPP_PRECISION AND NOT GODOTCPP_PRECISION STREQUAL "single") OR
       (DEFINED GODOTCPP_GENERATE_TEMPLATE_GET_NODE AND NOT GODOTCPP_GENERATE_TEMPLATE_GET_NODE) OR
       NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
        message(FATAL_ERROR "Unverified binding configuration")
    endif()

    set(names godot_cpp)
    if(ANDROID)
        list(APPEND names oboe)
    endif()
    set(mode online)
    if(FETCHCONTENT_FULLY_DISCONNECTED)
        set(mode offline)
    endif()
    set(extension_output "${PROJECT_SOURCE_DIR}/godot/addons/chord_lover/bin")
    if(ANDROID)
        string(APPEND extension_output "/android/${CMAKE_BUILD_TYPE}/${ANDROID_ABI}")
    endif()
    set(sources "")
    foreach(name IN LISTS names)
        string(TOUPPER "${name}" key)
        set(${name}_source "${deps}/${name}-src")
        if(FETCHCONTENT_SOURCE_DIR_${key})
            set(${name}_source "${FETCHCONTENT_SOURCE_DIR_${key}}")
            if(NOT IS_ABSOLUTE "${${name}_source}" OR NOT IS_DIRECTORY "${${name}_source}")
                message(FATAL_ERROR "Missing or relative dependency override for ${name}")
            endif()
        endif()
        if("${${name}_source}" MATCHES ";")
            message(FATAL_ERROR "Unsupported dependency path")
        endif()
        list(APPEND sources "${${name}_source}")
    endforeach()
    # Populate and verify every dependency before evaluating any of them.
    execute_process(COMMAND ${verifier} prepare "${CMAKE_BINARY_DIR}" "${extension_output}" ${mode} ${sources}
        OUTPUT_VARIABLE stage OUTPUT_STRIP_TRAILING_WHITESPACE COMMAND_ERROR_IS_FATAL ANY)
    set(GODOT_CPP_SYSTEM_HEADERS ON CACHE BOOL "Treat godot-cpp headers as system headers" FORCE)
    set(GODOT_CPP_BUILD_TESTS OFF CACHE BOOL "Disable godot-cpp tests" FORCE)
    add_subdirectory("${godot_cpp_source}" "${deps}/godot_cpp-build")
    add_custom_target(verify_generator
        COMMAND ${verifier} generator "${godot_cpp_source}"
        VERBATIM)
    add_dependencies(generate_bindings verify_generator)
    add_custom_target(verify_bindings
        COMMAND ${verifier} bindings "${godot_cpp_source}" "${deps}/godot_cpp-build"
        VERBATIM)
    add_dependencies(verify_bindings generate_bindings)
    add_dependencies(godot-cpp verify_bindings)
    if(ANDROID)
        set(OBOE_BUILD_SAMPLES OFF CACHE BOOL "Disable Oboe samples" FORCE)
        set(OBOE_BUILD_TESTS OFF CACHE BOOL "Disable Oboe tests" FORCE)
        add_subdirectory("${oboe_source}" "${deps}/oboe-build")
    endif()
    add_subdirectory(godot_extension)
    execute_process(COMMAND ${verifier} publish "${stage}" COMMAND_ERROR_IS_FATAL ANY)
endif()
