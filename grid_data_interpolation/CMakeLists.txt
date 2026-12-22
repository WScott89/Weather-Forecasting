cmake_minimum_required(VERSION 3.23)

project(GridDataInterpolation C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

add_subdirectory(points)
add_subdirectory(kd_tree)
add_subdirectory(interpolation)
add_subdirectory(python)