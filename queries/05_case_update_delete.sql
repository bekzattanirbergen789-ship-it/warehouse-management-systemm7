-- =====================================================================
-- 05_case_update_delete.sql | CASE, UPDATE, DELETE, ALTER TABLE, DROP TABLE
-- =====================================================================
USE warehouse_db;
SET SQL_SAFE_UPDATES = 0;   -- MySQL Workbench-те WHERE-сіз емес UPDATE/DELETE блокын өшіру

-- ---------- 1. CASE WHEN ----------

-- C1 [Статус]: Әр қойма-тауар жолының қалдық статусы
SELECT ws.warehouse_id, p.product_name, ws.quantity, p.min_stock_level,
       CASE
         WHEN ws.quantity = 0 THEN 'Out of stock'
         WHEN ws.quantity < p.min_stock_level THEN 'Critical'
         WHEN ws.quantity < p.min_stock_level * 2 THEN 'Low'
         WHEN ws.quantity > p.min_stock_level * 10 THEN 'Overstock'
         ELSE 'Normal'
       END AS stock_status
FROM warehouse_stock ws
INNER JOIN products p ON p.product_id = ws.product_id
ORDER BY ws.quantity ASC
LIMIT 15;

-- C2 [Сегменттеу]: Қалдық статусы бойынша жолдар саны
SELECT stock_status, COUNT(*) AS positions
FROM (
  SELECT CASE
           WHEN ws.quantity = 0 THEN 'Out of stock'
           WHEN ws.quantity < p.min_stock_level THEN 'Critical'
           WHEN ws.quantity < p.min_stock_level * 2 THEN 'Low'
           WHEN ws.quantity > p.min_stock_level * 10 THEN 'Overstock'
           ELSE 'Normal'
         END AS stock_status
  FROM warehouse_stock ws
  INNER JOIN products p ON p.product_id = ws.product_id
) t
GROUP BY stock_status
ORDER BY positions DESC;

-- C3 [Сегменттеу]: Жеткізушілер деңгейі рейтинг бойынша
SELECT company_name, rating,
       CASE
         WHEN rating >= 4.5 THEN 'Platinum'
         WHEN rating >= 4.0 THEN 'Gold'
         WHEN rating >= 3.0 THEN 'Silver'
         ELSE 'Risk'
       END AS supplier_tier
FROM suppliers
ORDER BY rating DESC;

-- C4 [ABC-талдау]: Тауарлар қордағы құны бойынша (қалдық * сатып алу бағасы) A / B / C тобына бөлінеді
SELECT p.product_name, SUM(ws.quantity * p.purchase_price) AS stock_value,
       CASE
         WHEN SUM(ws.quantity * p.purchase_price) >= 50000000 THEN 'A'
         WHEN SUM(ws.quantity * p.purchase_price) >= 15000000 THEN 'B'
         ELSE 'C'
       END AS abc_class
FROM warehouse_stock ws
INNER JOIN products p ON p.product_id = ws.product_id
GROUP BY p.product_id, p.product_name
ORDER BY stock_value DESC
LIMIT 15;

-- C5 [Бонус]: Қызметкерлерге еңбек өтілі бойынша бонус (жалақының %)
SELECT employee_id, first_name, last_name, position, hire_date, salary,
       CASE
         WHEN hire_date < '2020-01-01' THEN 15
         WHEN hire_date < '2023-01-01' THEN 10
         ELSE 5
       END AS bonus_percent,
       ROUND(salary * CASE
         WHEN hire_date < '2020-01-01' THEN 0.15
         WHEN hire_date < '2023-01-01' THEN 0.10
         ELSE 0.05
       END, 0) AS bonus_amount
FROM employees
WHERE status = 'Active'
ORDER BY bonus_amount DESC
LIMIT 15;

-- C6 [Статус]: Жеткізудің уақытылығы (қабылдау күні vs жоспарланған күн)
SELECT po.po_id, po.expected_delivery_date, gr.receipt_date,
       CASE
         WHEN gr.receipt_date <= po.expected_delivery_date THEN 'On time'
         WHEN DATEDIFF(gr.receipt_date, po.expected_delivery_date) <= 3 THEN 'Slightly late'
         ELSE 'Late'
       END AS delivery_status
FROM purchase_orders po
INNER JOIN goods_receipts gr ON gr.po_id = po.po_id
ORDER BY gr.receipt_date DESC
LIMIT 15;

-- ---------- 2. UPDATE ----------

-- U1: Алдымен нәтижені алдын ала қарау (қанша жол өзгереді)
SELECT COUNT(*) AS rows_to_update FROM purchase_orders WHERE status = 'Pending' AND order_date < '2026-06-01';
-- U1: 2026-06-01-ге дейін ашылған, бірақ әлі 'Pending' тапсырыстарды жабу
UPDATE purchase_orders
SET status = 'Cancelled', notes = 'Auto-cancelled: no supplier confirmation'
WHERE status = 'Pending' AND order_date < '2026-06-01';

-- U2: Электроника тауарларының сату бағасын 5%-ға көтеру
UPDATE products
SET sale_price = ROUND(sale_price * 1.05, 2)
WHERE category_id = (SELECT category_id FROM categories WHERE category_name = 'Electronics');

-- U3: Қоймашылардың жалақысын 10%-ға көтеру
UPDATE employees
SET salary = ROUND(salary * 1.10, 2)
WHERE position = 'Storekeeper' AND status = 'Active';

-- ---------- 3. DELETE ----------

-- D1: 2025-06-30-ға дейінгі бас тартылған ауыстыруларды жою (құрамы ON DELETE CASCADE арқылы бірге жойылады)
SELECT COUNT(*) AS rows_to_delete FROM stock_transfers WHERE status = 'Cancelled' AND transfer_date < '2025-06-30';
DELETE FROM stock_transfers
WHERE status = 'Cancelled' AND transfer_date < '2025-06-30';

-- ---------- 4. ALTER TABLE ----------

-- A1: Тауарға штрих-код бағанын қосу
ALTER TABLE products ADD COLUMN barcode VARCHAR(30) NULL;

-- A2: Қызметкерге ауысым түрін қосу
ALTER TABLE employees ADD COLUMN shift_type VARCHAR(20) NOT NULL DEFAULT 'Day';

-- Жаңа бағанды қолдану: түнгі ауысымға жүктеушілерді ауыстыру
UPDATE employees SET shift_type = 'Night' WHERE position = 'Loader' AND warehouse_id IN (1, 2);

-- ---------- 5. DROP TABLE ----------

-- DR1: Уақытша есеп кестесін құру және жою
CREATE TABLE tmp_low_stock_report AS
SELECT ws.warehouse_id, ws.product_id, ws.quantity, p.min_stock_level
FROM warehouse_stock ws
INNER JOIN products p ON p.product_id = ws.product_id
WHERE ws.quantity < p.min_stock_level;

SELECT COUNT(*) AS rows_in_tmp_report FROM tmp_low_stock_report;

DROP TABLE tmp_low_stock_report;
