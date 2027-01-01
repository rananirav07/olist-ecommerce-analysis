-- Compare with the unfiltered report. All queries are read-only.
SELECT count(*) AS rows, count(DISTINCT (order_id,order_item_id)) AS items,
 count(DISTINCT order_id) AS orders, count(DISTINCT customer_unique_id) AS customers,
 sum(price) AS gmv, sum(price)/nullif(count(DISTINCT order_id),0) AS aov,
 count(DISTINCT seller_state) AS seller_states,
 min(purchase_date), max(purchase_date)
FROM public.bi_fact_sales;

-- Expect no duplicate item keys.
SELECT order_id, order_item_id, count(*) AS copies
FROM public.bi_fact_sales GROUP BY 1,2 HAVING count(*)>1 LIMIT 25;

-- Investigate before treating reviews and payments as one per order.
SELECT order_id FROM public.bi_fact_sales GROUP BY 1
HAVING count(DISTINCT review_score)>1 OR count(DISTINCT payment_type)>1 LIMIT 25;

SELECT count(DISTINCT order_id) AS delivered,
 count(DISTINCT order_id) FILTER (WHERE is_late=1) AS late,
 count(DISTINCT order_id) FILTER (WHERE is_late IS NULL) AS unknown
FROM public.bi_fact_sales WHERE order_status='delivered';

WITH rated AS (
 SELECT order_id, max(review_score) AS score, max(is_late) AS late
 FROM public.bi_fact_sales WHERE order_status='delivered' AND review_score IS NOT NULL
 GROUP BY order_id HAVING count(DISTINCT review_score)=1
)
SELECT late, count(*) AS reviewed, round(avg(score),2) AS avg_score,
 round(100.0*avg((score>=4)::int),2) AS positive_pct
FROM rated GROUP BY late;
