-- Optional reconstruction. Run in psql from the Olist CSV directory in a fresh database.
\set ON_ERROR_STOP on
BEGIN;
CREATE SCHEMA olist_raw;
SET LOCAL search_path = olist_raw,public;
CREATE TABLE customers(id text, uid text, zip text, city text, state text);
CREATE TABLE sellers(id text, zip text, city text, state text);
CREATE TABLE orders(id text, customer text, status text, purchased timestamp, approved timestamp, carrier timestamp, delivered timestamp, estimated timestamp);
CREATE TABLE items(oid text, seq int, product text, seller text, deadline timestamp, price numeric, freight numeric);
CREATE TABLE products(id text, cat text, n int, d int, photos int, weight numeric, len numeric, height numeric, width numeric);
CREATE TABLE categories(cat text, english text);
CREATE TABLE payments(oid text, seq int, method text, installments int, amount numeric);
CREATE TABLE reviews(id text, oid text, score int, title text, message text, created timestamp, answered timestamp);
\copy customers FROM 'olist_customers_dataset.csv' CSV HEADER ENCODING 'UTF8'
\copy sellers FROM 'olist_sellers_dataset.csv' CSV HEADER ENCODING 'UTF8'
\copy orders FROM 'olist_orders_dataset.csv' CSV HEADER ENCODING 'UTF8'
\copy items FROM 'olist_order_items_dataset.csv' CSV HEADER ENCODING 'UTF8'
\copy products FROM 'olist_products_dataset.csv' CSV HEADER ENCODING 'UTF8'
\copy categories FROM 'product_category_name_translation.csv' CSV HEADER ENCODING 'UTF8'
\copy payments FROM 'olist_order_payments_dataset.csv' CSV HEADER ENCODING 'UTF8'
\copy reviews FROM 'olist_order_reviews_dataset.csv' CSV HEADER ENCODING 'UTF8'
CREATE TABLE public.bi_fact_sales AS
WITH pay AS (
 SELECT DISTINCT ON (oid) oid,method,installments,sum(amount) OVER(PARTITION BY oid) AS total
 FROM payments ORDER BY oid, amount DESC NULLS LAST,seq
), rev AS (
 SELECT DISTINCT ON (oid) oid,score FROM reviews ORDER BY oid,answered DESC NULLS LAST,created DESC,id
)
SELECT i.oid AS order_id,i.seq AS order_item_id,i.product AS product_id,i.seller AS seller_id,
 i.deadline AS shipping_limit_date,i.price,i.freight AS freight_value,
 c.id AS customer_id,c.uid AS customer_unique_id,o.status AS order_status,
 o.purchased::date AS purchase_date,date_trunc('month',o.purchased)::date AS purchase_month,
 o.delivered::date AS delivered_date,o.estimated::date AS estimated_date,
 o.delivered::date-o.purchased::date AS delivery_days,(o.delivered::date>o.estimated::date)::int AS is_late,
 c.city AS customer_city,c.state AS customer_state,
 replace(coalesce(t.english,p.cat,'Unknown'),'_',' ') AS category,r.score AS review_score,
 a.method AS payment_type,a.installments AS payment_installments,
 a.total/count(*) OVER(PARTITION BY i.oid) AS payment_value,
 s.city AS seller_city,s.state AS seller_state,NULL::bigint AS "Sellers"
FROM items i JOIN orders o ON o.id=i.oid JOIN customers c ON c.id=o.customer
LEFT JOIN sellers s ON s.id=i.seller LEFT JOIN products p ON p.id=i.product
LEFT JOIN categories t ON t.cat=p.cat LEFT JOIN pay a ON a.oid=i.oid LEFT JOIN rev r ON r.oid=i.oid;
ALTER TABLE public.bi_fact_sales ADD PRIMARY KEY(order_id,order_item_id);
COMMIT;
