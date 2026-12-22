from dataclasses import dataclass

from point_grid import PyPoint

@dataclass
class WeatherData:
    temperature     :float
    humidity        :float
    wind_speed      :float
    wind_direction  :float
    precipiation    :float
    pressure        :float

@dataclass
class WeatherNodeTrue:
    name        :str
    node_id     :int
    position    :PyPoint
    weather_data:WeatherData

class WeatherNodeTrueArray:
    def __init__(self, nodes: list[WeatherNodeTrue] = []):
        self.node_array = nodes

    def add_node(self, node: WeatherNodeTrue):
        self.node_array.append(node)

@dataclass
class Node:
    position    :PyPoint
    weather_data:WeatherData

EmptyWeatherData = WeatherData(None, None, None, None, None, None)
EmptyPyPoint = PyPoint(None, None)
EmptyNode = Node(EmptyPyPoint, EmptyWeatherData)

class NodeArray:
    def __init__(self, row: int, col: int) -> None:
        self.row = row
        self.col = col

    def init_empty_array(self):
        self.array: list[list[Node]] = []

        for _ in range(self.row):
            self.array.append([
                EmptyNode for _ in self.col
            ])
        pass

    def __getitem__(self, key):
        return self.array[key]

    def change_node(self, node: Node, row, col):
        self.array[row][col] = node
