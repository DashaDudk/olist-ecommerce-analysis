-- 1. перевірка к-сті рядків в кожній таблиці після імпорту даних
SELECT 
	'customers' as table_name
	, COUNT(*) as rows_num
FROM customers
UNION ALL
SELECT 
	'category_translation' as table_name
	, COUNT(*) as rows_num
FROM category_translation
UNION ALL
SELECT 
	'geolocation' as table_name
	, COUNT(*) as rows_num
FROM geolocation
UNION ALL
SELECT 
	'order_items' as table_name
	, COUNT(*) as rows_num
FROM order_items
UNION ALL
SELECT 
	'order_payments' as table_name
	, COUNT(*) as rows_num
FROM order_payments
UNION ALL
SELECT 
	'order_reviews' as table_name
	, COUNT(*) as rows_num
FROM order_reviews
UNION ALL
SELECT 
	'orders' as table_name
	, COUNT(*) as rows_num
FROM orders
UNION ALL
SELECT 
	'products' as table_name
	, COUNT(*) as rows_num
FROM products
UNION ALL
SELECT 
	'sellers' as table_name
	, COUNT(*) as rows_num
FROM sellers;

-- 2. перевірка к-сті дублікатів всіх таблиць по primary key
SELECT COUNT(order_id) - COUNT(DISTINCT order_id) AS num_dublicates_orders
FROM orders;
-- 0 дублікатів

SELECT COUNT(seller_id) - COUNT(DISTINCT seller_id) AS num_dublicates_sellers
FROM sellers;
-- 0 дублікатів

SELECT COUNT(product_id) - COUNT(DISTINCT product_id) AS num_dublicates_products
FROM products;
-- 0 дублікатів

SELECT COUNT(review_id) - COUNT(DISTINCT review_id) AS num_dublicates_reviews
FROM order_reviews;
-- 814 дублікатів
SELECT review_id, order_id
FROM order_reviews
GROUP BY 1, 2
HAVING COUNT (review_id) > 1;
-- пара review_id i order_id є унікальна, тому видаляти нічого не потрібно

SELECT COUNT(order_id) - COUNT(DISTINCT order_id) AS num_duplicates_payments
FROM order_payments;
-- 4446 дублікатів
SELECT order_id, payment_sequential
FROM order_payments
GROUP BY 1, 2
HAVING COUNT(order_id) > 1;
-- пара  order_id, payment_sequential є унікальна

SELECT COUNT(order_id) - COUNT(DISTINCT order_id)
FROM order_items;
-- 13984 дублікатів
SELECT order_id, order_item_id
FROM order_items
GROUP BY 1, 2
HAVING COUNT(order_id) > 1;
-- пара  order_id, order_item_id є унікальна

SELECT COUNT(customer_id) - COUNT(DISTINCT customer_id)
FROM customers;
-- 0 дублікатів

SELECT COUNT(product_category_name) - COUNT(DISTINCT product_category_name)
FROM category_translation;
-- 0 дублікатів

-- перевірка на NULL колонок необхідних для відповіді на питання
-- питання 1. в які місяці найбільше продажів?
SELECT *
FROM orders
WHERE order_id  IS NULL
		OR order_purchase_timestamp IS NULL;

-- питання 2. які продавці мають найбільшу к-сть замовлень?
SELECT *
FROM order_items
WHERE order_id IS NULL OR seller_id IS NULL;

-- питання 3. Які категорії продуктів найпопулярніші за кількістю замовлень і виручкою?
SELECT *
FROM category_translation
WHERE product_category_name IS NULL OR product_category_name_english IS NULL;

SELECT *
FROM order_items
WHERE product_id IS NULL OR price IS NULL;

SELECT *
FROM products
WHERE product_id IS NULL OR product_category_name IS NULL;
-- є 610 продуктів в яких немає категорії, це ~1,9% - не враховуються в аналізі, бо малий відсоток
-- так як ця к-сть продуктів не буде врахована, то загальна виручка буде занижена по категоріях
-- також ці продукти не будуть враховані в кількість замовлень по категоріях

-- питання 4. Який відсоток скасованих замовлень по кожному продавцю?
SELECT *
FROM orders
WHERE order_id IS NULL OR order_status IS NULL;

SELECT *
FROM order_items
WHERE order_id IS NULL OR seller_id IS NULL;

-- питання 5. Топ 10 продавців з найнижчим середнім рейтингом (мінімум 10 відгуків)?
SELECT *
FROM sellers
WHERE seller_id IS NULL;

-- order_id and seller_id на попередньому кроці перевірялось 
SELECT *
FROM order_reviews
WHERE order_id IS NULL OR review_score IS NULL;

-- 3. перевірка діапазону дат чи відповідає умові датасету 2016-2018
SELECT MIN(order_purchase_timestamp)
	, MAX(order_purchase_timestamp)
FROM orders;

-- 4. дослідження унікальних статусів для замовлень
SELECT DISTINCT order_status
FROM orders;