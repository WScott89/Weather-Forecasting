#ifndef IDW_H
#define IDW_H

#include"points.h"
#include"kd_tree.h"

typedef struct weight_array {
    size_t length;
    size_t* i_arr;
    double* w_arr;
} weight_array;

weight_array get_idw_weights (const kd_node* tree, const point* target, int k);

double interpolate_value_idw (const weight_array* weights, const value_array* given_values);

void free_weight_array (weight_array arr);

#endif