from libc.stdlib cimport malloc, free

cdef struct Point:
    """Stores a two dimensional point: (x, y)"""
    double x
    double y

cdef class PointArray:
    """Stores an array of two dimensional points: (x, y) and the length of this array"""
    cdef int length
    cdef Point* point_array

    def __cinit__(self, int list_length):
        self.length = list_length
        self.point_array = NULL

        # Allocate space for the array
        self.point_array = <Point*>malloc(
            self.length * sizeof(Point)
        )

        # When the array has not been allocated space
        if self.point_array == NULL and self.length > 0:
            raise MemoryError("Array initialisation failed")

    def __dealloc__(self):
        # Deallocates the pointer to the array
        if self.point_array != NULL:
            free(self.point_array)

    def __len__(self):
        return self.length

    cdef _assign_point(self, int index, double x, double y):
        if index < 0 or index >= self.length:
            return IndexError("Point index out of range")

        self.point_array[index].x = x
        self.point_array[index].y = y

    cdef get_point(self, int index):
        if index < 0 or index >= self.length:
            return IndexError("Point index out of range")

        return self.point_array[index]

def InitialisePointArray(point_list: list) -> PointArray:
    """ Takes a python list :point_list: and initialises a PointArray object to store it.
        The list should be in the format [point, point, ...] where each point is either a
        binomial tuple or list e.g. [x, y] or (x, y).
    """
    cdef int list_length = len(point_list)
    cdef int i
    cdef PointArray array = PointArray(list_length)
    
    for i in range(list_length):
        array._assign_point(
            i,
            point_list[i][0], 
            point_list[i][1]
        )

    return array

cdef class IndexArray:
    """Stores an array of indices corresponding to points in the point array"""
    cdef int* indices
    cdef int length

    def __cinit__(self, int length):
        self.length = length
        self.indices = NULL

        # Allocate space for indices
        self.indices = <int*>malloc(
            length * sizeof(int)
        )

        # Check indices was allocated
        if self.indices == NULL:
            raise MemoryError("Array initialisation failed")

    def __dealloc__(self):
        if self.indices != NULL:
            free(self.indices)

def BuildIndicesArray(const PointArray points):
    """ Creates an IndexArray of indices corresponding to the points in the PointArray entered. These
        indices are used for the creation of a k-d tree.
    """
    cdef int length = points.length
    cdef int i
    cdef IndexArray indices = IndexArray(length)

    for i in range(length):
        indices.indices[i] = i

    return indices