-- Data Loading Script for Amazon CSV
-- Run this after creating the schema

USE amazon_analysis;

-- Load data from CSV file
-- Note: Adjust the file path to match your CSV location
LOAD DATA LOCAL INFILE '/Users/phurbasherpa/Desktop/amazon.csv'
INTO TABLE temp_amazon_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, product_name, category, discounted_price_str, actual_price_str, discount_percentage_str,
 rating_str, rating_count_str, about_product, user_ids, user_names, review_ids, review_titles, review_contents, img_link, product_link);

-- Create temporary table to handle CSV import
CREATE TEMPORARY TABLE temp_amazon_data (
    product_id VARCHAR(20),
    product_name TEXT,
    category VARCHAR(500),
    discounted_price_str VARCHAR(20),
    actual_price_str VARCHAR(20),
    discount_percentage_str VARCHAR(10),
    rating_str VARCHAR(10),
    rating_count_str VARCHAR(20),
    about_product TEXT,
    user_ids TEXT,
    user_names TEXT,
    review_ids TEXT,
    review_titles TEXT,
    review_contents TEXT,
    img_link TEXT,
    product_link TEXT
);

-- Insert into products table with data cleaning
INSERT INTO products (product_id, product_name, category, discounted_price, actual_price, discount_percentage, rating, rating_count, about_product, img_link, product_link)
SELECT DISTINCT
    product_id,
    product_name,
    category,
    CASE
        WHEN discounted_price_str REGEXP '^₹[0-9,]+$' THEN
            CAST(REPLACE(REPLACE(discounted_price_str, '₹', ''), ',', '') AS DECIMAL(10,2))
        ELSE NULL
    END as discounted_price,
    CASE
        WHEN actual_price_str REGEXP '^₹[0-9,]+$' THEN
            CAST(REPLACE(REPLACE(actual_price_str, '₹', ''), ',', '') AS DECIMAL(10,2))
        ELSE NULL
    END as actual_price,
    CASE
        WHEN discount_percentage_str REGEXP '^[0-9]+%$' THEN
            CAST(REPLACE(discount_percentage_str, '%', '') AS INTEGER)
        ELSE NULL
    END as discount_percentage,
    CASE
        WHEN rating_str REGEXP '^[0-9.]+$' THEN
            CAST(rating_str AS DECIMAL(2,1))
        ELSE NULL
    END as rating,
    CASE
        WHEN rating_count_str REGEXP '^[0-9,]+$' THEN
            CAST(REPLACE(rating_count_str, ',', '') AS INTEGER)
        ELSE NULL
    END as rating_count,
    about_product,
    img_link,
    product_link
FROM temp_amazon_data
WHERE product_id IS NOT NULL AND product_id != '';

-- Parse and insert categories
INSERT INTO categories (category_path, main_category, sub_category, sub_sub_category)
SELECT DISTINCT
    category as category_path,
    SUBSTRING_INDEX(category, '|', 1) as main_category,
    CASE
        WHEN CHAR_LENGTH(category) - CHAR_LENGTH(REPLACE(category, '|', '')) >= 1 THEN
            SUBSTRING_INDEX(SUBSTRING_INDEX(category, '|', 2), '|', -1)
        ELSE NULL
    END as sub_category,
    CASE
        WHEN CHAR_LENGTH(category) - CHAR_LENGTH(REPLACE(category, '|', '')) >= 2 THEN
            SUBSTRING_INDEX(SUBSTRING_INDEX(category, '|', 3), '|', -1)
        ELSE NULL
    END as sub_sub_category
FROM temp_amazon_data
WHERE category IS NOT NULL AND category != '';

-- Insert price history (current prices)
INSERT INTO price_history (product_id, discounted_price, actual_price, discount_percentage)
SELECT
    product_id,
    discounted_price,
    actual_price,
    discount_percentage
FROM products
WHERE discounted_price IS NOT NULL OR actual_price IS NOT NULL;