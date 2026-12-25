create database walmartdb;

CREATE TABLE sales (
    invoice_id VARCHAR(30) PRIMARY KEY,
    branch VARCHAR(30) NOT NULL,
    city VARCHAR(30) NOT NULL,
    customer_type VARCHAR(30) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    product_line VARCHAR(100) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    quantity INTEGER NOT NULL,
    vat NUMERIC(10,4) NOT NULL,
    total NUMERIC(12,4) NOT NULL,
    date TIMESTAMP NOT NULL,
    time TIME NOT NULL,
    payment VARCHAR(30) NOT NULL,
    cogs NUMERIC(10,2) NOT NULL,
    gross_margin_pct NUMERIC(11,9),
    gross_income NUMERIC(12,4),
    rating NUMERIC(3,1),
    time_of_day VARCHAR(20),
    day_name VARCHAR(15),
    month_name VARCHAR(15),
    product_category VARCHAR(20)
);

select * from sales;


select count(*) as total_records from sales;


                                              --- data cleaning 

-- 1. Check Total Records
select count(*) as total_records from sales;

--2.  Check Duplicate Invoice IDs

SELECT
    invoice_id,
    COUNT(*) AS total
FROM sales
GROUP BY invoice_id
HAVING COUNT(*) > 1;

-- 3. Check NULL Values
SELECT
    COUNT(*) FILTER (WHERE invoice_id IS NULL) AS invoice_id,
    COUNT(*) FILTER (WHERE branch IS NULL) AS branch,
    COUNT(*) FILTER (WHERE city IS NULL) AS city,
    COUNT(*) FILTER (WHERE customer_type IS NULL) AS customer_type,
    COUNT(*) FILTER (WHERE gender IS NULL) AS gender,
    COUNT(*) FILTER (WHERE product_name IS NULL) AS product_name,
    COUNT(*) FILTER (WHERE product_line IS NULL) AS product_line,
    COUNT(*) FILTER (WHERE unit_price IS NULL) AS unit_price,
    COUNT(*) FILTER (WHERE quantity IS NULL) AS quantity,
    COUNT(*) FILTER (WHERE vat IS NULL) AS vat,
    COUNT(*) FILTER (WHERE total IS NULL) AS total,
    COUNT(*) FILTER (WHERE date IS NULL) AS sale_date,
    COUNT(*) FILTER (WHERE time IS NULL) AS sale_time,
    COUNT(*) FILTER (WHERE payment IS NULL) AS payment,
    COUNT(*) FILTER (WHERE cogs IS NULL) AS cogs,
    COUNT(*) FILTER (WHERE gross_margin_pct IS NULL) AS gross_margin_pct,
    COUNT(*) FILTER (WHERE gross_income IS NULL) AS gross_income,
    COUNT(*) FILTER (WHERE rating IS NULL) AS rating
FROM sales;

-- 4.Check Blank Values
SELECT *
FROM sales
WHERE TRIM(city) = ''
   OR TRIM(branch) = ''
   OR TRIM(customer_type) = ''
   OR TRIM(product_line) = ''
   OR TRIM(payment) = '';

-- 5. Remove Extra Spaces
UPDATE sales
SET
    city = TRIM(city),
    branch = TRIM(branch),
    customer_type = TRIM(customer_type),
    gender = TRIM(gender),
    product_name = TRIM(product_name),
    product_line = TRIM(product_line),
    payment = TRIM(payment);
-- 6.Verify Data Types

-- PostgreSQL does not support DESCRIBE sales.
SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'sales'
ORDER BY ordinal_position;


-- validate Quantity
SELECT *
FROM sales
WHERE quantity <= 0;

-- validate Quantity
SELECT *
FROM sales
WHERE quantity <= 0;
-- 2.                                                ----Feature Engineering



