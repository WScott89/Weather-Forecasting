from libc.stdlib cimport malloc, free

# ------------- Structs ---------- #
cdef struct Point:
    """ Stores a two dimensional point: (x, y). Both x and y are stored as doubles
    """
    double x
    double y

cdef struct PointArray:
    """ Stores an array of two dimensional points: (x, y) from the Point struct and
        the length of the array.
    """
    int length
    Point* points

cdef struct IndexArray:
    """ Stores an array of indices representing the position of points in a PointArray
        e.g. [0, 1, 2, ... , n-1] if there is n many points.
    """
    int length
    int* index

# ------------- Helper functions ------------- #
cdef void _assign_point(PointArray arr, double x, double y, int index) except *:
    """Assigns a singular point in the PointArray"""
    if index < 0 or index >= arr.length:
        raise IndexError("Index out of range")

    arr.points[index].x = x
    arr.points[index].y = y

# ------------ Public functions -------------- # 
cdef PointArray allocate_memory_point_array(int n):
    """ Allocates memory for a PointArray struct with a given length n. THIS FUNCTION DOES NOT
        POPULATE THE ARRAY
    """
    cdef Point* arr = NULL
    cdef PointArray points

    if n <= 0:
        raise IndexError("Length bcannot be negative or zero")

    # Allocate memory for the array
    arr = <Point*>malloc(length * sizeof(Point))

    # Checks memory was allocated
    if arr == NULL:
        raise MemoryError("Array not initialised")

    points.length = n
    points.points = arr

    return points

cdef void populate_point_array(PointArray arr, list points) except *:
    """ Takes a python list; points; and populates the given PointArray struct to store it.
        The list points should be in the format [point, point, ...] where each point is either a
        binomial tuple or list e.g. (x, y) or [x, y]
    """
    cdef int i

    if len(points) != arr.length:
        raise ValueError("Array/List lengths do not match")

    # Allocate points
    for i in range(arr.length):
        _assign_point(arr, points[i][0], points[i][1], i)

cdef IndexArray build_index_array(const PointArray point_arr):
    """ Builds an IndexArray to correspond to the PointArray which will be used in the construction
        & use of the K-Dimensional tree.
    """
    cdef int length = point_arr.length
    cdef int i
    cdef int* arr = NULL
    cdef IndexArray indices

    indices.length = length

    if length <= 0:
        raise IndexError("Length cannot be negative or zero")

    # Allocate memory for the IndexArray
    arr = <int*>malloc(length * sizeof(int))

    # Checks memory was allocated
    if arr == NULL:
        raise MemoryError("Memory allocation failed")

    # Populate array
    for i in range(length):
        arr[i] = i

    indices.index = arr

    return indices

cdef void free_point_array(PointArray arr):
    if arr.points != NULL:
        free(points)
        arr.points = NULL

    arr.length = 0

cdef void free_index_array(IndexArray arr):
    if arr.index != NULL:
        free(index)
        arr.index = NULL

    arr.length = 0