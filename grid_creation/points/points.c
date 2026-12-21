#include<stdint.h>

#include"points.h"

int assign_point (point_array arr, double x, double y, size_t index) {
    // Checks that the index is within the range of the point_array
    if (index >= arr.length) {
        return -1;
    }   

    // Assigns the point at the given index 
    arr.elements[index].x = x;
    arr.elements[index].y = y;

    return 0;
}

int assign_value (value_array arr, double v, size_t index) {
    // Checks that the in dex is within the range of the value_array
    if (index >= arr.length) {
        return -1;
    }
    
    // Assigns the value at the given index of the array
    arr.elements[index] = v;

    return 0;
}

point_array allocate_memory_point_array (size_t n) {
    point* arr = NULL;
    point_array var;

    // If var is returned as this, with length 0 an error has occurred
    var.length = 0;
    var.elements = arr;

    // Checks n is non-zero or too large
    if (n == 0 || n > SIZE_MAX / sizeof(point)) {
        return var;
    }

    // Allocate memory
    arr = malloc(n * sizeof(point));

    // Check memory was allocated
    if (arr == NULL) {
        return var;
    }

    var.length = n;
    var.elements = arr;

    return var;
}

index_array build_index_array (const point_array points) {
    size_t* arr = NULL;
    index_array var;

    var.length = points.length;
    var.elements = arr;

    // Check length is not 0 or too large
    if (var.length == 0 || var.length > SIZE_MAX / sizeof(size_t)) {
        return var;
    }

    // Allocate memory for the array
    arr = malloc(var.length * sizeof(size_t));

    // Check memory was allocated
    if (arr == NULL) {
        var.length = 0;
        return var;
    }

    // Populate array
    for (size_t i = 0; i < var.length; i++) {
        arr[i] = i;
    }

    var.elements = arr;

    return var;
}

value_array allocate_memory_value_array (size_t n) {
    double* arr = NULL;
    value_array var;

    // If var is returned as this, with length 0 an error has occurred
    var.length = 0;
    var.elements = arr;

    // Checks n is non-zero or too large
    if (n == 0 || n > SIZE_MAX / sizeof(double)) {
        return var;
    }

    // Allocate memory
    arr = malloc(n * sizeof(double));

    // Check memory was allocated
    if (arr == NULL) {
        return var;
    }

    var.length = n;
    var.elements = arr;

    return var;
}

void free_point_array (point_array *arr) {
    if (arr != NULL) {
        // Remove reference to elements
        free(arr->elements);
        arr->elements = NULL;

        // Set length equal to zero
        arr->length = 0;
    }
}

void free_index_array (index_array *arr) {
    if (arr != NULL) {
        // Remove reference to elements
        free(arr->elements);
        arr->elements = NULL;

        // Set length equal to zero
        arr->length = 0;
    }
}

void free_value_array (value_array *arr) {
    if (arr != NULL) {
        // Remove reference to elements
        free(arr->elements);
        arr->elements = NULL;

        // Set length equal to zero
        arr->length = 0;
    }
}