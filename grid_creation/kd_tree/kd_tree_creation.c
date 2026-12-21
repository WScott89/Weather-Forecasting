#include"kd_tree.h"

/* Swaps two indexes in the index_array arr at positions a & b */
static void swap (index_array arr, size_t a, size_t b) {
    size_t temp = arr.elements[a];
    arr.elements[a] = arr.elements[b];
    arr.elements[b] = temp;
}

/*  Compares two points in the point_array arr on one axis determined by axis. Indices of the 
    points are given by a & b
*/
static int compare_points (point_array arr, size_t a, size_t b, int axis) {
    double value_a;
    double value_b;

    // Use either x or y axis to compare, decided by axis
    if (axis == 0) {
        value_a = arr.elements[a].x;
        value_b = arr.elements[b].x;
    } else {
        value_a = arr.elements[a].y;
        value_b = arr.elements[b].y;
    }

    // If points have distinct values
    if (value_a != value_b) {
        return value_a > value_b;
    }

    // Use index as tiebreaker
    return a > b;
}

/*  Partitions a index_array such that all the indexes above a median correspond to a higher
    point by axis value than the median & all points below follow in a similar suit. Partitions
    in the interval [low, high)
*/
static size_t partition (point_array p_arr, index_array i_arr, size_t low, size_t high, int axis) {
    // Find median position in indices
    size_t mid = low + (high - low) / 2;
    
    // Median-of-three pivot selection, arranges low, mid, high into ascending order
    if (compare_points(p_arr, i_arr.elements[low], i_arr.elements[mid], axis)) {
        swap(i_arr, low, mid);
    }

    if (compare_points(p_arr, i_arr.elements[low], i_arr.elements[high - 1], axis)) {
        swap(i_arr, low, high - 1);
    }

    if (compare_points(p_arr, i_arr.elements[mid], i_arr.elements[high - 1], axis)) {
        swap(i_arr, mid, high - 1);
    }

    // Move pivot to the end
    size_t pivot = i_arr.elements[mid];
    swap(i_arr, mid, high - 1);

    // Lomuto partition
    size_t store = low;

    for (size_t i = low; i < high - 1; i++) {
        if (compare_points(p_arr, i_arr.elements[i], pivot, axis)) {
            swap(i_arr, i, store);
            store++;
        }
    }

    // Place pivot in its final position
    swap(i_arr, store, high - 1);

    return store;
}

/* Partitions the points between [low, high) */
static void quickselect (point_array p_arr, index_array i_arr, size_t low, size_t median, size_t high, int axis) {
    size_t pivot_index;

    while (low < high) {
        // Partition around a pivot, pivot_index is the final point the pivot is at
        pivot_index = partition(
            p_arr, i_arr, low, high, axis
        );

        // If pivot is at the median index the median has been found
        if (median == pivot_index) {
            return;
        }

        // Continue searching the respective side of the pivot
        if (median < pivot_index) {
            high = pivot_index;
        } else {
            low = pivot_index + 1;
        }
    }
}

/* Enters values given into a kd_node struct */
static kd_node* build_kd_node (point position, size_t index, int axis, kd_node* left, kd_node* right) {
    kd_node* node = malloc(sizeof(kd_node));

    if (node == NULL) {
        return node;
    }

    node->position  = position;
    node->index     = index;
    node->axis      = axis;
    node->right     = right;
    node->left      = left;

    return node;
}

/*  Builds a K-Dimensional tree recursively from the given point_array. The index_array should match the
    point_array in the root function. The parameters start & end are such that the part of the i_arr
    being used is the interval [start, end). The parameter depth is the current recursion depth, used to
    find what axis the points are being split by.
*/
kd_node* build_kd_tree (point_array p_arr, index_array i_arr, size_t start, size_t end, int depth) {
    size_t median;
    size_t median_index;

    kd_node* right;
    kd_node* left;
    kd_node* node = NULL;

    // When the base case is reached return a null node
    if (start >= end) {
        return node;
    }

    // Use two axis: Longditude and Latitude
    // Find axis by depth MODULO 2
    int axis = depth % 2;

    // Find median
    median = start + (end - start) / 2;

    // Partition around median
    quickselect(p_arr, i_arr, start, median, end, axis);

    // Retrieve original point index
    median_index = i_arr.elements[median];

    // Build kd nodes recursively
    left = build_kd_tree(p_arr, i_arr, start, median, depth + 1);
    right = build_kd_tree(p_arr, i_arr, median + 1, end, depth + 1);

    // Create current node
    node = build_kd_node(p_arr.elements[median_index], median_index, axis, left, right);

    return node;
}

/*  Frees a K-Dimensional tree from memory recursively  */
void free_kd_tree (kd_node* node) {
    if (node == NULL) {
        return;
    }

    // Free nodes recursively
    free_kd_tree(node->left);
    free_kd_tree(node->right);

    free(node);
}