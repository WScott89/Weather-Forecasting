#ifndef POINTS_H
#define POINTS_H

#include<stdlib.h>

// ------------ Structs ------------ //

/*  Stores a two dimensional point: (x, y) in the cartesian plane. Used to store a geographic
    point: (longdidtute, latitude).  */
typedef struct point {
    double x;
    double y;
} point;

/*  Stores an array of points (x, y) in elements and the length of the array.  */
typedef struct point_array {
    size_t length;
    point *elements;
} point_array;

/*  Stores an array of indices [0, 1, 2, ...] to correspond to points in a point_array. Also
    stores the length of the array.  */
typedef struct index_array {
    size_t length;
    size_t *elements;
} index_array;

/*  Stores an array of values that points in a point_array have. Also stores the length of
    the array.  */
typedef struct value_array {
    size_t length;
    double *elements;
} value_array;

// ------------ Functions ------------ //

void assign_point (point_array arr, double x, double y, size_t index);

void assign_value (value_array arr, double v, size_t index);

point_array allocate_memory_point_array (size_t n);

value_array allocate_memory_value_array (size_t n);

index_array build_index_array (const point_array points);

void free_point_array (point_array *arr);

void free_index_array (index_array *arr);

void free_value_array (value_array *arr);

// ------------ End of Functions ------------ //

#endif