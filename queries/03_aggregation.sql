-- =====================================================================
-- 03_aggregation.sql | Агрегаттау, GROUP BY, HAVING
-- COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
-- =====================================================================
USE warehouse_db;

-- ---------- 1. Агрегаттық функциялар ----------

-- A1 [COUNT]: Белсенді тауарлар саны
SELECT COUNT(*) AS active_products FROM products WHERE is_active = 1;

-- A2 [SUM]: Барлық қоймалардағы жалпы қалдық және резервтегі көлем
SELECT SUM(quantity) AS total_units, SUM(reserved_quantity) AS reserved_units FROM warehouse_stock;

-- A3 [AVG]: Тауардың орташа сатып алу және сату бағасы
SELECT ROUND(AVG(purchase_price), 2) AS avg_purchase_price, ROUND(AVG(sale_price), 2) AS avg_sale_price FROM products;

-- A4 [MIN, MAX]: Ең арзан және ең қымбат тауар бағасы
SELECT MIN(sale_price) AS min_sale_price, MAX(sale_price) AS max_sale_price FROM products;

-- A5 [SUM + COUNT]: Қабылданған сатып алу тапсырыстарының жалпы сомасы және орташа тапсырыс құны
SELECT COUNT(*) AS received_orders, SUM(total_amount) AS total_spend, ROUND(AVG(total_amount), 2) AS avg_order_value
FROM purchase_orders
WHERE status = 'Received';

-- ---------- 2. GROUP BY ----------

-- G1: Категория бойынша тауар саны және орташа сату бағасы
SELECT c.category_name, COUNT(p.product_id) AS product_count, ROUND(AVG(p.sale_price), 2) AS avg_sale_price
FROM categories c
INNER JOIN products p ON p.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY product_count DESC, c.category_name;

-- G2: Қойма бойынша жалпы қалдық (дана) және тауар позициялары
SELECT warehouse_id, COUNT(*) AS sku_positions, SUM(quantity) AS total_units
FROM warehouse_stock
GROUP BY warehouse_id
ORDER BY total_units DESC;

-- G3: Жеткізуші бойынша сатып алу сомасы (бас тартылғандардан басқа)
SELECT supplier_id, COUNT(*) AS orders_count, SUM(total_amount) AS total_amount
FROM purchase_orders
WHERE status <> 'Cancelled'
GROUP BY supplier_id
ORDER BY total_amount DESC
LIMIT 10;

-- G4: Айлар бойынша қабылдау актілерінің саны
SELECT DATE_FORMAT(receipt_date, '%Y-%m') AS month, COUNT(*) AS receipts_count
FROM goods_receipts
GROUP BY DATE_FORMAT(receipt_date, '%Y-%m')
ORDER BY month;

-- G5: Қозғалыс түрі бойынша операция саны және жалпы көлем
SELECT movement_type, COUNT(*) AS operations, SUM(quantity) AS total_quantity
FROM stock_movements
GROUP BY movement_type
ORDER BY total_quantity DESC;

-- G6: Қойма мен лауазым бойынша қызметкер саны және орташа жалақы
SELECT warehouse_id, position, COUNT(*) AS employees_count, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
GROUP BY warehouse_id, position
ORDER BY warehouse_id, avg_salary DESC
LIMIT 20;

-- ---------- 3. HAVING (WHERE + HAVING бірге) ----------

-- H1: Кемінде 15 тапсырысы қабылданған жеткізушілер
SELECT supplier_id, COUNT(*) AS received_orders, SUM(total_amount) AS total_amount
FROM purchase_orders
WHERE status = 'Received'
GROUP BY supplier_id
HAVING COUNT(*) >= 15
ORDER BY received_orders DESC;

-- H2: Белсенді тауарлардың орташа сату бағасы 20 000 KZT-ден жоғары категориялар
SELECT category_id, COUNT(*) AS products, ROUND(AVG(sale_price), 2) AS avg_sale_price
FROM products
WHERE is_active = 1
GROUP BY category_id
HAVING AVG(sale_price) > 20000
ORDER BY avg_sale_price DESC;

-- H3: Жалпы қалдығы 20 000 данадан асатын қоймалар
SELECT warehouse_id, SUM(quantity) AS total_units
FROM warehouse_stock
WHERE quantity > 0
GROUP BY warehouse_id
HAVING SUM(quantity) > 20000
ORDER BY total_units DESC;

-- H4: Жөнелтілген (OUT) жалпы көлемі 250 данадан асатын тауарлар
SELECT product_id, COUNT(*) AS shipments, SUM(quantity) AS shipped_units
FROM stock_movements
WHERE movement_type = 'OUT'
GROUP BY product_id
HAVING SUM(quantity) > 250
ORDER BY shipped_units DESC
LIMIT 15;

-- H5: Аяқталған ауыстырулар бойынша 6 реттен жиі қайталанатын қоймалар жұбы (бағыт)
SELECT from_warehouse_id, to_warehouse_id, COUNT(*) AS transfers_count
FROM stock_transfers
WHERE status = 'Completed'
GROUP BY from_warehouse_id, to_warehouse_id
HAVING COUNT(*) >= 6
ORDER BY transfers_count DESC;

-- H6: Орташа жалақысы 400 000 KZT-ден жоғары лауазымдар (белсенді қызметкерлер бойынша)
SELECT position, COUNT(*) AS employees_count, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
WHERE status = 'Active'
GROUP BY position
HAVING AVG(salary) > 400000
ORDER BY avg_salary DESC;

-- ---------- WHERE мен HAVING айырмашылығы (қорғауға арналған демо) ----------
-- WHERE: топтау АЛДЫНДА жеке жолдарды сүзеді (агрегат функцияны қолдана алмайды).
-- HAVING: топтау КЕЙІН дайын топтарды сүзеді (агрегат функцияны қолдана алады).

-- D1: Тек WHERE – 'OUT' жолдары ғана санауға түседі
SELECT warehouse_id, COUNT(*) AS out_operations
FROM stock_movements
WHERE movement_type = 'OUT'
GROUP BY warehouse_id
ORDER BY warehouse_id;

-- D2: WHERE + HAVING – 'OUT' жолдарынан кейін, операция саны 100-ден асатын қоймалар ғана қалады
SELECT warehouse_id, COUNT(*) AS out_operations
FROM stock_movements
WHERE movement_type = 'OUT'
GROUP BY warehouse_id
HAVING COUNT(*) > 100
ORDER BY out_operations DESC;
