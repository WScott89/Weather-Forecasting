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

class NodeArray:
    pass
