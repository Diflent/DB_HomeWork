-- Место игры в категории и накопленная выручка лидеров.
WITH totals AS (
 SELECT game_id, SUM(qty*unit_price) AS revenue
 FROM shop.items JOIN shop.payments USING(order_id)
 GROUP BY game_id
)
SELECT c.name, g.title, t.revenue,
 RANK() OVER (PARTITION BY category_id ORDER BY revenue DESC) AS place,
 SUM(revenue) OVER (PARTITION BY category_id ORDER BY revenue DESC, game_id
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM totals t JOIN shop.games g USING(game_id)
JOIN shop.categories c USING(category_id)
ORDER BY category_id, revenue DESC, game_id;
