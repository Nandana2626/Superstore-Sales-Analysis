-- Superstore Sales Analysis

SELECT DATABASE();
SHOW VARIABLES LIKE 'local_infile'; 
SET GLOBAL local_infile = 1; 

SHOW TABLES;
-- create an empty table orders
CREATE TABLE orders (
    row_id INT,
    order_id VARCHAR(25),
    order_date DATE,
    ship_date DATE,
    ship_mode VARCHAR(30),
    customer_id VARCHAR(25),
    customer_name VARCHAR(100),
    segment VARCHAR(30),
    country VARCHAR(50),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    region VARCHAR(30),
    product_id VARCHAR(30),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name VARCHAR(255),
    sales DECIMAL(12,4),
    quantity INT,
    discount DECIMAL(6,4),
    profit DECIMAL(12,4),
    delivery_days INT
);

CREATE TABLE returns (
    returned VARCHAR(10),
    order_id VARCHAR(25)
);

CREATE TABLE people (
    person VARCHAR(100),
    region VARCHAR(30)
);
-- load the data 

LOAD DATA INFILE '/path/to/orders.csv'
INTO TABLE orders
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@row_id, @order_id, @order_date, @ship_date,
 @ship_mode, @customer_id, @customer_name, @segment,
 @country, @city, @state, @postal_code, @region,
 @product_id, @category, @sub_category, @product_name,
 @sales, @quantity, @discount, @profit, @delivery_days)
SET
row_id = @row_id,
order_id = @order_id,
order_date = STR_TO_DATE(@order_date, '%d-%m-%Y'),
ship_date = STR_TO_DATE(@ship_date, '%d-%m-%Y'),
ship_mode = @ship_mode,
customer_id = @customer_id,
customer_name = @customer_name,
segment = @segment,
country = @country,
city = @city,
state = @state,
postal_code = NULLIF(@postal_code, ''),
region = @region,
product_id = @product_id,
category = @category,
sub_category = @sub_category,
product_name = @product_name,
sales = @sales,
quantity = @quantity,
discount = @discount,
profit = @profit,
delivery_days = @delivery_days;

LOAD DATA INFILE
'/path/to/returns.csv'
INTO TABLE returns
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(order_id, returned);

LOAD DATA INFILE
'/path/to/people.csv'
INTO TABLE people
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(person, region);


-- Questions

-- Q1. How many records are there in the Orders table?
SELECT COUNT(*) FROM orders;

-- Q2. How many distinct customers are present in the dataset?
SELECT COUNT(DISTINCT(customer_id)) AS distinct_customers FROM orders;

-- Q3. How many distinct orders are present in the dataset?
SELECT COUNT(DISTINCT order_id) AS distinct_orders FROM orders;

-- Q4. What is the total sales revenue?
SELECT SUM(sales) AS total_revenue FROM orders;

-- Q5. What is the total profit?
SELECT SUM(profit) AS total_profit FROM orders;

-- Q6. What is the total quantity of products sold?
SELECT SUM(quantity) AS total_prdocts_sold FROM orders;

-- Q7. What is the average discount offered?
SELECT AVG(discount) AS avg_discount FROM orders;

-- Q8. What is the average profit per order line?
SELECT AVG(profit) AS avg_profit FROM orders;

-- Q9. Display all orders where the sales amount is greater than 1000.
SELECT * FROM orders WHERE sales > 1000;

-- Q10. Find all orders where the profit is negative.
SELECT * FROM orders WHERE profit <0;

-- Q11. Display orders that have a discount greater than or equal to 0.5.
SELECT * FROM orders WHERE discount >= 0.5;

-- Q12. Display the 10 products with the highest sales.
SELECT product_name,sales FROM orders ORDER BY sales DESC LIMIT 10;

-- Q13. Find the 5 order lines with the lowest profit.
SELECT * FROM orders ORDER BY profit LIMIT 5;

-- Q14. Calculate total sales for each product category.
SELECT category, sum(sales) AS total_sales FROM orders GROUP BY category;

-- Q15. Calculate total profit for each product category.
SELECT category, sum(profit) AS total_profit FROM orders GROUP BY category;

-- Q16. Find the total sales for each region.
SELECT region, sum(sales) AS total_sales FROM orders GROUP BY region;

-- Q17. Count the number of orders in each ship mode.
-- (Count distinct Order IDs, not rows.)
SELECT ship_mode, count(distinct order_id) AS total_orders FROM orders GROUP BY ship_mode;

-- Q18. Find the average discount for each product category.
SELECT category, avg(discount) AS avg_discount FROM orders GROUP BY category;

-- Q19. Which product category generates the highest sales?
SELECT category, sum(sales) as total_sales FROM orders GROUP BY category order by total_sales desc limit 1;

-- Q20. Which region generates the highest profit?
SELECT region, sum(profit) AS total_profit FROM orders GROUP BY region order by total_profit desc limit 1;

