from libc.stdlib cimport malloc, free

include "points.pxi"
include "kd_tree.pxi"

# --------------- structs ------------#
cdef struct QueryReturn:
    """ How query_nearest_points() returns data. Stores distance (squared) as a double
        and the index of the point the distance was derived from.
    """
    double distance
    int index

# -------------- helper functions ---------------#
cdef double _calculate_square_distance(Point* a, Point* b):
    """Calculates the squared distance between points a, b for quick comparisons between distances"""
    cdef double distance_x = b.x - a.x
    cdef double distance_y = b.y - a.y
    return (distance_x ** 2) + (distance_y ** 2)

cdef void _heappush(QueryReturn entry, QueryReturn* heap, int* count, int k):
    cdef int index = 0
    cdef int i

    # If full, discard entries that cannot enter the heap
    if count[0] == k:
        if (entry.distance > heap[k - 1].distance or(
                entry.distance == heap[k - 1].distance and entry.index >= heap[k - 1].index)):
            return

    # Find insertion position ascending distance & index.
    while index < count[0]:
        if entry.distance < heap[index].distance:
            break
        if (entry.distance == heap[index].distance and entry.index < heap[index].index):
            break
        index += 1

    # Shift entries right, dropping the last one if already full.
    if count[0] < k:
        for i in range(count[0], index, -1):
            heap[i] = heap[i - 1]
        count[0] += 1
    else:
        for i in range(k - 1, index, -1):
            heap[i] = heap[i - 1]

    heap[index] = entry

cdef void _search_node(KDNode* node, Point* target, QueryReturn* heap, int* count, int k):
    """Recursively searches a k-dimensional tree for points that are close to a target point"""
    cdef KDNode* near_branch
    cdef KDNode* far_branch
    cdef QueryReturn entry
    cdef double distance, difference, split_distance, target_coordinate, node_coordinate
    cdef int axis

    if node == NULL:
        return

    distance = _calculate_square_distance(target, &node.point)

    entry.distance = distance
    entry.index = node.index

    # Push the current node to the heap
    _heappush(entry, heap, count, k)

    # Determine which side axis the node is split by
    axis = node.axis

    if axis == 0:
        target_coordinate = target.x
        node_coordinate = node.point.x
    else:
        target_coordinate = target.y
        node_coordinate = node.point.y

    difference = target_coordinate - node_coordinate

    # Select what branch to search
    if difference <= 0:
        near_branch = node.left
        far_branch = node.right
    else:
        near_branch = node.right
        far_branch = node.left

    # Always search the near branch first.
    _search_node(near_branch, target, heap, count, k)

    # Only search the far branch if it could contain a closer point.
    split_distance = difference * difference

    if (count[0] < k or split_distance <= heap[count[0] - 1].distance):
        _search_node(far_branch, target, heap, count, k)

# ------------- public functions -----------#
cdef QueryReturn* query_nearest_points(KDNode* tree, Point* target, int k, int* result_count) except NULL:
    """ Given a K-Dimensional tree and a target point, find the k nearest points. Returned
        as an array of k length with QueryReturn elements: [QueryReturn, QueryReturn, ...]
    """
    cdef QueryReturn* heap

    if k <= 0:
        raise ValueError("k must be greater than zero")

    # Allocate space for the heap
    heap = <QueryReturn*>malloc(k * sizeof(QueryReturn))

    if heap == NULL:
        raise MemoryError("Could not allocate query results")

    result_count[0] = 0

    _search_node(tree, target, heap, result_count, k)

    return heap

cdef void clear_heap(QueryReturn* heap):
    if heap != NULL:
        free(heap)