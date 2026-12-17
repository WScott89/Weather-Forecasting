#include<stdlib.h>

/* Stores a 2-Dimensional point*/
typedef struct Point {
    double x;
    double y;
} Point;

/* Stores a node in a K-D Tree */
typedef struct KDNode {
    Point  point;
    int    index;
    int    axis;

    KDNode *right;
    KDNode *left;
} KDNode;

/* Array of given points*/
typedef struct PointArray {
    size_t length;
    Point  *points;
} PointArray;

/*  Swap indexes at two points in the array: a & b. Normally contiguous */
static void swap (int *indicies, size_t a, size_t b) {
    int temp = indicies[a];
    indicies[a] = indicies[b];
    indicies[b] = temp;
}

/* Creates an array of indexes to correspond to points */
int *createIndicesArray (const PointArray *points) {
    // Allocate space in memory for the array
    int *indices = malloc(
        points->length * sizeof(int)
    );

    // Populate indices with ascending integers
    for (size_t i = 0; i < points->length; i++) {
        indices[i] = (int)i;
    }

    return indices;
}

/* Compare one axis of two points. Returns if a < b. Takes the axis, index of
   both points and the axis being compared */
static int comparePoints (const PointArray *points, size_t a, size_t b, int axis) {
    double value_a;
    double value_b;

    // Gets the value for the axis being compared
    if (axis == 0) {
        value_a = points->points[a].x;    
    } else {
        value_a = points->points[a].y;
    }
    
    if (axis == 0) {
        value_b = points->points[b].x;    
    } else {
        value_b = points->points[b].y;
    }

    // If points are distinct
    if (value_a != value_b) return value_a < value_b;

    // Based of their index (tiebreaker)
    return a < b;
}

KDNode *buildKDTree (const PointArray *points, int *indices, size_t start, size_t end, int depth) {

}

