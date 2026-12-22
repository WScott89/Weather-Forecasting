from dataclasses import dataclass

from point_grid import PyPoint, EmptyPyPoint

@dataclass
class WeatherData:
    """ Stores weather parameters: temperature, humidity, wind_speed, wind_direction, precipitation
        and pressure for a WeatherNodeTrue or Node
    """
    temperature     :float
    humidity        :float
    wind_speed      :float
    wind_direction  :float
    precipiation    :float
    pressure        :float

@dataclass
class WeatherNodeTrue:
    """ Stores the name, id, position and weather parameters of a WeatherNode """
    name        :str
    node_id     :int
    position    :PyPoint
    weather_data:WeatherData

class WeatherNodeTrueArray:
    """ Array of WeatherNodeTrue """
    def __init__(self, nodes: list[WeatherNodeTrue] = []):
        self.node_array = nodes

    def add_node(self, node: WeatherNodeTrue):
        """ Adds a WeatherNodeTrue to the existing array"""
        self.node_array.append(node)

@dataclass
class Node:
    """ Stores the position and weather parameters of a Node in a NodeArray """
    position    :PyPoint
    weather_data:WeatherData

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
                EmptyNode for _ in self.col
            ])
        pass

    def __getitem__(self, key):
        return self.array[key]

    def change_node(self, node: Node, row: int, col: int):
        """Changes the node at the given row and column in the NodeArray"""
        self.array[row][col] = node
