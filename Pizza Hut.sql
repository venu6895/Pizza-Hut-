create database pizzahut;

use  pizzahut;

create table orders (
order_id int not null,
order_date date not null,
order_time time not null,
primary key(order_id) );

-- Total number of orders
SELECT COUNT(order_id) AS total_orders
FROM orders;

-- Total revenue
SELECT SUM(p.price * od.quantity) AS total_revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id;

-- Highest priced pizza
SELECT pt.name, p.price
FROM pizzas p
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
ORDER BY price DESC
LIMIT 1;

-- Most common pizza size ordered
SELECT p.size, COUNT(*) AS total_orders
FROM pizzas p
JOIN order_details od ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY total_orders DESC;

-- Top 5 most ordered pizzas
SELECT pt.name, SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_quantity DESC
LIMIT 5;

-- Total quantity by category
SELECT pt.category, SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category;

-- Orders by hour
SELECT HOUR(time) AS order_hour, COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_hour
ORDER BY order_hour;

-- Category distribution
SELECT category, COUNT(name) AS pizza_count
FROM pizza_types
GROUP BY category;

-- Average pizzas ordered per day
SELECT AVG(total_pizzas) AS avg_pizzas_per_day
FROM (
SELECT o.date, SUM(od.quantity) AS total_pizzas
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
GROUP BY o.date
) AS daily_orders;

-- Top 3 pizzas by revenue
SELECT pt.name,
SUM(p.price * od.quantity) AS revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 3;

-- Percentage revenue contribution
SELECT pt.name,
SUM(p.price * od.quantity) AS revenue,
SUM(p.price * od.quantity) /
(SELECT SUM(p2.price * od2.quantity)
 FROM order_details od2
 JOIN pizzas p2 ON od2.pizza_id = p2.pizza_id) * 100
 AS revenue_percentage
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY revenue DESC;

-- Cumulative revenue over time
SELECT o.date,
SUM(p.price * od.quantity) AS daily_revenue,
SUM(SUM(p.price * od.quantity)) OVER (ORDER BY o.date) AS cumulative_revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY o.date
ORDER BY o.date;

-- Top 3 pizzas by revenue in each category
SELECT category, name, revenue
FROM (
SELECT pt.category,
pt.name,
SUM(p.price * od.quantity) AS revenue,
RANK() OVER(PARTITION BY pt.category ORDER BY SUM(p.price * od.quantity) DESC) AS rank_num
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category, pt.name
) ranked
WHERE rank_num <= 3;