-- Q21. Which ship mode has the highest number of orders?
SELECT ship_mode, count(distinct order_id) AS total_orders FROM orders GROUP BY ship_mode order by total_orders desc limit 1;

-- Q22. Which product sub-category generates the lowest profit?
SELECT sub_category, sum(profit) AS total_profit FROM orders GROUP BY sub_category order by total_profit limit 1;

-- Q23. Which customer has generated the highest total sales?
SELECT customer_id,customer_name, sum(sales) AS total_sales FROM orders GROUP BY customer_id, customer_name order by total_sales desc limit 1;

-- Q24. Which are the top 10 customers based on total sales?
SELECT customer_id,customer_name, sum(sales) AS total_sales FROM orders GROUP BY customer_id, customer_name order by total_sales desc limit 10;

-- Q25. Find the total sales and total profit for each combination of region and category.
SELECT region, category,sum(sales) as total_sales,sum(profit) as total_profit FROM orders group by region,category;

-- Q26. Find the customers who have placed more than 10 distinct orders.
select customer_id,customer_name,country,count(distinct order_id) as orders_placed from orders group by customer_id,customer_name,country having orders_placed >10;

-- Q27. Find the product sub-categories where the total profit is negative.
select sub_category,sum(profit) as total_profit from orders group by sub_category having total_profit<0;

-- Q28. Find the categories whose average discount is greater than 0.2.
select category,avg(discount) as avg_discount from orders group by category having avg_discount >0.2;

-- Q29. Find the regions where total sales exceed 500000.
select region, sum(sales) as total_sales from orders group by region having total_sales >500000;

-- Q30. Find the top 5 products based on total sales across all their order lines.
select product_id, product_name, sum(sales) as total_sales from orders group by product_id,product_name order by total_sales desc limit 5;

-- Q31. Display the Order ID, Customer Name, Sales
-- and Returned status for each order.
select o.order_id,o.customer_name,o.sales,r.returned from orders o join returns r on o.order_id=r.order_id;

-- Q32. Display all orders along with their returned status,
-- including orders that have not been returned.
select * from orders o left join returns r on o.order_id=r.order_id;

-- Q33. Display only the orders that have not been returned.
select * from orders o left join returns r on o.order_id=r.order_id where r.returned is null;

-- Q34. Display the Order ID, Customer Name, Region and
-- Returned status for all returned orders from the West region.
select o.order_id,o.customer_name,o.region,r.returned from orders o join returns r on o.order_id=r.order_id where o.region='West';

-- Q35. Find the total sales generated by returned orders
-- in each product category.
select o.category,sum(o.sales) as total_sales from orders o join returns r on o.order_id=r.order_id
group by o.category;

-- Q36. Find the total number of returned orders in each region.
select o.region,count(distinct r.order_id) as count from orders o join returns r on o.order_id=r.order_id group by o.region;

-- Q37. Find the percentage of orders returned in each region.
select o.region,(count(distinct r.order_id)*100)/(count(distinct o.order_id)) as percentage from orders o left join returns r on o.order_id=r.order_id group by o.region;

-- Q38. Find the total sales and total profit of returned orders for each region.
select o.region,sum(o.sales) as total_sales, sum(o.profit) as total_profit from orders o join returns r on o.order_id=r.order_id group by o.region;

-- Q39. Find the top 5 customers who have the highest number of returned orders.
select o.customer_id,o.customer_name,count(distinct r.order_id) as count from orders o join returns r on o.order_id=r.order_id group by o.customer_id,o.customer_name order by count desc limit 5;

-- Q40. Find the total number of returned orders for each customer segment.
select o.segment,count(distinct r.order_id) as count from orders o join returns r on o.order_id=r.order_id group by o.segment;

-- Q41. Find the percentage of returned orders contributed by each customer segment out of all returned orders.
select o.segment,(count(distinct r.order_id)*100)/(select count(distinct order_id) from returns) as percentage from orders o join returns r on o.order_id=r.order_id group by o.segment;

-- Q42. Find the total sales generated under each regional manager.
select p.person,sum(o.sales) as total_sales from orders o join people p on o.region=p.region group by p.person;

-- Q43. Find the total profit generated under each regional manager and rank them from highest to lowest.
select p.person,sum(o.profit) as total_profit,rank() over(order by sum(o.profit) desc) as profit_rank from orders o join people p on o.region=p.region group by p.person;

-- Q44. Rank all product sub-categories based on their total sales, from highest to lowest.
select sub_category,sum(sales) as total_sales,rank() over(order by sum(sales) desc) as sales_rank from orders group by sub_category;

-- Q45. Find the top 3 customers based on their total profit. Display customer ID, customer name, total profit and rank.
SELECT *
FROM (
    select customer_id, customer_name, 
    sum(profit) as total_profit, dense_rank() over(order by sum(profit) desc) as profit_rank from orders group by customer_id, customer_name
) AS ranked_customers
WHERE profit_rank <=3 order by profit_rank;