-- 1. Time of Day
SELECT
    time,
    CASE
        WHEN time BETWEEN TIME '00:00:00'
                      AND TIME '12:00:00'
            THEN 'Morning'

        WHEN time > TIME '12:00:00'
         AND time <= TIME '16:00:00'
            THEN 'Afternoon'

        ELSE 'Evening'
    END AS time_of_day
FROM sales;

UPDATE sales
SET time_of_day =
    CASE
        WHEN time <= TIME '12:00:00'
            THEN 'Morning'
        WHEN time <= TIME '16:00:00'
            THEN 'Afternoon'
        ELSE 'Evening'
    END;

	-- day name 
	SELECT
    date,
    TRIM(TO_CHAR(date, 'Day')) AS day_name
FROM sales;

UPDATE sales
SET day_name = TRIM(TO_CHAR(date, 'Day'));

-- Month Name
SELECT
    date,
    TRIM(TO_CHAR(date, 'Month')) AS month_name
FROM sales;


-- Update existing column:
UPDATE sales
SET month_name = TRIM(TO_CHAR(date, 'Month'));

ALTER TABLE sales
ADD COLUMN IF NOT EXISTS state VARCHAR(200);

-- 3.                  Exploratory Data Analysis (EDA)

-- 1. Display all sales records
SELECT *
FROM sales;

-- 2. which city is each branch situated?
SELECT DISTINCT
    branch,
    city
FROM sales
ORDER BY branch;

-- B.              Product Analysis
-- 1. How many distinct product lines are there?
SELECT COUNT(DISTINCT product_line) AS total_product_lines
FROM sales;
 
 -- What is the most common payment method?
 SELECT
    payment,
    COUNT(payment) AS common_payment_method
FROM sales
GROUP BY payment
ORDER BY common_payment_method DESC
LIMIT 1;

-- 3. What is the most selling product line?
SELECT
    product_line,
    COUNT(product_line) AS most_selling_product
FROM sales
GROUP BY product_line
ORDER BY most_selling_product DESC
LIMIT 1;


-- 4. What is the total revenue by month?
SELECT
    month_name,
    SUM(total) AS total_revenue
FROM sales
GROUP BY month_name
ORDER BY MIN(EXTRACT(MONTH FROM date));


-- 5. Which month recorded the highest COGS?
SELECT
    month_name,
    SUM(cogs) AS total_cogs
FROM sales
GROUP BY month_name
ORDER BY total_cogs DESC;


-- 6. Which product line generated the highest revenue?
SELECT
    product_line,
    SUM(total) AS total_revenue
FROM sales
GROUP BY product_line
ORDER BY total_revenue DESC
LIMIT 1;


-- 7. Which city has the highest revenue?
SELECT
    city,
    SUM(total) AS total_revenue
FROM sales
GROUP BY city
ORDER BY total_revenue DESC
LIMIT 1;


-- 8. Which product line incurred the highest VAT?
SELECT
    product_line,
    SUM(vat) AS total_vat
FROM sales
GROUP BY product_line
ORDER BY total_vat DESC
-- LIMIT 1;
-- Classify products as Good or Bad based on average sales.

-- Your original code uses @avg_total, which is MySQL-specific. Here is the PostgreSQL version.
UPDATE sales
SET product_category =
    CASE
        WHEN total >= (SELECT AVG(total) FROM sales)
            THEN 'Good'
        ELSE 'Bad'
    END;

-- 10. Which branch sold more products than average products sold?
WITH branch_sales AS (
    SELECT
        branch,
        SUM(quantity) AS quantity
    FROM sales
    GROUP BY branch
)
SELECT
    branch,
    quantity
FROM branch_sales
WHERE quantity > (
    SELECT AVG(quantity)
    FROM branch_sales
)
ORDER BY quantity DESC;

-- 11. What is the most common product line by gender?
SELECT
    gender,
    product_line,
    COUNT(gender) AS total_count
FROM sales
GROUP BY gender, product_line
ORDER BY total_count DESC;

-- 12.What is the average rating of each product line?
SELECT
    product_line,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales
