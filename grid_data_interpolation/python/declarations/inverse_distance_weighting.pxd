from libc.stddef cimport size_t
from points cimport point, value_array
from kd_tree cimport kd_node

cdef extern from "inverse_distance_weighting.h":
    cdef struct weight_array:
        size_t length
        size_t* i_arr
        double* w_arr

    weight_array get_idw_weights(
        const kd_node* tree,
        const point* target,
        int k
    )

    double interpolate_value_idw(
        const weight_array* weights,
        const value_array* given_values
    )

    void free_weight_array(weight_array arr)