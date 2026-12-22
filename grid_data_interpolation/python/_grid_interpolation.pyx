from libc.stddef cimport size_t

from points cimport (
    point,
    point_array,
    index_array,
    value_array,
    assign_point,
    assign_value,
    allocate_memory_point_array,
    allocate_memory_value_array,
    build_index_array,
    free_index_array,
    free_point_array,
    free_value_array
)
from kd_tree cimport (
    kd_node,
    build_kd_tree,
    free_kd_tree,
)
from inverse_distance_weighting cimport (
    weight_array,
    get_idw_weights,
    interpolate_value_idw,
    free_weight_array
)

from src.data_types.node_data import (
    WeatherData,
    WeatherNodeTrueArray,
    Node,
    NodeArray,
    EmptyWeatherData,
    EmptyPyPoint,
    EmptyNode
)
from src.data_types.point_grid import (
    PyPoint,
    PyPointGrid
)

cdef point_array create_point_array(list[tuple] py_points):
    """ Creates a C point_array struct from a given python list of points """
    cdef size_t i
    cdef size_t length = len(py_points)

    # Allocate memory for the array
    cdef point_array arr = allocate_memory_point_array(length)

    # Check array was initialised
    if arr.length == 0:
        raise MemoryError

    # Assign points
    for i in range(length):
        assign_point(arr, py_points[i][0], py_points[i][1], i)

    return arr

cdef value_array create_value_array(list[float] py_values):
    """ Creates a C value_array struct from a given python list of values """
    cdef size_t i
    cdef size_t length = len(py_values)

    # Allocate memory for the array
    cdef value_array arr = allocate_memory_value_array(length)

    # Check array was initialised
    if arr.length == 0:
        raise MemoryError

    # Assign values
    for i in range(length):
        assign_value(arr, py_values[i], i)

    return arr

def InterpolateWeatherFieldParameters(true_array: WeatherNodeTrueArray, point_grid: PyPointGrid) -> NodeArray:
    """ Interpolates parameters for a set of points described by a PyPointGrid object using a given dataset
        WeatherNodeTrueArray. Uses Inverse Distance Weighting interpolation to estimate temperature, humidity, 
        wind_speed, wind_direction, precipitation and pressure at a given geographical point. Returns the set
        of interpolated points as a NodeArray object.

        Args:
            true_array (WeatherNodeTrueArray): The dataset of WeatherNodeTrue objects used for interpolation

            point_grid (PyPointGrid): Ordered grid of points. A Node is interpolated for every point in this grid
        Returns:
            NodeArray: An array organised by row and column of all interpolated points and their WeatherData

    """

    cdef point_array point_array_true
    cdef index_array index_array_true
    cdef value_array temperature_array_true
    cdef value_array humidity_array_true
    cdef value_array wind_speed_array_true
    cdef value_array wind_direction_array_true
    cdef value_array precipitation_array_true
    cdef value_array pressure_array_true

    cdef kd_node* tree

    node_array = NodeArray(point_grid.y_num, point_grid.x_num)

    cdef size_t x
    cdef size_t y

    cdef weight_array weights
    cdef point target

    cdef double temperature
    cdef double humidity
    cdef double wind_speed
    cdef double wind_direction
    cdef double precipitation
    cdef double pressure

    weather_data: WeatherData = EmptyWeatherData
    position: PyPoint = EmptyPyPoint
    node: Node = EmptyNode

    # ------------- Create Neccesary Arrays ------------- #

    point_array_true = create_point_array([
        (entry.position.x, entry.position.y) for entry in true_array
    ])

    index_array_true = build_index_array(point_array_true)

    # Checks index_array was created successfully
    if index_array_true.length == 0:
        raise MemoryError

    temperature_array_true = create_value_array([
        entry.weather_data.temperature for entry in true_array
    ])

    humidity_array_true = create_value_array([
        entry.weather_data.humidity for entry in true_array
    ])

    wind_speed_array_true = create_value_array([
        entry.weather_data.wind_speed for entry in true_array
    ])

    wind_direction_array_true = create_value_array([
        entry.weather_data.wind_direction for entry in true_array
    ])

    precipitation_array_true = create_value_array([
        entry.weather_data.precipitation for entry in true_array
    ])

    pressure_array_true = create_value_array([
        entry.weather_data.pressure for entry in true_array
    ])

    # ------------- Build kd-tree ------------- #

    tree = build_kd_tree(
        point_array_true,
        index_array_true,
        start=0,
        end=point_array_true.length,
        depth=0
    )

    # ------------- Interpolate for point_grid ------------- #

    for x in range(node_array.col):
        for y in range(node_array.row):
            # Assign target
            target.x = point_grid.grid[y][x].x
            target.y = point_grid.grid[y][x].y

            # Get weights for idw interpolation
            weights = get_idw_weights(tree, &target, k=5)

            # Checks that there was not a match of points
            if weights.length == 0 and weights.i_arr != NULL:
                # Assign values without weighting since there was an exact match
                temperature     = temperature_array_true.elements[weights.i_arr[0]]
                humidity        = humidity_array_true.elements[weights.i_arr[0]]
                wind_speed      = wind_speed_array_true.elements[weights.i_arr[0]]
                wind_direction  = wind_direction_array_true.elements[weights.i_arr[0]]
                precipitation   = precipitation_array_true.elements[weights.i_arr[0]]
                pressure        = pressure_array_true.elements[weights.i_arr[0]]
            
            elif weights.length == 0 and weights.i_arr == NULL:
                raise MemoryError

            else:
                # Use weights to interpolate values
                temperature     = interpolate_value_idw(&weights, &temperature_array_true)
                humidity        = interpolate_value_idw(&weights, &humidity_array_true)
                wind_speed      = interpolate_value_idw(&weights, &wind_speed_array_true)
                wind_direction  = interpolate_value_idw(&weights, &wind_direction_array_true)
                precipitation   = interpolate_value_idw(&weights, &precipitation_array_true)
                pressure        = interpolate_value_idw(&weights, &pressure_array_true)

            # Put variables into python WeatherData class
            weather_data = WeatherData(
                temperature,
                humidity,
                wind_speed,
                wind_direction,
                precipitation,
                pressure
            )

            # Create PyPoint for the grid location
            position = PyPoint(target.x, target.y)

            # Create python Node
            node = Node(position, weather_data)

            # Add node to the NodeArray
            node_array.change_node(node, y, x)

            # Free weights
            free_weight_array(weights)

    # ------------- Free Memory ------------- #

    free_point_array(&point_array_true)
    free_index_array(&index_array_true)

    free_value_array(&temperature_array_true)
    free_value_array(&humidity_array_true)
    free_value_array(&wind_speed_array_true)
    free_value_array(&wind_direction_array_true)
    free_value_array(&precipitation_array_true)
    free_value_array(&pressure_array_true)

    free_kd_tree(tree)

    return node_array
