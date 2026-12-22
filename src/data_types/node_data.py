from dataclasses import dataclass

from .point_grid import PyPoint, EmptyPyPoint

@dataclass
class WeatherData:
    """ Stores weather parameters: temperature, humidity, wind_speed, wind_direction, precipitation
        and pressure for a WeatherNodeTrue or Node
    """
    temperature     :float
    humidity        :float
    wind_speed      :float
    wind_direction  :float
    precipitation   :float
    pressure        :float

    def __str__(self):
        return f"{self.temperature:.2f}"

@dataclass
class WeatherNodeTrue:
    """ Stores the name, id, position and weather parameters of a WeatherNode """
    name        :str
    node_id     :int
    position    :PyPoint
    weather_data:WeatherData

class WeatherNodeTrueArray:
    """ Array of WeatherNodeTrue """
    def __init__(self, nodes: list[WeatherNodeTrue] | None = None):
        self.node_array = nodes if nodes is not None else []

    def add_node(self, node: WeatherNodeTrue):
        """ Adds a WeatherNodeTrue to the existing array"""
        self.node_array.append(node)

    def __iter__(self):
        yield from self.node_array

@dataclass
class Node:
    """ Stores the position and weather parameters of a Node in a NodeArray """
    position    :PyPoint
    weather_data:WeatherData

    def __str__(self):
        return f"{str(self.position)}:{str(self.weather_data)}"

EmptyWeatherData = WeatherData(None, None, None, None, None, None)
EmptyNode = Node(EmptyPyPoint, EmptyWeatherData)

class NodeArray:
    """ Stores a collection of Nodes in an ordered array for predicting the weather """
    def __init__(self, row: int, col: int) -> None:
        self.row = row
        self.col = col

        self.init_empty_array()

    def init_empty_array(self) -> None:
        """Initialises the NodeArray object as empty"""
        self.array: list[list[Node]] = []

        for _ in range(self.row):
            self.array.append([
                EmptyNode for _ in range(self.col)
            ])
        pass

    def __getitem__(self, key):
        return self.array[key]

    def change_node(self, node: Node, row: int, col: int):
        """Changes the node at the given row and column in the NodeArray"""
        self.array[row][col] = node

    def __str__(self):
        string = ""

        for y in range(self.row):
            row_string = ""
            for x in range(self.col):
                row_string += str(self.array[y][x]) + " "

            string += row_string + "\n"

        return string
