EXPLAIN (ANALYZE, BUFFERS)
-- Топ-5 игр по выручке от оплат за 31 декабря 2025 г.
WITH sales AS (
 SELECT i.game_id, SUM(i.qty) AS units, SUM(i.qty*i.unit_price) AS revenue
 FROM shop.payments p JOIN shop.items i USING(order_id)
 WHERE p.paid_on = DATE '2025-12-31'
 GROUP BY i.game_id
)
SELECT g.game_id, g.title, s.units, s.revenue
FROM sales s JOIN shop.games g USING(game_id)
ORDER BY s.revenue DESC, g.game_id
LIMIT 5;

CREATE INDEX payments_day_idx ON shop.payments(paid_on);
EXPLAIN (ANALYZE, BUFFERS)
-- Топ-5 игр по выручке от оплат за 31 декабря 2025 г.
WITH sales AS (
 SELECT i.game_id, SUM(i.qty) AS units, SUM(i.qty*i.unit_price) AS revenue
 FROM shop.payments p JOIN shop.items i USING(order_id)
 WHERE p.paid_on = DATE '2025-12-31'
 GROUP BY i.game_id
)
SELECT g.game_id, g.title, s.units, s.revenue
FROM sales s JOIN shop.games g USING(game_id)
ORDER BY s.revenue DESC, g.game_id
LIMIT 5;


