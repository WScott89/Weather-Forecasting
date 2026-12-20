from libc.stdlib cimport malloc, free

include "points.pxi"
include "kd_tree.pxi"
include "kd_tree_queries.pxi"

cdef struct WeightArray:
    """ Stores weights used for Inverse Distance Weighting interpolation """
    int k
    int* indices
    double* values

cdef WeightArray allocate_memory_weight_array(int k):
    """ Allocates memory for a WeightArray struct with a given length k. THIS FUNCTION DOES NOT
        POPULATE THE ARRAY
    """
    cdef double* w_arr
    cdef int* i_arr
    cdef WeightArray weights

    if k < 0:
        raise IndexError("Length bcannot be negative o")

    # Allocate memory for the weight array
    w_arr = <double*>malloc(k * sizeof(double))

    # Checks memory was allocated
    if w_arr == NULL:
        raise MemoryError("Array not initialised")

    # Alloate memory for the indices array
    i_arr = <int*>malloc(k * sizeof(int))

    # Checks memory was allocated
    if i_arr == NULL:
        free(weights.values)
        raise MemoryError("Array not initialised")

    weights.k = k
    weights.indices = i_arr
    weights.values = w_arr

    return weights

cdef void _assign_weight(WeightArray arr, double weight, int index, int value_index):
    """Assigns a singular weight in the WeightArray"""
    if index < 0 or index >= arr.k:
        raise IndexError("Index out of range")

    arr.values[index] = weight
    arr.indices[index] = value_index

cdef void free_weight_array(WeightArray arr):
    if arr.values != NULL:
        free(arr.values)
        arr.values = NULL

    if arr.indices != NULL:
        free(arr.indices)
        arr.indices = NULL

    arr.k = 0

cdef int get_idw_weights(KDNode* tree, Point target, WeightArray weights, int k):
    """ Finds the weights which will be used for interpolatin values.
        Returns  -1 stuct unless a point matches the exact position of the target then returns the
        index of theat point. 
    """
    cdef int num_points = k
    cdef QueryReturn* nearest
    cdef int result_count = 0
    cdef int i
    cdef int exact_index = -1

    cdef double weight

    if k < 1:
        num_points = 5

    # Find nearest points
    nearest = query_nearest_points(tree, target, num_points, &result_count)

    try:
        for i in range(result_count):
            # If coordinates match
            if nearest[i].distance == 0.0:
                exact_index = nearest[i].index
                break

            # Inverse-square weighting
            # Formula is 1/d2 but since we already have the squared distance
            # No sqrt or squaring is needed
            weight = 1.0 / nearest[i].distance

            _assign_weight(weights, weight, i, nearest[i].index)

    finally:
        # Delete heap
        clear_heap(nearest)

    return exact_index

cdef double interpolate_value(WeightArray weights, ValueArray given_values):
    """ Interpolates a point using the given WeightArray and ValueArray. Uses Inverse Distance
        Weighting interpolation
    """
    cdef int k = weights.k

    cdef double weighted_sum = 0.0
    cdef double weight_sum = 0.0
    cdef double value

    for i in range(k):
        # Get value for a point
        value = given_values.values[weights.indices[i]]

        weighted_sum += weights.values[i] * value
        weight_sum += weights.values[i]

    if weight_sum == 0.0:
        raise ZeroDivisionError("Cannot interpolate without valid weights")

    return weighted_sum / weight_sum
    