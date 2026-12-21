#include"kd_tree.h"

static inline double square(double a) {
    return a * a;
}

/* Returns true if a.distance > b.distance */
static inline int compare_query_return (query_return a, query_return b) {
    return a.distance > b.distance;
}

static void push_to_queue (priority_queue* container, query_return element) {
    size_t index;
    int fit = 0;

    // Finds at what index the new element has a smaller distance than the other elements
    for (size_t i = 0; i < container->current_length; i++) {
        if (compare_query_return(container->elements[i], element)) {
            index = i;
            fit = 1;
            break;
        }
    }

    // Checks the new elements can be put into the queue
    if (fit == 0 && container->current_length == container->max_queue_length) {
        return;
    }

    // When the new element will be at the bottom of the queue
    if (fit == 0) {
        container->elements[container->current_length] = element;
        container->current_length++;
        return;
    }

    // Increase length if there is capacity
    if (container->current_length < container->max_queue_length) {
        container->current_length++;
    }

    // Shift elements down to make room
    for (size_t i = container->current_length - 1; i > index; i--) {
        container->elements[i] = container->elements[i-1];
    }

    // Put the new element in its index
    container->elements[index] = element;

    return;
}

static double calculate_square_distance (point* a, point* b) {
    double distance_x = b->x - a->x;
    double distance_y = b->y - a->y;
    return square(distance_x) + square(distance_y);
}

static void search_node (const kd_node* node, const point* target, priority_queue* container) {
    kd_node* near_branch;
    kd_node* far_branch;
    query_return entry;

    double target_coordinate = 0.0;
    double node_coordinate = 0.0;
    double difference = 0.0;
    double split_distance = 0.0;

    // Checks for base case
    if (node == NULL) {
        return;
    }

    // Set entry for a given node
    entry.distance = calculate_square_distance(target, &node->position);
    entry.index = node->index;

    // Add current node to priority queue
    push_to_queue(container, entry);

    // Determine which axis the node splits from
    if (node->axis == 0) {
        target_coordinate = target->x;
        node_coordinate = node->position.x;
    } else {
        target_coordinate = target->y;
        node_coordinate = node->position.y;
    }

    difference = target_coordinate - node_coordinate;

    // Selects what branch to search
    if (difference <= 0) {
        near_branch = node->left;
        far_branch = node->right;
    } else {
        near_branch = node->right;
        far_branch = node->left;
    }

    // Always seach the near branch first
    search_node(near_branch, target, container);

    // Only search far branch if it could contain a closer point
    split_distance = square(difference);

    if (container->current_length < container->max_queue_length ||
        split_distance <= container->elements[container->current_length - 1].distance) {
        search_node(far_branch, target, container);
    }
}

static priority_queue allocate_memory_priority_queue (int k) {
    priority_queue var;
    query_return* arr = NULL;

    var.max_queue_length = 0;
    var.current_length = 0;
    var.elements = arr;

    // Checks k is non-zero or too large
    if (k == 0 || k > SIZE_MAX / sizeof(query_return)) {
        return var;
    }

    arr = malloc(k * sizeof(query_return));

    // In case memory allocation fails
    if (arr == NULL) {
        return var;
    }

    var.max_queue_length = (size_t)k;
    var.elements = arr;

    return var;
} 

priority_queue* query_nearest_points (const kd_node* node, const point* target, int k) {

}