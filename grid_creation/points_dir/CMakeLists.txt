add_library(points
    points.c
)

target_include_directories(points PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}
)