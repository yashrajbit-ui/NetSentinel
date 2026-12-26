cmake_minimum_required(VERSION 3.16)
project(NetSentinel VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_executable(netsentinel
    src/main.cpp
    src/pcap_reader.cpp
    src/packet_parser.cpp
)

target_include_directories(netsentinel PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)

if(MSVC)
    target_compile_options(netsentinel PRIVATE /W4)
else()
    target_compile_options(netsentinel PRIVATE -Wall -Wextra -Wpedantic)
endif()

add_executable(netsentinel-analyze
    src/analytics.cpp
    src/pcap_reader.cpp
    src/packet_parser.cpp
)
target_include_directories(netsentinel-analyze PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(MSVC)
    target_compile_options(netsentinel-analyze PRIVATE /W4)
else()
    target_compile_options(netsentinel-analyze PRIVATE -Wall -Wextra -Wpedantic)
endif()
