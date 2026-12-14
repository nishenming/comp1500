"""HR: looking after Leeds Eats' drivers.

Main tables: drivers, orders.
"""
# You can use this in the form: ask_int("Please enter the customer id: ") and it will gather the user input safely for you
from db import ask_int


def list_drivers(conn):
    """List every driver.

    Shows each driver's ID, name, vehicle and phone number, sorted by name.
    """
    query = """
        SELECT driver_id, name, vehicle, phone
        FROM drivers
        ORDER BY name;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("There are no drivers on file.")
        return

    print(f"{len(rows)} driver(s):")
    for driver_id, name, vehicle, phone in rows:
        print(f"  {driver_id:>4}  {name:<18} {vehicle:<10} {phone}")


def driver_workload(conn):
    """Show how many orders each driver has delivered.

    Every driver appears, including drivers with no deliveries, who show 0.
    Lowest first, so HR can spot who isn't getting work.
    """
    query = """
        SELECT d.name,
               COUNT(o.order_id) AS delivered
        FROM drivers d
        LEFT JOIN orders o
          ON o.driver_id = d.driver_id
         AND o.status = 'delivered'
        GROUP BY d.driver_id
        ORDER BY delivered ASC, d.name ASC;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("There are no drivers on file.")
        return

    print("Delivered orders per driver:")
    for name, delivered in rows:
        print(f"  {delivered:>5}  {name}")


def add_driver(conn):
    """Add a new driver.

    Asks for the driver's name, vehicle and phone number. Adds them, saves
    the change and shows the driver ID they've been given.
    """
    name = input("Driver name: ").strip()
    if not name:
        print("A driver needs a name.")
        return

    vehicle = input("Vehicle (Car/Scooter/Motorbike): ").strip()
    if not vehicle:
        print("A driver needs a vehicle.")
        return

    phone = input("Phone number: ").strip()
    if not phone:
        print("A driver needs a phone number.")
        return

    cursor = conn.execute(
        "INSERT INTO drivers (name, vehicle, phone) VALUES (?, ?, ?);",
        (name, vehicle, phone),
    )
    conn.commit()

    print(f"Added driver '{name}' with ID {cursor.lastrowid}.")


def update_driver_phone(conn):
    """Change a driver's phone number.

    Asks for a driver ID and the new number, updates it and saves the change.
    If no driver has that ID, tells the user nothing was changed.
    """
    driver_id = ask_int("Driver ID: ")
    new_phone = input("New phone number: ").strip()

    if not new_phone:
        print("The new number can't be empty.")
        return

    cursor = conn.execute(
        "UPDATE drivers SET phone = ? WHERE driver_id = ?;",
        (new_phone, driver_id),
    )
    conn.commit()

    if cursor.rowcount == 0:
        print(f"No driver has ID {driver_id}, so nothing was changed.")
    else:
        print(f"Driver {driver_id}'s phone number is now {new_phone}.")


MENU = [
    ("List all drivers", list_drivers),
    ("Driver workload", driver_workload),
    ("Add a new driver", add_driver),
    ("Update a driver's phone number", update_driver_phone),
]
