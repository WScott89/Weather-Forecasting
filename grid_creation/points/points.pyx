from py_declarations cimport (
    point, 
    point_array,
    index_array,
    value_array,
    assign_point,
    assign_value,
    allocate_memory_point_array,
    allocate_memory_value_array,
    build_index_array,
    free_point_array,
    free_value_array,
    free_index_array
)

cdef point_array create_c_point_array(list[tuple] points):
    cdef size_t n = len(points)
    cdef point_array arr
    cdef size_t i = 0
    cdef int res

    arr = allocate_memory_point_array(n)

    if arr.length == 0:
        raise Exception
    
    for i in range(n):
        res = assign_point(arr, points[i][0], points[i][1], i)

        if res != 0:
            raise Exception

    return arr

cdef value_array create_c_value_array(list[float] values):
    cdef size_t n = len(values)
    cdef value_array arr
    cdef size_t i = 0
    cdef int res

    arr = allocate_memory_value_array(n)

    if arr.length == 0:
        raise Exception

    for i in  range(n):
        res = assign_value(arr, values[i], i)

        if res != 0:
            raise Exception

    return arr