BEGIN;
SET LOCAL search_path = shop;
INSERT INTO customers(full_name,email)
SELECT 'Покупатель '||i, 'buyer'||i||'@example.org' FROM generate_series(1,5000) i;
INSERT INTO categories(name) VALUES ('Стратегии'),('Семейные'),('Карточные'),('Детективы');
INSERT INTO publishers(name) VALUES ('Маяк'),('Кубик'),('Полюс');
INSERT INTO games(title,category_id,publisher_id,list_price)
SELECT 'Игра '||i, 1+i%4, 1+i%3, 500+i*15 FROM generate_series(1,200) i;
INSERT INTO orders(customer_id,ordered_on)
SELECT 1+(i*37+i/5000)%5000, date '2025-01-01'+(i%365)
FROM generate_series(1,100000) i;
INSERT INTO items
SELECT o.order_id,g.game_id,1+(o.order_id+j)%3,g.list_price
FROM orders o CROSS JOIN generate_series(0,2) j
JOIN games g ON true
WHERE g.game_id=1+(o.order_id*17+j*43+o.order_id/200)%200;
INSERT INTO payments
SELECT order_id,ordered_on+order_id%3,'BG-'||order_id FROM orders WHERE order_id%5<>0;
COMMIT;
ANALYZE shop.orders;
ANALYZE shop.items;
ANALYZE shop.payments;
ANALYZE shop.games;
ANALYZE shop.customers;
