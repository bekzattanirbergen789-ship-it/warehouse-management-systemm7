-- =====================================================================
-- 01_basic_queries.sql | CASE 11: Warehouse Management System
-- Негізгі (қарапайым) SELECT сұраныстары: деректерді жүктеуді тексеру
-- =====================================================================
USE warehouse_db;

-- Q1: Барлық қоймалар тізімі
SELECT * FROM warehouses;

-- Q2: Тауар категориялары
SELECT category_id, category_name, description FROM categories ORDER BY category_name;

-- Q3: Алғашқы 10 жеткізуші
SELECT supplier_id, company_name, city, rating, status FROM suppliers LIMIT 10;

-- Q4: Алғашқы 10 тауар
SELECT product_id, sku, product_name, purchase_price, sale_price FROM products LIMIT 10;

-- Q5: Алғашқы 10 қызметкер
SELECT employee_id, first_name, last_name, position, salary FROM employees LIMIT 10;

-- Q6: Қоймалардағы қалдықтың алғашқы 10 жолы
SELECT * FROM warehouse_stock LIMIT 10;

-- Q7: Соңғы 10 тауар қозғалысы
SELECT * FROM stock_movements ORDER BY movement_date DESC LIMIT 10;

-- Q8: Әр кестедегі жазба саны (деректер көлемін тексеру)
SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL SELECT 'warehouses', COUNT(*) FROM warehouses
UNION ALL SELECT 'warehouse_locations', COUNT(*) FROM warehouse_locations
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'warehouse_stock', COUNT(*) FROM warehouse_stock
UNION ALL SELECT 'purchase_orders', COUNT(*) FROM purchase_orders
UNION ALL SELECT 'purchase_order_items', COUNT(*) FROM purchase_order_items
UNION ALL SELECT 'goods_receipts', COUNT(*) FROM goods_receipts
UNION ALL SELECT 'goods_receipt_items', COUNT(*) FROM goods_receipt_items
UNION ALL SELECT 'stock_transfers', COUNT(*) FROM stock_transfers
UNION ALL SELECT 'stock_transfer_items', COUNT(*) FROM stock_transfer_items
UNION ALL SELECT 'inventory_checks', COUNT(*) FROM inventory_checks
UNION ALL SELECT 'inventory_check_items', COUNT(*) FROM inventory_check_items
UNION ALL SELECT 'stock_movements', COUNT(*) FROM stock_movements;
