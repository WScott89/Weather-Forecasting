#include <points.h>

typedef struct kd_node {
    point position;
    size_t index;
    int axis;

    kd_node* right;
    kd_node* left;
} kd_node;

typedef struct query_return {
    double distance;
    size_t index;
} query_return;

typedef struct priority_queue {
    size_t max_queue_length;
    size_t current_length;
    query_return* elements;    
} priority_queue;

kd_node* build_kd_tree(point_array p_arr, index_array i_arr, size_t start, size_t end, int axis);

void free_kd_tree(kd_node* node);