#!/usr/bin/env python3
"""
Python script to load Amazon CSV data into MySQL database
This handles the complex CSV parsing and data normalization
"""

import pandas as pd
import mysql.connector
from mysql.connector import Error
import re
import sys
from typing import Optional

def clean_price(price_str: str) -> Optional[float]:
    """Clean price string and convert to float"""
    if pd.isna(price_str) or price_str == '':
        return None

    # Remove ₹ symbol and commas
    cleaned = re.sub(r'[₹,]', '', str(price_str))
    try:
        return float(cleaned)
    except ValueError:
        return None

def clean_percentage(percent_str: str) -> Optional[int]:
    """Clean percentage string and convert to int"""
    if pd.isna(percent_str) or percent_str == '':
        return None

    cleaned = re.sub(r'%', '', str(percent_str))
    try:
        return int(cleaned)
    except ValueError:
        return None

def clean_rating(rating_str: str) -> Optional[float]:
    """Clean rating string and convert to float"""
    if pd.isna(rating_str) or rating_str == '':
        return None

    try:
        return float(rating_str)
    except ValueError:
        return None

def clean_rating_count(count_str: str) -> Optional[int]:
    """Clean rating count string and convert to int"""
    if pd.isna(count_str) or count_str == '':
        return None

    cleaned = re.sub(r'[,]', '', str(count_str))
    try:
        return int(cleaned)
    except ValueError:
        return None

def parse_categories(category_str: str) -> tuple:
    """Parse category string into main, sub, and sub-sub categories"""
    if pd.isna(category_str) or category_str == '':
        return None, None, None

    categories = category_str.split('|')
    main_cat = categories[0] if len(categories) > 0 else None
    sub_cat = categories[1] if len(categories) > 1 else None
    sub_sub_cat = categories[2] if len(categories) > 2 else None

    return main_cat, sub_cat, sub_sub_cat

def split_multi_values(value_str: str) -> list:
    """Split comma-separated values"""
    if pd.isna(value_str) or value_str == '':
        return []
    return [v.strip() for v in str(value_str).split(',')]

def load_amazon_data(csv_path: str, db_config: dict):
    """Load Amazon CSV data into MySQL database"""

    try:
        # Read CSV file
        print(f"Reading CSV file: {csv_path}")
        df = pd.read_csv(csv_path)
        print(f"Loaded {len(df)} rows")

        # Connect to database
        print("Connecting to database...")
        connection = mysql.connector.connect(**db_config)
        cursor = connection.cursor()

        # Create database if not exists
        cursor.execute("CREATE DATABASE IF NOT EXISTS amazon_analysis")
        cursor.execute("USE amazon_analysis")

        # Load and execute schema
        print("Setting up database schema...")
        with open('sql/schema/amazon_products.sql', 'r') as f:
            schema_sql = f.read()

        # Execute each statement separately
        for statement in schema_sql.split(';'):
            if statement.strip():
                cursor.execute(statement)

        # Process products data
        print("Processing products data...")
        products_data = []
        categories_data = set()

        for _, row in df.iterrows():
            # Clean product data
            product_data = (
                row['product_id'],
                row['product_name'],
                row['category'],
                clean_price(row['discounted_price']),
                clean_price(row['actual_price']),
                clean_percentage(row['discount_percentage']),
                clean_rating(row['rating']),
                clean_rating_count(row['rating_count']),
                row['about_product'],
                row['img_link'],
                row['product_link']
            )
            products_data.append(product_data)

            # Parse categories
            main_cat, sub_cat, sub_sub_cat = parse_categories(row['category'])
            if main_cat:
                categories_data.add((row['category'], main_cat, sub_cat, sub_sub_cat))

        # Insert products
        print("Inserting products...")
        insert_product_sql = """
        INSERT IGNORE INTO products
        (product_id, product_name, category, discounted_price, actual_price,
         discount_percentage, rating, rating_count, about_product, img_link, product_link)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """
        cursor.executemany(insert_product_sql, products_data)

        # Insert categories
        print("Inserting categories...")
        insert_category_sql = """
        INSERT IGNORE INTO categories (category_path, main_category, sub_category, sub_sub_category)
        VALUES (%s, %s, %s, %s)
        """
        cursor.executemany(insert_category_sql, list(categories_data))

        # Process reviews (this is complex due to multiple reviews per row)
        print("Processing reviews...")
        reviews_data = []

        for _, row in df.iterrows():
            user_ids = split_multi_values(row['user_id'])
            user_names = split_multi_values(row['user_name'])
            review_ids = split_multi_values(row['review_id'])
            review_titles = split_multi_values(row['review_title'])
            review_contents = split_multi_values(row['review_content'])

            # Match reviews by index
            max_reviews = max(len(user_ids), len(user_names), len(review_ids),
                            len(review_titles), len(review_contents))

            for i in range(max_reviews):
                review_data = (
                    review_ids[i] if i < len(review_ids) else None,
                    row['product_id'],
                    user_ids[i] if i < len(user_ids) else None,
                    user_names[i] if i < len(user_names) else None,
                    review_titles[i] if i < len(review_titles) else None,
                    review_contents[i] if i < len(review_contents) else None
                )
                if review_data[0]:  # Only add if review_id exists
                    reviews_data.append(review_data)

        # Insert reviews
        print("Inserting reviews...")
        insert_review_sql = """
        INSERT IGNORE INTO reviews (review_id, product_id, user_id, user_name, review_title, review_content)
        VALUES (%s, %s, %s, %s, %s, %s)
        """
        cursor.executemany(insert_review_sql, reviews_data)

        # Insert price history
        print("Inserting price history...")
        price_history_data = []
        for _, row in df.iterrows():
            discounted = clean_price(row['discounted_price'])
            actual = clean_price(row['actual_price'])
            discount = clean_percentage(row['discount_percentage'])

            if discounted or actual:
                price_history_data.append((row['product_id'], discounted, actual, discount))

        insert_price_sql = """
        INSERT INTO price_history (product_id, discounted_price, actual_price, discount_percentage)
        VALUES (%s, %s, %s, %s)
        """
        cursor.executemany(insert_price_sql, price_history_data)

        # Commit changes
        connection.commit()
        print(f"Successfully loaded {len(products_data)} products and {len(reviews_data)} reviews")

    except Error as e:
        print(f"Database error: {e}")
        if connection:
            connection.rollback()

    except Exception as e:
        print(f"Error: {e}")

    finally:
        if connection and connection.is_connected():
            cursor.close()
            connection.close()
            print("Database connection closed")

if __name__ == "__main__":
    # Database configuration
    db_config = {
        'host': 'localhost',
        'user': 'root',
        'password': '',  # Add your password
        'database': 'amazon_analysis',
        'autocommit': False
    }

    # CSV file path
    csv_path = "/Users/phurbasherpa/Desktop/amazon.csv"

    if len(sys.argv) > 1:
        csv_path = sys.argv[1]

    load_amazon_data(csv_path, db_config)