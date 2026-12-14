"""Customer relations: answering customer queries and following up on reviews.

Main tables: customers, orders, reviews, restaurants.
"""

import sqlite3

# You can use this in the form: ask_int("Please enter the customer id: ") and it will gather the user input safely for you
from db import ask_int


def find_customer(conn):
    """Look up a customer by email address.

    Asks for an email and shows that customer's ID, name, postcode, phone
    and the date they joined. If nobody has that email, says so.
    """
    email = input("Customer email: ").strip()

    query = """
        SELECT customer_id, name, postcode, phone, joined_date
        FROM customers
        WHERE email = ?;
    """
    row = conn.execute(query, (email,)).fetchone()

    if row is None:
        print(f"Nobody is registered with the email '{email}'.")
        return

    customer_id, name, postcode, phone, joined_date = row
    print(f"ID        : {customer_id}")
    print(f"Name      : {name}")
    print(f"Postcode  : {postcode}")
    print(f"Phone     : {phone if phone else '(not given)'}")
    print(f"Joined    : {joined_date}")


def customer_order_history(conn):
    """Show every order a customer has placed.

    Asks for a customer ID. Shows the customer's name, then each order's ID,
    restaurant name, time and status, newest first. If the customer has no
    orders, says so.
    """
    customer_id = ask_int("Customer ID: ")

    customer = conn.execute(
        "SELECT name FROM customers WHERE customer_id = ?;", (customer_id,)
    ).fetchone()

    if customer is None:
        print(f"No customer has ID {customer_id}.")
        return

    query = """
        SELECT o.order_id, r.name, o.order_time, o.status
        FROM orders o
        JOIN restaurants r
          ON r.restaurant_id = o.restaurant_id
        WHERE o.customer_id = ?
        ORDER BY o.order_time DESC;
    """
    rows = conn.execute(query, (customer_id,)).fetchall()

    if not rows:
        print(f"{customer[0]} has not placed any orders yet.")
        return

    print(f"Orders for {customer[0]} ({len(rows)} in total):")
    for order_id, restaurant_name, order_time, status in rows:
        print(f"  {order_id:>6}  {order_time}  {status:<16} {restaurant_name}")


def bad_reviews(conn):
    """List every 1- or 2-star review so the team can follow up.

    Shows the customer's name, the restaurant's name, the rating and the
    comment. Some comments are empty.
    """
    query = """
        SELECT c.name, r.name, rv.rating, rv.comment
        FROM reviews rv
        JOIN orders o
          ON o.order_id = rv.order_id
        JOIN customers c
          ON c.customer_id = o.customer_id
        JOIN restaurants r
          ON r.restaurant_id = o.restaurant_id
        WHERE rv.rating <= 2
        ORDER BY rv.rating ASC, c.name ASC;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("There are no 1- or 2-star reviews.")
        return

    print(f"{len(rows)} review(s) to follow up:")
    for customer_name, restaurant_name, rating, comment in rows:
        text = comment if comment else "(no comment left)"
        print(f"  {rating}*  {customer_name} -> {restaurant_name}")
        print(f"       {text}")


def average_rating_per_restaurant(conn):
    """Show each restaurant's average review rating.

    Rounds to 1 decimal place, highest first. Restaurants with no reviews
    still appear, marked as having no reviews.
    """
    query = """
        SELECT r.name,
               ROUND(AVG(rv.rating), 1) AS average_rating
        FROM restaurants r
        LEFT JOIN orders o
          ON o.restaurant_id = r.restaurant_id
        LEFT JOIN reviews rv
          ON rv.order_id = o.order_id
        GROUP BY r.restaurant_id
        ORDER BY average_rating DESC, r.name ASC;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("There are no restaurants on file.")
        return

    print("Average rating per restaurant:")
    for name, average_rating in rows:
        if average_rating is None:
            print(f"  {'--':>5}  {name}  (no reviews)")
        else:
            print(f"  {average_rating:>5}  {name}")


def delete_customer_account(conn):
    """Delete a customer who has asked for their account to be removed.

    Asks for a customer ID and confirms before deleting. Try it on a customer
    with orders: what does the database do, and why? The function should
    explain the problem to the user rather than crash.
    """
    customer_id = ask_int("Customer ID: ")

    customer = conn.execute(
        "SELECT name FROM customers WHERE customer_id = ?;", (customer_id,)
    ).fetchone()

    if customer is None:
        print(f"No customer has ID {customer_id}.")
        return

    order_count = conn.execute(
        "SELECT COUNT(*) FROM orders WHERE customer_id = ?;", (customer_id,)
    ).fetchone()[0]

    answer = input(f"Delete {customer[0]} ({order_count} order(s))? Type yes to confirm: ").strip().lower()
    if answer != "yes":
        print("Cancelled - nothing was deleted.")
        return

    try:
        cursor = conn.execute("DELETE FROM customers WHERE customer_id = ?;", (customer_id,))
        conn.commit()
    except sqlite3.IntegrityError as error:
        conn.rollback()
        print("The database refused to delete this customer.")
        print(f"  Reason: {error}")
        print("  Their orders still point at this customer, and a foreign key")
        print("  stops an order from pointing at nobody. Delete or reassign the")
        print("  orders first, or keep the record and anonymise the personal details.")
        return

    if cursor.rowcount == 0:
        print("Nothing was deleted.")
    else:
        print(f"Deleted {customer[0]}.")


MENU = [
    ("Find a customer by email", find_customer),
    ("Customer order history", customer_order_history),
    ("Bad reviews to follow up", bad_reviews),
    ("Average rating per restaurant", average_rating_per_restaurant),
    ("Delete a customer account", delete_customer_account),
]
