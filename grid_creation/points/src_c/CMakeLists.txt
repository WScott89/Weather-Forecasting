cmake_minimum_required(VERSION 3.23)

project(Points LANGUAGES C)

add_library(PointLib)

target_sources(PointLib
    PRIVATE
        points.c

    PUBLIC 
        points.h
)

target_include_directories(PointLib
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}
)