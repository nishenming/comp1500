"""Marketing: Eat Points, rewards and promotions.

Main tables: loyalty_accounts, rewards, reward_transactions, customers,
orders, restaurants.
"""

import sqlite3

# You can use this in the form: ask_int("Please enter the customer id: ") and it will gather the user input safely for you
from db import ask_int


def customers_without_eat_points(conn):
    """List customers who haven't opened an Eat Points account.

    Shows each customer's name and email, so marketing can invite them.
    """
    query = """
        SELECT c.name, c.email
        FROM customers c
        LEFT JOIN loyalty_accounts l
          ON l.customer_id = c.customer_id
        WHERE l.account_id IS NULL
        ORDER BY c.name;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("Every customer already has an Eat Points account.")
        return

    print(f"{len(rows)} customer(s) without an account:")
    for name, email in rows:
        print(f"  {name:<24} {email}")


def reward_usage(conn):
    """Show how many times each reward has been used.

    Shows each reward's name and number of uses, most popular first.
    Rewards nobody has used still appear, showing 0.
    """
    query = """
        SELECT r.name,
               COUNT(rt.order_id) AS times_used
        FROM rewards r
        LEFT JOIN reward_transactions rt
          ON rt.reward_id = r.reward_id
        GROUP BY r.reward_id
        ORDER BY times_used DESC, r.name ASC;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("There are no rewards on file.")
        return

    print("Reward usage:")
    for name, times_used in rows:
        print(f"  {times_used:>5}  {name}")


def top_referrers(conn):
    """Show the 5 customers who have referred the most new customers.

    Shows each referrer's name and how many people they referred, highest
    first.
    """
    query = """
        SELECT ref.name,
               COUNT(c.customer_id) AS referrals
        FROM customers c
        JOIN customers ref
          ON ref.customer_id = c.referred_by
        GROUP BY ref.customer_id
        ORDER BY referrals DESC, ref.name ASC
        LIMIT 5;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("Nobody has referred another customer yet.")
        return

    print("Top referrers:")
    for name, referrals in rows:
        print(f"  {referrals:>5}  {name}")


def add_reward(conn):
    """Add a new Eat Points reward.

    Asks for the reward's name, its points cost and the tier it needs
    (bronze, silver or gold). Adds it and saves the change. If the tier isn't
    one of the three, tells the user instead of crashing.
    """
    name = input("Reward name: ").strip()
    if not name:
        print("A reward needs a name.")
        return

    points_cost = ask_int("Points cost: ")
    if points_cost <= 0:
        print("The points cost must be above 0.")
        return

    tier = input("Tier required (bronze/silver/gold): ").strip().lower()
    if tier not in ("bronze", "silver", "gold"):
        print(f"'{tier}' is not a valid tier - use bronze, silver or gold.")
        return

    try:
        cursor = conn.execute(
            "INSERT INTO rewards (name, points_cost, tier_required) VALUES (?, ?, ?);",
            (name, points_cost, tier),
        )
        conn.commit()
    except sqlite3.IntegrityError as error:
        conn.rollback()
        print(f"The database refused the reward: {error}")
        return

    print(f"Added reward '{name}' as reward {cursor.lastrowid} ({points_cost} points, {tier}+).")


def orders_by_cuisine_chart(conn):
    """Draw a bar chart of the number of orders for each cuisine.

    One bar per cuisine, with a title and labelled axes. See section 8 of
    example.py.
    """
    try:
        import matplotlib.pyplot as plt
    except ImportError:
        print("matplotlib isn't installed. Run: pip install matplotlib")
        return

    query = """
        SELECT r.cuisine,
               COUNT(o.order_id) AS order_count
        FROM restaurants r
        JOIN orders o
          ON o.restaurant_id = r.restaurant_id
        GROUP BY r.cuisine
        ORDER BY order_count DESC;
    """
    rows = conn.execute(query).fetchall()

    if not rows:
        print("There are no orders to chart yet.")
        return

    cuisines = [row[0] for row in rows]
    counts = [row[1] for row in rows]

    figure, axes = plt.subplots(figsize=(12, 6))
    axes.bar(cuisines, counts, color="#4C72B0")
    axes.set_title("Orders by cuisine")
    axes.set_xlabel("Cuisine")
    axes.set_ylabel("Number of orders")
    axes.tick_params(axis="x", rotation=45)
    figure.tight_layout()
    plt.show()


MENU = [
    ("Customers without Eat Points", customers_without_eat_points),
    ("Reward usage", reward_usage),
    ("Top referrers", top_referrers),
    ("Add a new reward", add_reward),
    ("Chart: orders by cuisine", orders_by_cuisine_chart),
]
