find_package(Python REQUIRED COMPONENTS Interpreter Development.Module)

set(CYTHON_OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/griddata.c)

add_custom_command(
    OUTPUT ${CYTHON_OUTPUT}

    COMMAND
        ${Python_EXECUTABLE} -m cython
        --3str
        -o ${CYTHON_OUTPUT}
        ${CMAKE_CURRENT_SOURCE_DIR}/griddata.pyx

    DEPENDS
        ${CMAKE_CURRENT_SOURCE_DIR}/griddata.pyx
        ${CMAKE_CURRENT_SOURCE_DIR}/points.pxd
        ${CMAKE_CURRENT_SOURCE_DIR}/kd_tree.pxd
        ${CMAKE_CURRENT_SOURCE_DIR}/inverse_distance_weighting.pxd

    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}

    COMMENT "Compiling Cython source"
)

Python_add_library(
    griddata_module
    MODULE
    ${CYTHON_OUTPUT}
)

target_include_directories(griddata_module PRIVATE
    ${PROJECT_SOURCE_DIR}/points
    ${PROJECT_SOURCE_DIR}/kd_tree
    ${PROJECT_SOURCE_DIR}/interpolation
)

target_link_libraries(griddata_module PRIVATE
    points
    kd_tree
    interpolation
)

set_target_properties(griddata_module PROPERTIES
    OUTPUT_NAME griddata
)