-- Q46. Find the bottom 5 customers based on their total profit. Display customer ID, customer name, total profit and rank.
select * from (
select customer_id,customer_name,sum(profit) as total_profit, dense_rank() over(order by sum(profit) ) as profit_rank from orders 
group by customer_id,customer_name )
as temp where profit_rank <=5 order by profit_rank;

-- Q47. Find the top-selling product in each product category. Display category, product name, total sales and rank.
select * from(
select category, product_name, sum(sales) as total_sales, dense_rank() over(partition by category order by sum(sales) desc) as sales_rank
from orders group by category,product_name)
as temp where sales_rank=1 order by total_sales desc;

-- Q48. Find the top 3 products by total sales within each region. Display region, product name, total sales and rank.
select * from(
select region, product_name, sum(sales) as total_sales, dense_rank() over(partition by region order by sum(sales) desc) as sale_rank
from orders group by region, product_name ) 
as temp where sale_rank <=3 order by region;

-- Q49. Find the bottom 3 sub-categories based on total profit within each region.Display region, sub-category, total profit and rank.
select * from(
select region, sub_category, sum(profit) as total_profit, dense_rank() over(partition by region order by sum(profit) ) as profit_rank
from orders group by region, sub_category ) 
as temp where profit_rank <=3 order by region;

-- Q50. Find the customer with the highest total sales in each region.Display region, customer ID, customer name, total sales and rank.
select * from(
select region, customer_id,customer_name, sum(sales) as total_sales, dense_rank() over(partition by region order by sum(sales) desc ) as sales_rank
from orders group by region, customer_id,customer_name ) 
as temp where sales_rank =1 order by region;

-- Q51. Find the top 3 customers based on total profit within each customer segment. Display segment, customer ID, customer name, total profit and rank.
select * from(
select segment, customer_id,customer_name, sum(profit) as total_profit, dense_rank() over(partition by segment order by sum(profit) desc ) as profit_rank
from orders group by segment, customer_id,customer_name ) 
as temp where profit_rank <=3 order by segment;

-- Q52. Find the top 3 products based on total profit within each product category.Display category, product ID, product name, total profit and rank.
select * from
(select category, product_id, product_name , sum(profit) as total_profit, 
dense_rank() over(partition by category order by sum(profit) desc) as profit_rank from orders 
group by category, product_id, product_name )
as temp where profit_rank <=3 order by category;

-- Q53. Find the top 3 regions based on their average delivery days.Display region, average delivery days and rank.
select * from
(select region, avg(delivery_days) as avg_dd, dense_rank() over(order by avg(delivery_days) desc) as dd_rank from orders
group by region) as temp where dd_rank<=3 order by dd_rank;

-- Q54. Find the top 3 ship modes with the lowest average delivery days.
-- Display ship mode, average delivery days and rank.
select * from
(select ship_mode, avg(delivery_days) as avg_dd, dense_rank() over(order by avg(delivery_days) ) as dd_rank from orders
group by ship_mode) as temp where dd_rank<=3 order by dd_rank;

-- Q55. Find the top 3 states based on total sales within each region. Display region, state, total sales and rank.
select * from (
select region, state, sum(sales) as total_sales , dense_rank() over(partition by region order by sum(sales) desc) as sales_rank
from orders group by region, state ) as temp where sales_rank <=3 order by region;

-- Q56. Find the bottom 3 states based on total profit within each region. Display region, state, total profit and rank.
select * from(
select region, state, sum(profit) as total_profit, dense_rank() over(partition by region order by sum(profit)) as profit_rank
from orders group by region, state) as temp where profit_rank<=3 order by region;

-- Q57. Calculate the total sales revenue for each month of each year. Display year, month and total sales.
-- Arrange the results chronologically.
select year(order_date) as year,monthname(order_date) as month, sum(sales) as total_sales from orders group by year,month;

-- Q58. Calculate total profit for each year.
select year(order_date) as year, sum(profit) as total_profit from orders group by year;

-- Q59. Calculate the total sales for each quarter across all years.
select year(order_date) as year,quarter(order_date) as quarter, sum(sales) as total_sales from orders group by year, quarter;

-- Q60. Calculate the total profit for each month across all years.
select year(order_date) as year,monthname(order_date) as month, sum(profit) as total_profit from orders group by year,month;

-- Q61. Calculate the average sales for each year and month.
select year(order_date) as year, monthname(order_date) as month,avg(sales) as avg_sales from orders group by year,month;

-- Q62. Find the month with the highest total sales across all years.
select monthname(order_date) as month, sum(sales) as total_sales from orders group by month order by total_sales desc;

-- Q62A. Find the month with the highest total sales in each year.
select * from (
select year(order_date) as year,monthname(order_date) as month, sum(sales) as total_sales, dense_rank() over(partition by year(order_date) order by sum(sales)desc)
as rank_sales from orders group by year,month)
as temp where rank_sales =1 order by year ;