cmake_minimum_required(VERSION 3.16)
project(anon_strike_game_core LANGUAGES CXX)

option(ANON_BUILD_TESTS "Build host-side game-core tests" ON)

add_library(anonstrike_game_core STATIC
    src/game_core.cpp
    src/lobby.cpp
    src/lobby_presentation.cpp
)
target_include_directories(anonstrike_game_core PUBLIC include)
target_compile_features(anonstrike_game_core PUBLIC cxx_std_17)
set_target_properties(anonstrike_game_core PROPERTIES POSITION_INDEPENDENT_CODE ON)

# Xash3D Android ARM64 loads this shared object as the ANON STRIKE server DLL.
add_library(anonstrike_server SHARED src/xash_server_module.cpp)
target_link_libraries(anonstrike_server PRIVATE anonstrike_game_core)
target_compile_features(anonstrike_server PRIVATE cxx_std_17)
target_compile_options(anonstrike_server PRIVATE -Wall -Wextra -Wpedantic)
set_target_properties(anonstrike_server PROPERTIES
    OUTPUT_NAME "anonstrike_server_android_arm64"
    PREFIX "lib"
    SUFFIX ".so"
)

if(ANON_BUILD_TESTS)
    add_executable(anonstrike_game_core_tests tests/game_core_tests.cpp)
    target_link_libraries(anonstrike_game_core_tests PRIVATE anonstrike_game_core)
    enable_testing()
    add_test(NAME anonstrike_game_core_tests COMMAND anonstrike_game_core_tests)
endif()
