# Amazon Product Analysis SQL Project

This project provides a complete SQL database setup for analyzing Amazon product data from the CSV file located at `/Users/phurbasherpa/Desktop/amazon.csv`.

## Project Structure

```
amazon_sql_project/
├── README.md
└── sql/
    ├── schema/
    │   └── amazon_products.sql      # Database schema definition
    ├── scripts/
    │   ├── load_data.sql           # SQL data loading script
    │   └── load_data_python.py     # Python data loading script
    └── queries/
        ├── basic_queries.sql       # Basic exploration queries
        └── analysis_queries.sql    # Advanced analysis queries
```

## Setup Instructions

### Prerequisites

1. **MySQL Server** installed and running
2. **Python 3.7+** (for Python loading script)
3. Required Python packages: `pandas`, `mysql-connector-python`

### Installation

1. **Install Python dependencies:**
   ```bash
   pip install pandas mysql-connector-python
   ```

2. **Clone/Download this project:**
   ```bash
   cd ~/amazon_sql_project
   ```

3. **Configure database connection:**
   - Edit `sql/scripts/load_data_python.py`
   - Update the `db_config` dictionary with your MySQL credentials:
     ```python
     db_config = {
         'host': 'localhost',
         'user': 'your_username',
         'password': 'your_password',
         'database': 'amazon_analysis',
         'autocommit': False
     }
     ```

### Loading Data

#### Option 1: Using Python Script (Recommended)

```bash
cd ~/amazon_sql_project
python sql/scripts/load_data_python.py
```

This script will:
- Create the database and tables
- Clean and normalize the CSV data
- Handle multi-value fields (reviews, users)
- Insert data into proper relational structure

#### Option 2: Using MySQL CLI

1. **Create the schema:**
   ```bash
   mysql -u your_username -p < sql/schema/amazon_products.sql
   ```

2. **Load data** (requires manual CSV preprocessing):
   ```bash
   mysql -u your_username -p amazon_analysis < sql/scripts/load_data.sql
   ```

## Database Schema

### Tables

1. **products** - Main product information
   - `product_id` (Primary Key)
   - `product_name`, `category`, `about_product`
   - `discounted_price`, `actual_price`, `discount_percentage`
   - `rating`, `rating_count`
   - `img_link`, `product_link`

2. **reviews** - Product reviews (normalized)
   - `review_id` (Primary Key)
   - `product_id` (Foreign Key)
   - `user_id`, `user_name`
   - `review_title`, `review_content`

3. **categories** - Category hierarchy
   - `category_path`, `main_category`
   - `sub_category`, `sub_sub_category`

4. **price_history** - Price tracking over time
   - `product_id`, `discounted_price`, `actual_price`
   - `discount_percentage`, `recorded_date`

## Sample Queries

### Basic Exploration

```sql
-- View database overview
USE amazon_analysis;

-- Count records
SELECT 'Products' as table_name, COUNT(*) as record_count FROM products
UNION ALL
SELECT 'Reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'Categories', COUNT(*) FROM categories;

-- Top categories
SELECT main_category, COUNT(*) as product_count
FROM products p
JOIN categories c ON p.category = c.category_path
GROUP BY main_category
ORDER BY product_count DESC
LIMIT 10;
```

### Advanced Analysis

```sql
-- Top rated products with significant reviews
SELECT product_name, rating, rating_count, discounted_price
FROM products
WHERE rating_count >= 1000 AND rating >= 4.0
ORDER BY rating DESC, rating_count DESC
LIMIT 10;

-- Price vs Rating analysis
SELECT
    CASE
        WHEN discounted_price < 500 THEN 'Budget'
        WHEN discounted_price < 1500 THEN 'Mid-range'
        ELSE 'Premium'
    END as price_segment,
    ROUND(AVG(rating), 2) as avg_rating,
    COUNT(*) as product_count
FROM products
WHERE discounted_price IS NOT NULL AND rating IS NOT NULL
GROUP BY price_segment;
```

## Running Pre-built Queries

### Basic Queries
```bash
mysql -u your_username -p amazon_analysis < sql/queries/basic_queries.sql
```

### Analysis Queries
```bash
mysql -u your_username -p amazon_analysis < sql/queries/analysis_queries.sql
```

## Key Insights You Can Discover

1. **Price Analysis:**
   - Average prices by category
   - Discount patterns
   - Price-rating correlations

2. **Product Performance:**
   - Top-rated products
   - Most reviewed items
   - Category performance metrics

3. **Market Insights:**
   - Popular categories
   - Price distribution
   - Customer review patterns

4. **Quality Metrics:**
   - Rating distributions
   - Review volume analysis
   - Category-wise quality trends

## Data Characteristics

- **Products:** ~10K+ Amazon products
- **Categories:** Electronics, Computers & Accessories focus
- **Price Range:** ₹100 - ₹50,000+
- **Ratings:** 1.0 - 5.0 scale
- **Reviews:** Multiple reviews per product

## Terminal Commands

Start your analysis session:

```bash
# Navigate to project
cd ~/amazon_sql_project

# Connect to MySQL
mysql -u your_username -p

# Use the database
USE amazon_analysis;

# Run a quick analysis
SELECT main_category, COUNT(*) as products, ROUND(AVG(rating), 2) as avg_rating
FROM products p
JOIN categories c ON p.category = c.category_path
WHERE rating IS NOT NULL
GROUP BY main_category
ORDER BY products DESC;
```

## Troubleshooting

- **Connection issues:** Verify MySQL credentials and server status
- **Import errors:** Check CSV file path and format
- **Performance:** Add indexes for large queries
- **Encoding:** Ensure UTF-8 support for international characters

## Next Steps

1. **Visualization:** Connect to Tableau, Power BI, or Python/R for charts
2. **API Integration:** Build REST API for web applications
3. **Real-time Updates:** Set up automated data refresh pipelines
4. **Machine Learning:** Use data for recommendation systems

---

**Happy Analyzing! 🚀**