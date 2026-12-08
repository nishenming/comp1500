# Worksheet 1.5: Person class

from datetime import date


class Person:
    """
    A Person, with a name and a date of birth.
    """

    def __init__(self, name, birth):
        """
        Creates a Person, given a name and a date of birth.
        """
        if not isinstance(name, str):
            raise TypeError("name must be a string")
        if name == "":
            raise ValueError("name cannot be an empty string")
        if not isinstance(birth, date):
            raise TypeError("birth must be a date object")

        self.name = name
        self.birth = birth

    def initials(self):
        """
        Returns the uppercased initial letters of each part of the name.
        """
        parts = self.name.split()
        result = ""
        for part in parts:
            result = result + part[0].upper()
        return result

    def is_birthday(self):
        """
        Returns True if today is this person's birthday.
        """
        today = date.today()
        if today.month == self.birth.month and today.day == self.birth.day:
            return True
        return False
