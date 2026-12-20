cdef extern from "src_c/points.h":

    ctypedef struct point:
        double x
        double y

    ctypedef struct point_array:
        size_t length
        point* elements

    ctypedef struct index_array:
        size_t length
        size_t* elements

    ctypedef struct value_array:
        size_t length
        double* elements

    int assign_point(point_array arr, double x, double y, size_t index)

    int assign_value(value_array arr, double v, size_t index)

    point_array allocate_memory_point_array(size_t n)

    value_array allocate_memory_value_array(size_t n)

    index_array build_index_array(const point_array points)

    void free_point_array(point_array* arr)

    void free_index_array(index_array* arr)

    void free_value_array(value_array* arr)