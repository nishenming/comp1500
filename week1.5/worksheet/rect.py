# Worksheet 1.5: Rectangle Class


class Rectangle:
    """
    A rectangle, with a width and a height.
    """

    def __init__(self, width, height):
        """
        Creates a Rectangle, given values for width and height.
        """
        if not isinstance(width, int):
            raise TypeError("width must be an int")
        if not isinstance(height, int):
            raise TypeError("height must be an int")
        if width <= 0:
            raise ValueError("width must be positive")
        if height <= 0:
            raise ValueError("height must be positive")

        self.width = width
        self.height = height

    def is_square(self):
        """
        Returns True if this rectangle is actually a square.
        """
        return self.width == self.height

    def area(self):
        """
        Returns the area of this rectangle.
        """
        return self.width * self.height

    def perimeter(self):
        """
        Returns the perimeter of this rectangle.
        """
        return 2 * (self.width + self.height)
