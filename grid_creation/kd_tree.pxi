from libc.stdlib cimport malloc, free

#----------- structs -----------#
cdef struct KDNode:
    """Stores a k-d tree node"""
    Point point
    int index
    int axis

    KDNode* right
    KDNode* left

#------------ helper functions ---------#
cdef void _swap(IndexArray arr, int a, int b):
    """Swaps two indices at index a & b of the IndexArray"""
    cdef int temp = arr.index[a]
    arr.index[a] = arr.index[b]
    arr.index[b] = temp

cdef int _compare_points(PointArray arr, int a, int b, int axis):
    """Compares two points at a & b. Returns true if a > b"""
    cdef double value_a
    cdef double value_b

    # Uses either the x or y axis dependent on axis
    if axis == 0:
        value_a = arr.points[a].x
        value_b = arr.points[b].x
    else:
        value_a = arr.points[a].y
        value_b = arr.points[b].y

    # If points have distinct values
    if value_a != value_b:
        return value_a > value_b

    # Use the index as the tiebreaker
    return a > b
    
cdef int _partition(PointArray p_arr, IndexArray i_arr, int low, int high, int axis):
    """ Partitions the given interval in IndexArray [low, high] into unordered values less than
        a pivot and unordered values greater than the pivot
    """
    # Find median position in indices
    cdef int mid = low + (high - low) // 2
    cdef int pivot

    # Median-of-three pivot selection, arranges low mid & high into ascending order
    if _compare_points(p_arr, i_arr.index[low], i_arr.index[mid], axis):
        _swap(i_arr, low, mid)

    if _compare_points(p_arr, i_arr.index[low], i_arr.index[high], axis):
        _swap(i_arr, low, high)

    if _compare_points(p_arr, i_arr.index[mid], i_arr.index[high], axis):
        _swap(i_arr, mid, high)

    pivot = i_arr.index[mid]

    cdef int i = low
    cdef int j = high


    while True:
        # Swap data values that are on the wrong side of the partition
        while _compare_points(p_arr, i_arr.index[i], pivot, axis):
            i += 1

        while _compare_points(p_arr, pivot, i_arr.index[j], axis):
            j -= 1

        # Terminates loop and returns pivot
        if i >= j:
            return j

        _swap(i_arr, i, j)

        i += 1
        j -= 1

cdef int _quickselect(PointArray p_arr, IndexArray i_arr, int low, int high, int median, int axis):
    """Gets the median of points between [a, b] and partitions indices accordingly. Returns median"""
    cdef int pivot_index

    while low < high:
        # Also partitions indices 
        pivot_index = _partition(p_arr, i_arr, low, high, axis)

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
cdef KDNode* build_kd_tree(PointArray p_arr, IndexArray i_arr, int start, int end, int depth = 0):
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
    _quickselect(p_arr, i_arr, start, end-1, median, axis)

    # Retrieve original point index
    median_index = i_arr.index[median]

    # Build child nodes recursively
    left  = build_kd_tree(p_arr, i_arr, start, median, depth + 1)
    right = build_kd_tree(p_arr, i_arr, median + 1, end, depth + 1)

    # Create current node
    node = _build_kd_node(p_arr.points[median_index], median_index, axis, right, left)

    return node

cdef void free_kd_tree(KDNode* node):
    if node == NULL:
        return

    free_kd_tree(node.left)
    free_kd_tree(node.right)

    free(node)