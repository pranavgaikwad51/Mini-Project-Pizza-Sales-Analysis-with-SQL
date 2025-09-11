#---project Analysis Pizza Database

create database pizza;

use pizza;

show tables;

#1. Retrieve the total number of orders placed. 
#Objective: Understand the total volume of orders 


select count(order_id) from orders;

/*2. Calculate the total revenue generated from pizza sales. 
Objective: Calculate the total revenue generated from all pizza orders.*/

select round(sum(order_details.quantity * pizzas.price),2) 
from order_details join pizzas on order_details.pizza_id = pizzas.pizza_id;



/*3. Identify the highest-priced pizza. 
Objective: Find out which pizza is the most expensive. */

select * from pizzas;

select * from pizza_types;

select pizza_types.name,pizzas.price
from pizza_types 
join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id
order by pizzas.price desc 
limit 1;

/*4. Identify the most common pizza size ordered. 
Objective: Determine which pizza size (e.g., small, medium, large) is ordered the most.*/

select * from pizzas 
join order_details 
on pizzas.pizza_id = order_details.pizza_id ;

select size,count(order_details.pizza_id) "total_orders"from pizzas join order_details on pizzas.pizza_id = order_details.pizza_id 
group by size order by total_orders desc 
limit 1;

/*5. List the top 5 most ordered pizza types along with their quantities. 
Objective: Find out which pizza types are most frequently ordered.*/

select pizza_id,count(order_id) as "most_pizza_ordered" 
from order_details group by pizza_id 
order by most_pizza_ordered desc limit 5;


# ------------ INTERMEDIATE QUESTIONS -----------------

/*1. Join the necessary tables to find the total quantity of each pizza category ordered. 
Objective: Explore the relationship between pizza categories and quantities ordered.*/


SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS total_quantity
FROM order_details
JOIN pizzas 
    ON order_details.pizza_id = pizzas.pizza_id
JOIN pizza_types 
    ON pizzas.pizza_type_id = pizza_types.pizza_type_id
GROUP BY pizza_types.category
ORDER BY total_quantity DESC;

/*2. Determine the distribution of orders by hour of the day. 
Objective: Analyze how orders are distributed across different times of day. */
select *
from orders join order_details on orders.order_id = order_details.order_id
where hour(time);

select hour(orders.time) as order_hour,
count(orders.order_id) as total_orders
from orders 
join order_details 
	on orders.order_id = order_details.order_id
group by order_hour
order by order_hour;

/* 
3. Join relevant tables to find the category-wise distribution of pizzas. 
Objective: Find out how pizzas from different categories are ordered. */

SELECT 
    pizza_types.category,
    count(order_details.order_id) AS total_order
FROM order_details
JOIN pizzas 
    ON order_details.pizza_id = pizzas.pizza_id
JOIN pizza_types 
    ON pizzas.pizza_type_id = pizza_types.pizza_type_id
GROUP BY pizza_types.category
ORDER BY total_order DESC;

/* 
4. Group the orders by date and calculate the average number of pizzas ordered per 
day. 
Objective: Analyze daily order trends and average quantities.
*/

select day(orders.date) as date_information,
sum(order_details.quantity) as total_quantity_per_day
from orders 
join order_details 
	on orders.order_id = order_details.order_id
group by date_information
order by date_information;

/* 5. Determine the top 3 most ordered pizza types based on revenue. 
Objective: Identify the pizza types that generated the most revenue. */

select pizza_types.name as pizza_type ,
sum(order_details.quantity * pizzas.price) as revune
from order_details
	join pizzas 
on pizzas.pizza_id = order_details.pizza_id
join pizza_types
on pizzas.pizza_type_id = pizza_types.pizza_type_id
group by pizza_types.name
order by revune desc 
limit 3;


#------- ADVANCED QUESTIONS ------------

/* 1. Calculate the percentage contribution of each pizza type to total revenue. 
Objective: Understand each pizza's contribution to overall sales. */

SELECT 
    p.pizza_type_id,
    SUM(od.quantity * p.price) AS revenue,
    ROUND(SUM(od.quantity * p.price) * 100.0 / 
          SUM(SUM(od.quantity * p.price)) OVER(), 2) AS revenue_pct
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY p.pizza_type_id
ORDER BY revenue_pct DESC;

/* 2. Analyze the cumulative revenue generated over time. 
Objective: Track how revenue accumulates over time. */

select 
    orders.date as date_list,
    sum(pizzas.price * order_details.quantity) as daily_revenue,
    sum(sum(pizzas.price * order_details.quantity)) 
	over (order by orders.date) as cumulative_revenue
from order_details
join pizzas
    on pizzas.pizza_id = order_details.pizza_id
join orders
    on orders.order_id = order_details.order_id
group by orders.date
order by orders.date asc;

/*3. Determine the top 3 most ordered pizza types based on revenue for each pizza 
category. 
Objective: Find the highest-grossing pizzas within each category. */

SELECT category, pizza_name, revenue
FROM (
    SELECT 
        pt.category,
        pt.name AS pizza_name,
        SUM(od.quantity * p.price) AS revenue,
        RANK() OVER (PARTITION BY pt.category ORDER BY SUM(od.quantity * p.price) DESC) AS rnk
    FROM order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
) ranked
WHERE rnk <= 3
ORDER BY category, revenue DESC;


#------------ PROJECT COMPLETED-----------------#
