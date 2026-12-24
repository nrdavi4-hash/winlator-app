
cmake_minimum_required(VERSION 3.22.1)

add_library(
    vortekmemory
    SHARED
    VortekMemory.cpp
)

find_library(
    log-lib
    log
)

target_link_libraries(
    vortekmemory
    ${log-lib}
)
