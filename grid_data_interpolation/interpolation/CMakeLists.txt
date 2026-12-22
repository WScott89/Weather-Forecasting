add_library(interpolation
    inverse_distance_weighting.c
)

target_include_directories(interpolation PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_link_libraries(interpolation PUBLIC
    kd_tree
    points
)