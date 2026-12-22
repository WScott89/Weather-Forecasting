from libc.stddef cimport size_t

cdef extern from "points.h":
    cdef struct point:
        double x
        double y

    cdef struct point_array:
        size_t length
        point* elements

    cdef struct index_array:
        size_t length
        size_t* elements

    cdef struct value_array:
        size_t length
        double* elements

    void assign_point(
        point_array arr, 
        double x,
        double y, 
        size_t index
    )
    void assign_value(
        value_array arr, 
        double v, 
        size_t index
    )

    point_array allocate_memory_point_array(
        size_t n
    )
    value_array allocate_memory_value_array(
        size_t n
    )

    index_array build_index_array(
        const point_array points
    )

    void free_point_array(
        point_array* arr
    )
    void free_index_array(
        index_array* arr
    )
    void free_value_array(
        value_array* arr
    )