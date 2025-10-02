-- Amazon Products Database Schema
-- Based on amazon.csv data structure

CREATE DATABASE IF NOT EXISTS amazon_analysis;
USE amazon_analysis;

-- Main products table
CREATE TABLE IF NOT EXISTS products (
    product_id VARCHAR(20) PRIMARY KEY,
    product_name TEXT NOT NULL,
    category VARCHAR(500),
    discounted_price DECIMAL(10,2),
    actual_price DECIMAL(10,2),
    discount_percentage INTEGER,
    rating DECIMAL(2,1),
    rating_count INTEGER,
    about_product TEXT,
    img_link TEXT,
    product_link TEXT,
    INDEX idx_category (category(100)),
    INDEX idx_rating (rating),
    INDEX idx_price (discounted_price),
    INDEX idx_discount (discount_percentage)
);

-- Reviews table (normalized from the CSV)
CREATE TABLE IF NOT EXISTS reviews (
    review_id VARCHAR(20) PRIMARY KEY,
    product_id VARCHAR(20),
    user_id VARCHAR(50),
    user_name VARCHAR(100),
    review_title TEXT,
    review_content TEXT,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    INDEX idx_product_id (product_id),
    INDEX idx_user_id (user_id)
);

-- Price history table (for tracking price changes over time)
CREATE TABLE IF NOT EXISTS price_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id VARCHAR(20),
    discounted_price DECIMAL(10,2),
    actual_price DECIMAL(10,2),
    discount_percentage INTEGER,
    recorded_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    INDEX idx_product_date (product_id, recorded_date)
);

-- Categories table (for better category analysis)
CREATE TABLE IF NOT EXISTS categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_path VARCHAR(500) UNIQUE,
    main_category VARCHAR(100),
    sub_category VARCHAR(100),
    sub_sub_category VARCHAR(100),
    INDEX idx_main_category (main_category)
);