GROUP BY product_line
ORDER BY average_rating DESC;

	-- Top Advanced SQL Questions for Sales Analysis
	
-- 1. Which products contribute to 80% of total revenue? (Pareto Analysis)
WITH sales_cte AS (
    SELECT
        product_name,
        SUM(total) AS revenue
    FROM sales
    GROUP BY product_name
),
pareto AS (
    SELECT
        product_name,
        revenue,
        SUM(revenue) OVER (
            ORDER BY revenue DESC
        ) AS running_sales,
        SUM(revenue) OVER () AS total_sales
    FROM sales_cte
)
SELECT
    *,
    ROUND(
        (running_sales / NULLIF(total_sales, 0)) * 100,
        2
    ) AS cumulative_percentage
FROM pareto
WHERE running_sales / NULLIF(total_sales, 0) <= 0.80
ORDER BY revenue DESC;


-- 2. Rank Products by Revenue within each State

-- First, make sure you have populated the state column.
SELECT
    state,
    product_name,
    SUM(total) AS revenue,
    RANK() OVER (
        PARTITION BY state
        ORDER BY SUM(total) DESC
    ) AS product_rank
FROM sales
GROUP BY state, product_name
ORDER BY state, product_rank;


-- 3. Month-over-Month Sales Growth
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', date) AS month_date,
        EXTRACT(MONTH FROM date) AS month_no,
        TO_CHAR(date, 'Month') AS month_name,
        SUM(total) AS sales
    FROM sales
    GROUP BY
        DATE_TRUNC('month', date),
        EXTRACT(MONTH FROM date),
        TO_CHAR(date, 'Month')
),
growth AS (
    SELECT
        *,
        LAG(sales) OVER (
            ORDER BY month_date
        ) AS previous_month
    FROM monthly_sales
)
SELECT
    month_name,
    sales,
    previous_month,
    ROUND(
        (sales - previous_month) * 100.0 /
        NULLIF(previous_month, 0),
        2
    ) AS growth_percentage
FROM growth
ORDER BY month_date;


-- 4. Top 3 Products in Every Branch
WITH product_sales AS (
    SELECT
        branch,
        product_name,
        SUM(total) AS sales,
        DENSE_RANK() OVER (
            PARTITION BY branch
            ORDER BY SUM(total) DESC
        ) AS rnk
    FROM sales
    GROUP BY branch, product_name
)
SELECT *
FROM product_sales
WHERE rnk <= 3
ORDER BY branch, rnk;


-- 5. Which Payment Method Generates Highest Revenue?
SELECT
    payment,
    COUNT(*) AS total_orders,
    SUM(total) AS revenue,
    ROUND(AVG(total), 2) AS average_bill
FROM sales
GROUP BY payment
ORDER BY revenue DESC;


-- 6. Sales Contribution by State
SELECT
    state,
    SUM(total) AS sales,
    ROUND(
        SUM(total) * 100.0 /
        NULLIF(SUM(SUM(total)) OVER (), 0),
        2
    ) AS contribution_percentage
FROM sales
GROUP BY state
ORDER BY sales DESC;


-- 7. Which Day Generates Maximum Revenue?
SELECT
    day_name,
    SUM(total) AS revenue,
    RANK() OVER (
        ORDER BY SUM(total) DESC
    ) AS rnk
FROM sales
GROUP BY day_name
ORDER BY rnk;


-- 8. Display All Sales Records
SELECT *
FROM sales;


-- 9. Best Selling Product by Quantity
SELECT
    product_name,
    SUM(quantity) AS qty,
    DENSE_RANK() OVER (
        ORDER BY SUM(quantity) DESC
    ) AS rnk
FROM sales
GROUP BY product_name
ORDER BY rnk;


10. Display Orders Table

Your original file contains USE sql_interview and SELECT * FROM orders. PostgreSQL does not support USE, and this query belongs to a different table/database. Run it separately only if you have an orders table in the database you connected to:
SELECT *
FROM orders;


