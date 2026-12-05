cmake_minimum_required(VERSION 3.16)
project(anon_strike_game_core LANGUAGES CXX)

add_library(anonstrike_game_core STATIC
    src/game_core.cpp
    src/lobby.cpp
    src/lobby_presentation.cpp
)
target_include_directories(anonstrike_game_core PUBLIC include)
target_compile_features(anonstrike_game_core PUBLIC cxx_std_17)
set_target_properties(anonstrike_game_core PROPERTIES POSITION_INDEPENDENT_CODE ON)

add_executable(anonstrike_game_core_tests tests/game_core_tests.cpp)
target_link_libraries(anonstrike_game_core_tests PRIVATE anonstrike_game_core)

enable_testing()
add_test(NAME anonstrike_game_core_tests COMMAND anonstrike_game_core_tests)
