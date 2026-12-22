#ifndef KD_TREE_H
#define KD_TREE_H

#include"points.h"

/* Holds a kd_node and its child nodes */
typedef struct kd_node {
    point position;
    size_t index;
    int axis;

    struct kd_node* right;
    struct kd_node* left;
} kd_node;

/* How queries for points close to a target point are returned */
typedef struct query_return {
    double distance;
    size_t index;
} query_return;

/* Holds the best max_queue_length points for a query at a target point */
typedef struct priority_queue {
    size_t max_queue_length;
    size_t current_length;
    query_return* elements;    
} priority_queue;

kd_node* build_kd_tree(point_array p_arr, index_array i_arr, size_t start, size_t end, int depth);

void free_kd_tree(kd_node* node);

priority_queue query_nearest_points (const kd_node* node, const point* target, int k);

void free_priority_queue (priority_queue var);

#endif