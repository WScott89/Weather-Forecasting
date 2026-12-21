add_library(kd_tree
    kd_tree_creation.c
    kd_tree_lookup.c
)

target_include_directories(kd_tree PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_link_libraries(kd_tree PUBLIC
    points
)