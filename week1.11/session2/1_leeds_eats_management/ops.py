"""Operations: keeping orders moving between restaurants, drivers and customers.

Main tables: orders, restaurants, drivers, menu_items.
"""

import sqlite3

# You can use this in the form: ask_int("Please enter the customer id: ") and it will gather the user input safely for you
from db import ask_int


def restaurants_with_no_orders(conn):
    """List every restaurant that has never received an order.

    Shows each restaurant's ID and name, sorted by name. If there are none,
    says so instead of printing an empty list.

    FINISHED: use this as a model for the others.
    """
    query = """
        SELECT r.restaurant_id, r.name
        FROM restaurants r
        LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
        WHERE o.order_id IS NULL
        ORDER BY r.name;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("Every restaurant has had at least one order.")
        return

    print(f"{len(rows)} restaurant(s) with no orders:")
    for restaurant_id, name in rows:
        print(f"  {restaurant_id:>4}  {name}") # :>4 is a formatter which makes sure the id is always padded to 4 wide - useful for displaying IDs :)


def busiest_restaurants(conn):
    """Show the 5 restaurants with the most orders.

    Shows each restaurant's name and number of orders, busiest first.
    """
    query = """
        SELECT r.name, COUNT(o.order_id) AS order_count
        FROM restaurants r
        JOIN orders o
          ON o.restaurant_id = r.restaurant_id
        GROUP BY r.restaurant_id
        ORDER BY order_count DESC, r.name ASC
        LIMIT 5;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("There are no orders yet.")
        return

    print("Busiest restaurants:")
    for name, order_count in rows:
        print(f"  {order_count:>5}  {name}")


def orders_waiting_for_a_driver(conn):
    """List the orders that don't have a driver yet.

    Shows the order ID, the restaurant's name and the order time, oldest
    first, so the longest-waiting orders are at the top.
    """
    query = """
        SELECT o.order_id, r.name, o.order_time
        FROM orders o
        JOIN restaurants r
          ON r.restaurant_id = o.restaurant_id
        WHERE o.driver_id IS NULL
        ORDER BY o.order_time ASC;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("Every order has a driver assigned.")
        return

    print(f"{len(rows)} order(s) waiting for a driver:")
    for order_id, restaurant_name, order_time in rows:
        print(f"  {order_id:>6}  {order_time}  {restaurant_name}")


def assign_driver(conn):
    """Assign a driver to an order.

    Asks for an order ID and a driver ID, updates the order and saves the
    change. Confirms it worked. If the order or driver doesn't exist, tells
    the user instead of crashing.
    """
    order_id = ask_int("Order ID: ")
    driver_id = ask_int("Driver ID: ")

    if conn.execute("SELECT 1 FROM orders WHERE order_id = ?;", (order_id,)).fetchone() is None:
        print(f"No order has ID {order_id}.")
        return

    if conn.execute("SELECT 1 FROM drivers WHERE driver_id = ?;", (driver_id,)).fetchone() is None:
        print(f"No driver has ID {driver_id}.")
        return

    cursor = conn.execute(
        "UPDATE orders SET driver_id = ? WHERE order_id = ?;",
        (driver_id, order_id),
    )
    conn.commit()

    if cursor.rowcount == 0:
        print("Nothing was changed.")
    else:
        print(f"Order {order_id} is now assigned to driver {driver_id}.")


def mark_delivered(conn):
    """Set an order's status to delivered.

    Asks for an order ID, updates it and saves the change. If no order has
    that ID, tells the user nothing was changed.
    """
    order_id = ask_int("Order ID: ")

    cursor = conn.execute(
        "UPDATE orders SET status = 'delivered' WHERE order_id = ?;",
        (order_id,),
    )
    conn.commit()

    if cursor.rowcount == 0:
        print(f"No order has ID {order_id}, so nothing was changed.")
    else:
        print(f"Order {order_id} is marked as delivered.")


def add_menu_item(conn):
    """Add a new dish to a restaurant's menu.

    Asks for the restaurant ID, the dish name, the price and whether it's
    vegetarian. Adds the dish, saves it and shows its new item ID. If the
    restaurant doesn't exist or the price isn't above 0, tells the user.
    """
    restaurant_id = ask_int("Restaurant ID: ")
    name = input("Dish name: ").strip()

    if not name:
        print("A dish needs a name.")
        return

    price_text = input("Price (for example 8.95): ").strip()
    try:
        price = float(price_text)
    except ValueError:
        print(f"'{price_text}' is not a number.")
        return

    if price <= 0:
        print("The price must be above 0.")
        return

    answer = input("Vegetarian? (y/n): ").strip().lower()
    is_vegetarian = 1 if answer in ("y", "yes") else 0

    if conn.execute("SELECT 1 FROM restaurants WHERE restaurant_id = ?;", (restaurant_id,)).fetchone() is None:
        print(f"No restaurant has ID {restaurant_id}.")
        return

    try:
        cursor = conn.execute(
            """INSERT INTO menu_items (restaurant_id, name, price, is_vegetarian)
               VALUES (?, ?, ?, ?);""",
            (restaurant_id, name, price, is_vegetarian),
        )
        conn.commit()
    except sqlite3.IntegrityError as error:
        print(f"The database refused the change: {error}")
        return

    print(f"Added '{name}' as menu item {cursor.lastrowid}.")


MENU = [
    ("Restaurants with no orders", restaurants_with_no_orders),
    ("Busiest restaurants", busiest_restaurants),
    ("Orders waiting for a driver", orders_waiting_for_a_driver),
    ("Assign a driver to an order", assign_driver),
    ("Mark an order as delivered", mark_delivered),
    ("Add a menu item", add_menu_item),
]
