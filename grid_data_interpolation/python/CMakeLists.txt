find_package(Python REQUIRED COMPONENTS Interpreter Development.Module)

set(CYTHON_SOURCE
    "${CMAKE_CURRENT_SOURCE_DIR}/_grid_interpolation.pyx"
)

set(CYTHON_OUTPUT
    "${CMAKE_CURRENT_BINARY_DIR}/_grid_interpolation.c"
)

set(CYTHON_DECLARATIONS
    "${CMAKE_CURRENT_SOURCE_DIR}/declarations"
)

if(NOT EXISTS "${CYTHON_SOURCE}")
    message(FATAL_ERROR "Cannot find ${CYTHON_SOURCE}")
endif()

add_custom_command(
    OUTPUT "${CYTHON_OUTPUT}"

    COMMAND
        ${Python_EXECUTABLE} -m cython
        -3
        -I "${CYTHON_DECLARATIONS}"
        -o "${CYTHON_OUTPUT}"
        "${CYTHON_SOURCE}"

    DEPENDS
        "${CYTHON_SOURCE}"
        "${CYTHON_DECLARATIONS}/points.pxd"
        "${CYTHON_DECLARATIONS}/kd_tree.pxd"
        "${CYTHON_DECLARATIONS}/inverse_distance_weighting.pxd"

    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"

    COMMENT "Generating C source from Cython"
    VERBATIM
)

Python_add_library(
    _grid_interpolation
    MODULE
    WITH_SOABI
    "${CYTHON_OUTPUT}"
)

target_include_directories(_grid_interpolation PRIVATE
    "${PROJECT_SOURCE_DIR}/points"
    "${PROJECT_SOURCE_DIR}/kd_tree"
    "${PROJECT_SOURCE_DIR}/interpolation"
)

target_link_libraries(_grid_interpolation PRIVATE
    points
    kd_tree
    interpolation
)

install(
    TARGETS _grid_interpolation
    LIBRARY DESTINATION grid_interpolation
    RUNTIME DESTINATION grid_interpolation
)