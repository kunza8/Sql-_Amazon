-- Basic Amazon Data Exploration Queries

USE amazon_analysis;

-- 1. Count total records
SELECT 'Total Products' as metric, COUNT(*) as count FROM products
UNION ALL
SELECT 'Total Reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'Total Categories', COUNT(*) FROM categories;

-- 2. Basic product information
SELECT
    product_id,
    product_name,
    discounted_price,
    actual_price,
    rating,
    rating_count
FROM products
LIMIT 10;

-- 3. Unique categories
SELECT DISTINCT main_category
FROM categories
ORDER BY main_category;

-- 4. Price statistics
SELECT
    COUNT(*) as total_products,
    MIN(discounted_price) as min_price,
    MAX(discounted_price) as max_price,
    ROUND(AVG(discounted_price), 2) as avg_price,
    ROUND(STD(discounted_price), 2) as price_std_dev
FROM products
WHERE discounted_price IS NOT NULL;

-- 5. Rating distribution
SELECT
    rating,
    COUNT(*) as product_count
FROM products
WHERE rating IS NOT NULL
GROUP BY rating
ORDER BY rating DESC;

-- 6. Top 5 categories by product count
SELECT
    main_category,
    COUNT(*) as product_count
FROM products p
JOIN categories c ON p.category = c.category_path
GROUP BY main_category
ORDER BY product_count DESC
LIMIT 5;

-- 7. Products without reviews in dataset
SELECT
    p.product_id,
    p.product_name,
    p.rating_count
FROM products p
LEFT JOIN reviews r ON p.product_id = r.product_id
WHERE r.product_id IS NULL
LIMIT 10;

-- 8. Average discount by main category
SELECT
    c.main_category,
    COUNT(*) as products,
    ROUND(AVG(p.discount_percentage), 1) as avg_discount_percent
FROM products p
JOIN categories c ON p.category = c.category_path
WHERE p.discount_percentage IS NOT NULL
GROUP BY c.main_category
ORDER BY avg_discount_percent DESC;

-- 9. Data quality check - missing values
SELECT
    'product_name' as field,
    COUNT(*) - COUNT(product_name) as missing_count,
    ROUND((COUNT(*) - COUNT(product_name)) * 100.0 / COUNT(*), 2) as missing_percent
FROM products
UNION ALL
SELECT
    'discounted_price',
    COUNT(*) - COUNT(discounted_price),
    ROUND((COUNT(*) - COUNT(discounted_price)) * 100.0 / COUNT(*), 2)
FROM products
UNION ALL
SELECT
    'actual_price',
    COUNT(*) - COUNT(actual_price),
    ROUND((COUNT(*) - COUNT(actual_price)) * 100.0 / COUNT(*), 2)
FROM products
UNION ALL
SELECT
    'rating',
    COUNT(*) - COUNT(rating),
    ROUND((COUNT(*) - COUNT(rating)) * 100.0 / COUNT(*), 2)
FROM products;

-- 10. Sample of products with full information
SELECT
    product_id,
    LEFT(product_name, 50) as product_name,
    c.main_category,
    discounted_price,
    actual_price,
    discount_percentage,
    rating,
    rating_count
FROM products p
JOIN categories c ON p.category = c.category_path
WHERE p.discounted_price IS NOT NULL
  AND p.actual_price IS NOT NULL
  AND p.rating IS NOT NULL
  AND p.rating_count IS NOT NULL
ORDER BY rating_count DESC
LIMIT 10;