5. Sales Analysis
1. Number of sales made in each time of the day per weekday
SELECT
    day_name,
    time_of_day,
    COUNT(invoice_id) AS total_sales
FROM sales
WHERE day_name NOT IN ('Saturday', 'Sunday')
GROUP BY day_name, time_of_day
ORDER BY total_sales DESC;


2. Identify the customer type that generates the highest revenue.
SELECT
    customer_type,
    SUM(total) AS total_sales
FROM sales
GROUP BY customer_type
ORDER BY total_sales DESC
LIMIT 1;


3. Which city has the largest total VAT?
SELECT
    city,
    SUM(vat) AS total_vat
FROM sales
GROUP BY city
ORDER BY total_vat DESC
LIMIT 1;


4. Which customer type pays the most VAT?
SELECT
    customer_type,
    SUM(vat) AS total_vat
FROM sales
GROUP BY customer_type
ORDER BY total_vat DESC
LIMIT 1;


6. Customer Analysis
1. How many unique customer types does the data have?
SELECT COUNT(DISTINCT customer_type) AS unique_customer_types
FROM sales;


2. How many unique payment methods does the data have?
SELECT COUNT(DISTINCT payment) AS unique_payment_methods
FROM sales;


3. Which is the most common customer type?
SELECT
    customer_type,
    COUNT(customer_type) AS common_customer
FROM sales
GROUP BY customer_type
ORDER BY common_customer DESC
LIMIT 1;


4. Which customer type buys the most?

Highest revenue:
SELECT
    customer_type,
    SUM(total) AS total_sales
FROM sales
GROUP BY customer_type
ORDER BY total_sales DESC
LIMIT 1;


Most transactions:
SELECT
    customer_type,
    COUNT(*) AS most_buyer
FROM sales
GROUP BY customer_type
ORDER BY most_buyer DESC
LIMIT 1;


5. What is the gender of most customers?
SELECT
    gender,
    COUNT(*) AS all_genders
FROM sales
GROUP BY gender
ORDER BY all_genders DESC
LIMIT 1;


6. What is the gender distribution per branch?
SELECT
    branch,
    gender,
    COUNT(gender) AS gender_distribution
FROM sales
GROUP BY branch, gender
ORDER BY branch;


7. Which time of the day do customers give the highest ratings?
SELECT
    time_of_day,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales
GROUP BY time_of_day
ORDER BY average_rating DESC
LIMIT 1;


8. Which time of the day do customers give the highest ratings per branch?
SELECT
    branch,
    time_of_day,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales
GROUP BY branch, time_of_day
ORDER BY branch, average_rating DESC;


Alternative using Window Function:
SELECT DISTINCT
    branch,
    time_of_day,
    ROUND(
        AVG(rating) OVER (
            PARTITION BY branch, time_of_day
        ),
        2
    ) AS average_rating
FROM sales
ORDER BY branch, average_rating DESC;


9. Which day of the week has the best average ratings?
SELECT
    day_name,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales
GROUP BY day_name
ORDER BY average_rating DESC
LIMIT 1;


10. Which day of the week has the best average ratings per branch?
SELECT
    branch,
    day_name,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales
GROUP BY branch, day_name
ORDER BY branch, average_rating DESC;


Alternative using Window Function:
SELECT DISTINCT
    branch,
    day_name,
    ROUND(
        AVG(rating) OVER (
            PARTITION BY branch, day_name
        ),
        2
    ) AS average_rating
FROM sales
ORDER BY branch, average_rating DESC;


7. Final Verification
Run this query after completing all the above operations:
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT invoice_id) AS unique_invoices,
    COUNT(DISTINCT product_name) AS unique_products,
    COUNT(DISTINCT city) AS total_cities,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(total), 2) AS total_revenue,
    ROUND(SUM(cogs), 2) AS total_cogs,
    ROUND(SUM(gross_income), 2) AS total_gross_income,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales;


	