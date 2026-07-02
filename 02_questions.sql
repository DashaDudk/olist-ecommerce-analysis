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