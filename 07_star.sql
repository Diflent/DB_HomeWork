-- Звезда: одна строка факта на оплаченную позицию заказа.
BEGIN;
CREATE SCHEMA mart;
SET LOCAL search_path = mart;
CREATE TABLE dim_day (
 day_id date PRIMARY KEY, year_no int NOT NULL, month_no int NOT NULL CHECK(month_no BETWEEN 1 AND 12)
);
CREATE TABLE dim_customer (
 customer_id int PRIMARY KEY, full_name text NOT NULL
);
CREATE TABLE dim_game (
 game_id int PRIMARY KEY, title text NOT NULL, category text NOT NULL, publisher text NOT NULL
);
CREATE TABLE fact_sales (
 order_id int NOT NULL, game_id int REFERENCES dim_game,
 day_id date NOT NULL REFERENCES dim_day,
 customer_id int NOT NULL REFERENCES dim_customer,
 qty int NOT NULL CHECK(qty>0), revenue numeric(12,2) NOT NULL CHECK(revenue>0),
 PRIMARY KEY(order_id,game_id)
);
INSERT INTO dim_day
SELECT d::date, extract(year FROM d),extract(month FROM d)
FROM generate_series((SELECT min(paid_on)::timestamp FROM shop.payments),
 (SELECT max(paid_on)::timestamp FROM shop.payments),interval '1 day') d;
INSERT INTO dim_customer SELECT customer_id,full_name FROM shop.customers;
INSERT INTO dim_game
SELECT game_id,title,c.name,p.name FROM shop.games
JOIN shop.categories c USING(category_id) JOIN shop.publishers p USING(publisher_id);
INSERT INTO fact_sales
SELECT order_id,game_id,paid_on,customer_id,qty,qty*unit_price
FROM shop.items JOIN shop.orders USING(order_id) JOIN shop.payments USING(order_id);
-- Сверка обеих выборок, включая кратность строк.
DO $$
BEGIN
 IF EXISTS (
 WITH src AS (
 SELECT order_id,game_id,paid_on,customer_id,qty,qty*unit_price
 FROM shop.items JOIN shop.orders USING(order_id) JOIN shop.payments USING(order_id)
 )
 (TABLE src EXCEPT ALL TABLE fact_sales) UNION ALL
 (TABLE fact_sales EXCEPT ALL TABLE src)
 ) THEN RAISE EXCEPTION 'Sales mismatch'; END IF;
END $$;
COMMIT;
SELECT count(*) AS lines,sum(revenue) AS total FROM mart.fact_sales;
SELECT year_no,month_no,category,sum(revenue) AS revenue
FROM mart.fact_sales JOIN mart.dim_game USING(game_id) JOIN mart.dim_day USING(day_id)
GROUP BY year_no,month_no,category ORDER BY 1,2,3;
