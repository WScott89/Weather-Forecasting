include "points.pxi"
include "kd_tree.pxi"
include "kd_tree_queries.pxi"

cdef double idw_interpolation(KDNode* tree, given_values, Point target, int k):
    """ Interpolates a numerical value for a given point (target) in space using near points and
        weighting based on the inverse of the distance. k is the amount of other points to be used
        and power is how nearby points are weighted by distance. 
    """
    cdef int num_points = k
    cdef QueryReturn* nearest
    cdef int result_count = 0
    cdef int i

    cdef double weighted_sum = 0.0
    cdef double weight_sum   = 0.0
    cdef double weight
    cdef double value

    if k < 1:
        num_points = 5

    # Find nearest points
    nearest = query_nearest_points(tree, target, num_points, &result_count)

    try:
        for i in range(result_count):

            # Get value currently being used
            value = given_values.values[nearest[i].index]

            # If coordinates match
            if nearest[i].distance == 0.0:
                return value

            # Inverse-square weighting
            # Formula is 1/d2 but since we already have the squared distance
            # No sqrt or squaring is needed
            weight = 1.0 / nearest[i].distance

            weighted_sum += weight * value
            weight_sum += weight

        return weighted_sum / weight_sum

    finally:
        # Delete heap
        clear_heap(nearest)
    