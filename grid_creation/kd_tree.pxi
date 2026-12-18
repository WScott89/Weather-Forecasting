include "points.pxi"

#----------- structs -----------#
cdef struct KDNode:
    """Stores a k-d tree node"""
    Point point
    int index
    int axis

    KDNode* right
    KDNode* left

#------------ helper functions ---------#
cdef void _swap(IndexArray indices, int a, int b):
    """Swaps two indices at index a & b of the IndexArray"""
    cdef int temp = indices.indices[a]
    indices.indices[a] = indices.indices[b]
    indices.indices[b] = temp

cdef int _compare_points(PointArray points, int a, int b, int axis):
    """Compares two points at a & b. Returns true if a > b"""
    # Uses either the x or y axis dependent on axis
    if axis == 0:
        value_a = points.point_array[a].x
        value_b = points.point_array[b].x
    else:
        value_a = points.point_array[a].y
        value_b = points.point_array[b].y

    # If points have distinct values
    if value_a != value_b:
        return value_a > value_b

    # Use the index as the tiebreaker
    return a > b
    
cdef int _partition(PointArray points, IndexArray indices, int low, int high, int axis):
    """ Partitions the given interval in IndexArray [low, high] into unordered values less than
        a pivot and unordered values greater than the pivot
    """
    # Find median position in indices
    cdef int mid = low + (high - low) // 2
    cdef int pivot

    # Median-of-three pivot selection, arranges low mid & high into ascending order
    if _compare_points(points, indices.indices[low], indices.indices[mid], axis):
        _swap(indices, low, mid)

    if _compare_points(points, indices.indices[low], indices.indices[high], axis):
        _swap(indices, low, high)

    if _compare_points(points, indices.indices[mid], indices.indices[high], axis):
        _swap(indices, mid, high)

    pivot = indices.indices[mid]

    cdef int i = low
    cdef int j = high


    while True:
        # Swap data values that are on the wrong side of the partition
        while _compare_points(points, indices.indices[i], pivot, axis):
            i += 1

        while _compare_points(points, pivot, indices.indices[j], axis):
            j -= 1

        # Terminates loop and returns pivot
        if i >= j:
            return j

        _swap(indices, i, j)

        i += 1
        j -= 1

cdef int _quickselect(PointArray points, IndexArray indices, int low, int high, int median, int axis):
    """Gets the median of points between [a, b] and partitions indices accordingly"""
    cdef int pivot_index

    while low < high:
        # Also partitions indices 
        pivot_index = _partition(points, indices, low, high, axis)

        if median <= pivot_index:
            high = pivot_index
        else:
            low = pivot_index + 1

    return median

cdef KDNode* _build_kd_node(Point point, int index, int axis, KDNode* right, KDNode* left):
    """Allocates a KD Node with given parameters"""
    # Allocate space for the KDNode
    cdef KDNode* node = <KDNode*>malloc(sizeof(KDNode))

    if node == NULL:
        raise MemoryError("Node not initialised")

    # Enters values in
    node.point = point
    node.index = index
    node.axis  = axis
    node.right = right
    node.left  = left

    return node

#---------- public functions ------------#
cdef KDNode* build_kd_tree(PointArray points, IndexArray indices, int start, int end, int depth = 0):
    """ Recursively builds a K-Dimensional Tree for Inverse Distance Weighting interpolation.
        The tree is constructed based on the points in the entered PointArray, the IndexArray
        being their indices. Start & end represent what part of the index list is being split
        at the level of recursion. The current recursion depth is given by depth.
    """
    cdef int median
    cdef int median_index

    cdef KDNode* right = NULL
    cdef KDNode* left  = NULL
    cdef KDNode* node  = NULL

    # When a base case is reached (end of the branch)
    if start >= end:
        return NULL

    # We only use 2 dimensions, longditude & latitude.
    # Find the current axis to split by (x or y) by depth MODULO 2 (Dimension)
    cdef int axis = depth % 2

    # Find median position
    median = start + (end - start) // 2

    # Partition around median
    _quickselect(points, indices, start, end-1, median, axis)

    # Retrieve original point index
    median_index = indices.indices[median]

    # Build child nodes recursively
    left  = build_kd_tree(points, indices, start, median, depth + 1)
    right = build_kd_tree(points, indices, median + 1, end, depth + 1)

    # Create current node
    node = _build_kd_node(points.point_array[median_index], median_index, axis, right, left)

    return node