-- 1. В які місяці найбільше продажів?
SELECT COUNT(order_id) AS num_of_orders
	, DATE_TRUNC('month', order_purchase_timestamp) AS date
FROM orders
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY 1 DESC
LIMIT 10;
-- 1) найбільше продажів в листопаді 2017 - можливо black friday
-- 2) топ 3 місяці кінець 2017 - початок 2018 

-- 2. Які продавці мають найбільшу кількість замовлень?
SELECT i.seller_id
	, COUNT(DISTINCT order_id) AS num_of_orders
	, s.seller_city
FROM order_items i
INNER JOIN sellers s ON s.seller_id = i.seller_id
GROUP BY i.seller_id, s.seller_city
ORDER BY 2 DESC
LIMIT 10;
-- 1) найбільша к-сть замовлень  в продавців з міста sao paulo,
-- це найбільше місто Бразилії 
-- 2) найактивніший продавець має 1854 замовлень - майже вдвічі більше
-- продажів ніж топ десятий

-- 3. Які категорії продуктів найпопулярніші за кількістю замовлень і виручкою?
SELECT tr.product_category_name_english
	, COUNT(DISTINCT order_id) AS num_of_orders_by_category
FROM order_items i
INNER JOIN products p ON p.product_id = i.product_id
INNER JOIN category_translation tr ON tr.product_category_name = p.product_category_name
GROUP BY p.product_category_name, tr.product_category_name_english
ORDER BY 2 DESC;

SELECT tr.product_category_name_english
	, SUM(i.price) AS total_revenue
FROM order_items i
INNER JOIN products p ON p.product_id = i.product_id
INNER JOIN category_translation tr ON tr.product_category_name = p.product_category_name
GROUP BY tr.product_category_name_english
ORDER BY 2 DESC;
-- 1) товари для дому найчастіше купляють, але найбільша
-- виручка з товарів для краси та здоров'я

-- 4. Який відсоток скасованих замовлень по кожному продавцю?
WITH general_orders AS (
	SELECT it.seller_id
	, COUNT(it.order_id) AS num_of_orders_by_seller
FROM orders o
INNER JOIN order_items it ON o.order_id = it.order_id
GROUP BY it.seller_id
), 
canceled_orders as (
SELECT it.seller_id
	, COUNT(it.order_id) AS num_of_canceled_orders
FROM orders o
INNER JOIN order_items it ON o.order_id = it.order_id
WHERE o.order_status = 'canceled'
GROUP BY it.seller_id
)

SELECT g.seller_id
	, g.num_of_orders_by_seller
	, CASE WHEN num_of_canceled_orders is null
		THEN 0
		else c.num_of_canceled_orders
		END
	, ROUND((COALESCE(c.num_of_canceled_orders, 0)::numeric / g.num_of_orders_by_seller * 100.0), 2) AS percent_of_canceled_orders
FROM general_orders g
LEFT JOIN canceled_orders c ON g.seller_id = c.seller_id
ORDER BY percent_of_canceled_orders DESC;
-- 1) приблизно 1.3% продавців мають 100% скасованих замовлень, також 
-- кількість замовлень в них не перевищує 5, тому ці продавці не дуже
-- 2) майже 90% не мають скасованих замовлень
-- 3) лише 1% продавців мають велику кількість замовлень(500+) та 
-- мінімум скасованих менше 1%

-- 5) Топ 10 продавців з найнижчим середнім рейтингом (мінімум 10 відгуків)?
SELECT it.seller_id
	, COUNT(r.review_id) AS num_of_reviews
	, ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM order_reviews r
INNER JOIN order_items it ON it.order_id = r.order_id
GROUP BY it.seller_id
HAVING COUNT(r.review_id) > 10
ORDER BY 3 ASC
LIMIT 10;
-- 1) майже 64% продавів мають 4+ середній рейтинг, це свідчить,
-- що більшість продавців мають хороший товар
-- 2) продавці з найбільшою к-стю відгуків(800+) мають хороший
-- середній показник відгуків 3.8+/5, окрім 1 продавця 