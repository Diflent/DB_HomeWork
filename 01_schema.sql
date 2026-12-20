BEGIN;
CREATE SCHEMA shop;
SET LOCAL search_path = shop;
CREATE TABLE customers (
 customer_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 full_name text NOT NULL CHECK (btrim(full_name) <> ''),
 email text UNIQUE NOT NULL CHECK (email = lower(email) AND email LIKE '_%@_%._%')
);
CREATE TABLE publishers (
 publisher_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 name text NOT NULL UNIQUE CHECK (btrim(name) <> '')
);
CREATE TABLE categories (
 category_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 name text NOT NULL UNIQUE CHECK (btrim(name) <> '')
);
CREATE TABLE games (
 game_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 title text NOT NULL CHECK (btrim(title) <> ''),
 category_id int NOT NULL REFERENCES categories,
 publisher_id int NOT NULL REFERENCES publishers,
 list_price numeric(10,2) NOT NULL CHECK (list_price > 0 AND list_price <> 'NaN'),
 UNIQUE (publisher_id,title)
);
CREATE TABLE orders (
 order_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 customer_id int NOT NULL REFERENCES customers,
 ordered_on date NOT NULL
);
CREATE TABLE items (
 order_id int REFERENCES orders,
 game_id int REFERENCES games,
 qty int NOT NULL CHECK (qty BETWEEN 1 AND 100),
 unit_price numeric(10,2) NOT NULL CHECK (unit_price > 0 AND unit_price <> 'NaN'),
 PRIMARY KEY(order_id,game_id)
);
-- Только завершённые оплаты целого заказа. Возвраты в модель не входят.
CREATE TABLE payments (
 order_id int PRIMARY KEY REFERENCES orders,
 paid_on date NOT NULL,
 receipt text UNIQUE NOT NULL CHECK (btrim(receipt) <> '')
);
COMMIT;
