-- Последние 30 заказов, включая ещё не оплаченные.
SELECT o.order_id, o.ordered_on, c.full_name, SUM(i.qty*i.unit_price) AS total,
       CASE WHEN p.order_id IS NULL THEN 'Ожидает оплаты' ELSE 'Оплачен' END AS status,
       p.paid_on
FROM shop.orders o
INNER JOIN shop.customers c USING(customer_id)
INNER JOIN shop.items i USING(order_id)
LEFT JOIN shop.payments p USING(order_id)
GROUP BY o.order_id,c.full_name,p.order_id
ORDER BY o.ordered_on DESC,o.order_id DESC LIMIT 30;
