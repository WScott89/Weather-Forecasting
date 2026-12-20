from forecasting_engine.weather_data import WeatherData, WeatherNode

include "points.pxi"
include "kd_tree.pxi"
include "kd_tree_queries.pxi"
include "idw_interpolation.pxi"

class PyPoint:
    """Holds a two dimensional point e.g. (x, y) Pure python class"""
    def __init__(self, x: float, y: float) -> None:
        self.x = x
        self.y = y

    def __str__(self):
        return f"({self.x:.2f}, {self.y:.2f})"

class PyGridOfPoints:
    """ Constructs a grid of two dimensional points using the given parameters
        and stores them for use in constructing the node network.
    """
    def __init__(self, upper_corner: PyPoint, lower_corner: PyPoint, x_num: int, y_num: int) -> None:
        self.upper_corner = upper_corner
        self.lower_corner = lower_corner
        self.x_num = x_num
        self.y_num = y_num

        self.dx = lower_corner.x - upper_corner.x
        self.dy = upper_corner.y - lower_corner.y

        self.grid = []
        self._construct_grid()

    def _construct_grid(self) -> None:
        x_interval = self.dx / (self.x_num-1)
        y_interval = self.dy / (self.y_num-1)

        for y in range(0, self.y_num):
            self.grid.append([
                PyPoint(self.upper_corner.x + (x * x_interval), self.upper_corner.y - (y * y_interval))
                 for x in range(0, self.x_num)
                 ])

    def __str__(self):
        string = ""
        for i in range(len(self.grid)):
            row_string = ""
            for j in range(len(self.grid[i])):
                row_string += str(self.grid[i][j])
            string += row_string + "\n"

        return string

    def x_len(self):
        return self.x_num

    def y_len(self):
        return self.y_num

cpdef InterpolateFieldWeatherParameters(PyGridOfPoints grid, list[WeatherNode] nodes):
    cdef int n = len(nodes)
    cdef KDNode* tree

    cdef int x_len = grid.x_len()
    cdef int y_len = grid.y_len()

    cdef Point target
    cdef WeightArray weights
    cdef int k = 5
    cdef int i = 0
    cdef int index

    # ----------------- Initialisation of arrays ------------------ #

    cdef PointArray point_array_true
    cdef IndexArray index_array_true
    cdef ValueArray temperature_array_true
    cdef ValueArray humidity_array_true
    cdef ValueArray wind_speed_array_true
    cdef ValueArray wind_direction_array_true
    cdef ValueArray precipitation_array_true
    cdef ValueArray pressure_array_true

    # Create PointArray
    point_array_true = allocate_memory_point_array(n)
    populate_point_array(
        point_array_true, 
        [(node.longditude, node.latitude) for node in nodes]
    )

    # Create IndexArray
    index_array_true = build_index_array(point_array_true)

    # Create temperature array
    temperature_array_true = allocate_memory_value_array(n)
    populate_value_array(
        temperature_array_true,
        [node.weather_data.temperature for node in nodes]
    )

    # Create humidity array
    humidity_array_true = allocate_memory_value_array(n)
    populate_value_array(
        humidity_array_true, 
        [node.weather_data.humidity for node in nodes]
    )

    # Create wind speed array
    wind_speed_array_true = allocate_memory_value_array(n)
    populate_value_array(
        wind_speed_array_true, 
        [node.weather_data.wind_speed for node in nodes]
    )

    # Create wind direction array
    wind_direction_array_true = allocate_memory_value_array(n)
    populate_value_array(
        wind_direction_array_true, 
        [node.weather_data.wind_direction for node in nodes]
    )

    # Create precipitation array
    precipitation_array_true = allocate_memory_value_array(n)
    populate_value_array(
        precipitation_array_true, 
        [node.weather_data.precipitation for node in nodes]
    )

    # Create pressure array
    pressure_array_true = allocate_memory_value_array(n)
    populate_value_array(
        pressure_array_true, 
        [node.weather_data.pressure for node in nodes]
    )

    # --------------------- Checks for env --------------------- #
    
    if len(nodes) == 0:
        raise ValueError("Cannot interpolate an empty dataset")

    if grid.x_num < 2 or grid.y_num < 2:
        raise ValueError("Grid dimensions must be at least 2")

    # --------------------- K Dimensional Tree ----------------- #

    tree = build_kd_tree(point_array_true, index_array_true, start=0, end=point_array_true.length, depth=0)

    # --------------------- Interpolating Field ---------------- #

    node_array = []

    weights = allocate_memory_weight_array(k)

    for y in range(y_len):
        row = []
        for x in range(x_len):
            target.x = grid.grid[y][x].x
            target.y = grid.grid[y][x].y

            index = get_idw_weights(tree, target, weights, k=k)

            if index == -1:
                temperature     = interpolate_value(weights, temperature_array_true)
                humidity        = interpolate_value(weights, humidity_array_true)
                wind_speed      = interpolate_value(weights, wind_speed_array_true)
                wind_direction  = interpolate_value(weights, wind_direction_array_true)
                precipitation   = interpolate_value(weights, precipitation_array_true)
                pressure        = interpolate_value(weights, pressure_array_true)

            else:
                temperature     = temperature_array_true.values[index]
                humidity        = humidity_array_true.values[index]
                wind_speed      = wind_speed_array_true.values[index]
                wind_direction  = wind_direction_array_true.values[index]
                precipitation   = precipitation_array_true.values[index]
                pressure        = pressure_array_true.values[index]

            data = WeatherData(temperature, humidity, wind_speed, wind_direction, precipitation, pressure)
            row.append(WeatherNode(node_id=i, longitude=target.x, latitude=target.y, weather_data=data))

            i += 1

        node_array.append(row)

    free_weight_array(&weights)

    free_point_array(point_array_true)
    free_index_array(index_array_true)

    free_value_array(temperature_array_true)
    free_value_array(humidity_array_true)
    free_value_array(wind_speed_array_true)
    free_value_array(wind_direction_array_true)
    free_value_array(precipitation_array_true)
    free_value_array(pressure_array_true)

    free_kd_tree(tree)

    return node_array
        
