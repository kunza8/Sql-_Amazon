-- Amazon Product Analysis Queries

USE amazon_analysis;

-- 1. Top 10 Most Expensive Products
SELECT
    product_id,
    product_name,
    category,
    actual_price,
    discounted_price,
    discount_percentage,
    rating
FROM products
WHERE actual_price IS NOT NULL
ORDER BY actual_price DESC
LIMIT 10;

-- 2. Products with Highest Discounts
SELECT
    product_id,
    product_name,
    actual_price,
    discounted_price,
    discount_percentage,
    (actual_price - discounted_price) as savings_amount
FROM products
WHERE discount_percentage IS NOT NULL
ORDER BY discount_percentage DESC
LIMIT 10;

-- 3. Top Rated Products (min 100 ratings)
SELECT
    product_id,
    product_name,
    category,
    rating,
    rating_count,
    discounted_price
FROM products
WHERE rating_count >= 100 AND rating IS NOT NULL
ORDER BY rating DESC, rating_count DESC
LIMIT 15;

-- 4. Category Analysis - Average Prices and Ratings
SELECT
    main_category,
    COUNT(*) as product_count,
    ROUND(AVG(p.discounted_price), 2) as avg_discounted_price,
    ROUND(AVG(p.actual_price), 2) as avg_actual_price,
    ROUND(AVG(p.rating), 2) as avg_rating,
    ROUND(AVG(p.discount_percentage), 1) as avg_discount_percent
FROM products p
JOIN categories c ON p.category = c.category_path
WHERE p.discounted_price IS NOT NULL
GROUP BY main_category
ORDER BY product_count DESC;

-- 5. Price Range Distribution
SELECT
    CASE
        WHEN discounted_price < 200 THEN 'Under ₹200'
        WHEN discounted_price < 500 THEN '₹200-₹500'
        WHEN discounted_price < 1000 THEN '₹500-₹1000'
        WHEN discounted_price < 2000 THEN '₹1000-₹2000'
        WHEN discounted_price < 5000 THEN '₹2000-₹5000'
        ELSE 'Over ₹5000'
    END as price_range,
    COUNT(*) as product_count,
    ROUND(AVG(rating), 2) as avg_rating
FROM products
WHERE discounted_price IS NOT NULL
GROUP BY
    CASE
        WHEN discounted_price < 200 THEN 'Under ₹200'
        WHEN discounted_price < 500 THEN '₹200-₹500'
        WHEN discounted_price < 1000 THEN '₹500-₹1000'
        WHEN discounted_price < 2000 THEN '₹1000-₹2000'
        WHEN discounted_price < 5000 THEN '₹2000-₹5000'
        ELSE 'Over ₹5000'
    END
ORDER BY
    MIN(discounted_price);

-- 6. Most Reviewed Products
SELECT
    p.product_id,
    p.product_name,
    p.rating,
    p.rating_count,
    COUNT(r.review_id) as actual_reviews_in_data
FROM products p
LEFT JOIN reviews r ON p.product_id = r.product_id
GROUP BY p.product_id, p.product_name, p.rating, p.rating_count
ORDER BY p.rating_count DESC
LIMIT 10;

-- 7. Products with Significant Price Gaps (High potential overpricing)
SELECT
    product_id,
    product_name,
    actual_price,
    discounted_price,
    discount_percentage,
    (actual_price - discounted_price) as price_gap,
    rating,
    rating_count
FROM products
WHERE actual_price IS NOT NULL
  AND discounted_price IS NOT NULL
  AND (actual_price - discounted_price) > 1000
ORDER BY (actual_price - discounted_price) DESC
LIMIT 15;

-- 8. Category Performance by Rating
SELECT
    c.main_category,
    COUNT(*) as total_products,
    COUNT(CASE WHEN p.rating >= 4.0 THEN 1 END) as high_rated_products,
    ROUND(
        COUNT(CASE WHEN p.rating >= 4.0 THEN 1 END) * 100.0 / COUNT(*),
        2
    ) as high_rating_percentage,
    ROUND(AVG(p.rating), 2) as avg_rating
FROM products p
JOIN categories c ON p.category = c.category_path
WHERE p.rating IS NOT NULL
GROUP BY c.main_category
HAVING COUNT(*) >= 10
ORDER BY high_rating_percentage DESC;

-- 9. Discount Analysis by Category
SELECT
    c.main_category,
    COUNT(*) as products_with_discount,
    ROUND(AVG(p.discount_percentage), 1) as avg_discount_percent,
    MIN(p.discount_percentage) as min_discount,
    MAX(p.discount_percentage) as max_discount,
    ROUND(AVG(p.actual_price - p.discounted_price), 2) as avg_savings
FROM products p
JOIN categories c ON p.category = c.category_path
WHERE p.discount_percentage IS NOT NULL
  AND p.discount_percentage > 0
GROUP BY c.main_category
ORDER BY avg_discount_percent DESC;

-- 10. Price vs Rating Correlation Analysis
SELECT
    CASE
        WHEN discounted_price < 500 THEN 'Budget (Under ₹500)'
        WHEN discounted_price < 1500 THEN 'Mid-range (₹500-₹1500)'
        ELSE 'Premium (Over ₹1500)'
    END as price_segment,
    COUNT(*) as product_count,
    ROUND(AVG(rating), 2) as avg_rating,
    ROUND(AVG(rating_count), 0) as avg_review_count,
    ROUND(MIN(rating), 2) as min_rating,
    ROUND(MAX(rating), 2) as max_rating
FROM products
WHERE discounted_price IS NOT NULL
  AND rating IS NOT NULL
GROUP BY
    CASE
        WHEN discounted_price < 500 THEN 'Budget (Under ₹500)'
        WHEN discounted_price < 1500 THEN 'Mid-range (₹500-₹1500)'
        ELSE 'Premium (Over ₹1500)'
    END
ORDER BY AVG(discounted_price);

-- 11. Top Users by Review Count
SELECT
    user_name,
    COUNT(*) as review_count,
    COUNT(DISTINCT product_id) as products_reviewed
FROM reviews
WHERE user_name IS NOT NULL
  AND user_name != ''
GROUP BY user_name
ORDER BY review_count DESC
LIMIT 20;

-- 12. Monthly Product Analysis (if you have date data)
-- This query assumes you add date information to track when products were added
SELECT
    DATE_FORMAT(recorded_date, '%Y-%m') as month,
    COUNT(DISTINCT p.product_id) as products_added,
    ROUND(AVG(p.discounted_price), 2) as avg_price,
    ROUND(AVG(p.rating), 2) as avg_rating
FROM products p
JOIN price_history ph ON p.product_id = ph.product_id
GROUP BY DATE_FORMAT(recorded_date, '%Y-%m')
ORDER BY month DESC;