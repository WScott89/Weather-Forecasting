#include"inverse_distance_weighting.h"

#include<math.h>

/* Allocates memory for a weight_array */
static weight_array allocate_memory_weight_array (int k) {
    weight_array var;

    // If var is returned with these parameters an error has occurred
    double* w_arr = NULL;
    size_t* i_arr = NULL;
    size_t length = 0;

    var.length = length;
    var.i_arr = i_arr;
    var.w_arr = w_arr;

    // Error case 1: k strictly non-positive
    if (k <= 0) {
        return var;
    }

    i_arr = malloc(k * sizeof(size_t));

    // Error case 2: i_arr not allocated memory
    if (i_arr == NULL) {
        return var;
    }

    w_arr = malloc(k * sizeof(double));

    // Error case 3: w_arr not allocated memory
    if (w_arr == NULL) {
        free(i_arr);
        return var;
    }

    var.length  = (size_t)k;
    var.i_arr   = i_arr;
    var.w_arr   = w_arr;

    return var;
}

/* Assign a weight and true_index to the index position of a weight_array */
static void assign_weight(weight_array* arr, double var, size_t true_index, size_t index) {
    // If index is outside the weight array length'
    if (index >= arr->length) {
        return;
    }

    arr->i_arr[index] = true_index;
    arr->w_arr[index] = var;
}

/* Frees a weight_array*/
void free_weight_array (weight_array arr) {
    if (arr.i_arr != NULL) {
        free(arr.i_arr);
        arr.i_arr = NULL;
    }

    if (arr.w_arr != NULL) {
        free(arr.w_arr);
        arr.w_arr = NULL;
    }

    arr.length = 0;
}

/*  Returns a weight_array of weights used for idw interpolation. Takes the K-Dimensional tree root, the target point and 
    k to find the k nearest points weights using the inverse square formula. If a point has an identical position to the
    target point the weight array is returned with a length of 0 and the exact_index in the first element of weight_array.i_arr
*/
weight_array get_idw_weights (const kd_node* tree, const point* target, int k) {
    int num_points = 5;
    int point_match = 0;
    size_t exact_index = 0;
    double weight = 0.0;

    priority_queue nearest;
    weight_array arr;

    // Check k is valid
    if (k >= 1) {
        num_points = k;
    }

    // Find nearest points
    nearest = query_nearest_points(tree, target, num_points);

    // Create weight array
    arr = allocate_memory_weight_array(num_points);

    for (size_t i = 0; i < nearest.current_length; i++) {
        // If coordinates match (distance == 0)
        if (nearest.elements[i].distance == 0) {
            exact_index = nearest.elements[i].index;
            point_match = 1;
            break;
        }

        // No squaring or sqrt needed since the inverse square formula is 1/d^2 but we
        // already have the squared distance
        weight = 1.0 / nearest.elements[i].distance;
        assign_weight(&arr, weight, nearest.elements[i].index, i);
    }

    free_priority_queue(nearest);

    if (point_match == 1) {
        // Delete current array
        free_weight_array(arr);

        // Make new array and set length to zero and add index
        arr = allocate_memory_weight_array(1);
        arr.length = 0;
        arr.i_arr[0] = exact_index;

        return arr;
    } else {
        return arr;
    }
}

/*  Interpolates the value for a point using the given weight_array & value_array. Uses
    Inverse Distance Weighting for interpolation.
*/
double interpolate_value_idw (const weight_array* weights, const value_array* given_values) {
    int k = (int)weights->length;

    double weighted_sum = 0.0;
    double weight_sum   = 0.0;

    double value = 0.0;

    // Find weighted_sum and weight_sum
    for (int i = 0; i < k; i++) {
        // Get value for a point with the specfic index
        value = given_values->elements[weights->i_arr[i]];

        weighted_sum += weights->w_arr[i] * value;
        weight_sum   += weights->w_arr[i];
    }

    if (weight_sum == 0.0) {
        // Return Not A Number
        return NAN;
    }

    return weighted_sum / weight_sum;
}