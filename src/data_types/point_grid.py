class PyPoint:
    """Stores a cartesian point (x, y)"""
    def __init__(self, x: float, y: float) -> None:
        self.x = x
        self.y = y

    def __str__(self):
        return f"({self.x}, {self.y})"

EmptyPyPoint = PyPoint(None, None)

class PyPointGrid:
    """ Constructs a grid of two dimensional points using the given parameters
        and stores them for use in constructing the node network.
    """
    def __init__(self, upper_corner: PyPoint, lower_corner: PyPoint, x_num: int, y_num: int) -> None:
        self.upper_corner = upper_corner
        self.lower_corner = lower_corner

        if x_num < 2 or y_num < 2:
            raise ValueError
        
        self.x_num = x_num
        self.y_num = y_num

        self.construct_grid()

    def construct_grid(self) -> None:
        """Create uniform grid between upper corner and lower corner"""
        self.grid = []

        # Finds difference in x and y for the grid extremes
        dx = self.lower_corner.x - self.upper_corner.x
        dy = self.upper_corner.y - self.lower_corner.y

        # Finds intervals at which to place points
        x_interval = dx / (self.x_num-1)
        y_interval = dy / (self.y_num-1)

        for y in range(0, self.y_num):
            # Adds rows of PyPoints until grid is filled
            self.grid.append([
                PyPoint(self.upper_corner.x + (x * x_interval), self.upper_corner.y - (y * y_interval))
                for x in range(0, self.x_num)
                ])
