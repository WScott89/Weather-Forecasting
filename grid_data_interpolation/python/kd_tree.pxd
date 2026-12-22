from libc.stddef cimport size_t
from points cimport point, point_array, index_array

cdef extern from "kd_tree.h":
    cdef struct kd_node:
        point position
        size_t index
        int axis
        kd_node* right
        kd_node* left

    kd_node* build_kd_tree(
        point_array p_arr,
        index_array i_arr,
        size_t start,
        size_t end,
        int depth
    )

    void free_kd_tree(
        kd_node* node
    )
