
SELECT gender, SUM(purchase_amount) as revenue
from customer
group by gender


--customer used a discount but still spent more than avg purchase amt
select customer_id, purchase_amount
from customer
where discount_applied = 'Yes' and purchase_amount >=(select AVG(purchase_amount) from customer)

--top 5 product with highest review rating
select item_purchased, ROUND(AVG(review_rating::numeric),2) as "Average Product Rating"
from customer
group by item_purchased
order by avg(review_rating) desc
limit 5;

--compare avg pruchase amt between std and express shipping
select shipping_type,
ROUND (avg(purchase_amount),2)
from customer
where shipping_type in ('Standard','Express')
group by shipping_type

--do subscribed customers spend more? compare avg spend and total revenue
select subscription_status,
COUNT(customer_id) as total_customers,
ROUND(AVG(purchase_amount),2) as avg_spend,
ROUND(SUM(purchase_amount),2) as total_revenue
from customer
group by subscription_status
order by total_revenue, avg_spend desc;

--highest percent of pruchase with discount applied
select item_purchased,
ROUND(100 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)/COUNT(*),2) as discount_rate
from customer
group by item_purchased
order by discount_rate desc
limit 5;

--segment customers into new, returning and loyal based on their total no of previous purchases and show the count of each segment
with customer_type as(
select customer_id, previous_purchases,
CASE 
	WHEN CAST(previous_purchases AS INTEGER) = 1 THEN 'New'
	WHEN CAST(previous_purchases AS INTEGER) BETWEEN 2 AND 10 THEN 'Returning'
	ELSE 'Loyal'
	END AS customer_segment
from customer
)

select customer_segment, count(*) as "Number of Customers"
from customer_type
group by customer_segment

--top 3 most purchased products within each category
with item_counts as (
select category,
item_purchased,
COUNT(customer_id) as total_orders,
ROW_NUMBER() over (partition by category order by count(customer_id) desc) as item_rank
from customer
group by category, item_purchased
)
select item_rank, category, item_purchased, total_orders
from item_counts
where item_rank <=3;

--are customers repeat buyers also likely to subscribe
-- Are customers who are repeat buyers also likely to subscribe?

SELECT
    subscription_status,
    COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases ~ '^[0-9]+$'
  AND CAST(previous_purchases AS INTEGER) > 5
GROUP BY subscription_status;  

-- revenue contri of each age group
select age_group,
sum(purchase_amount) as total_revenue
from customer
group by age_group
order by total_revenue desc;