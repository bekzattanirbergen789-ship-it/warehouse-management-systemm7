-- =====================================================================
-- 02_filtering.sql | Сүзу және шығару
-- SELECT, DISTINCT, WHERE, AND, OR, NOT, BETWEEN, IN, LIKE, ORDER BY, LIMIT
-- =====================================================================
USE warehouse_db;

-- F1 [DISTINCT]: Жеткізушілер орналасқан бірегей қалалар
SELECT DISTINCT city FROM suppliers ORDER BY city;

-- F2 [BETWEEN + ORDER BY + LIMIT]: Сату бағасы 10 000 – 30 000 KZT аралығындағы ең қымбат 15 тауар
SELECT product_id, product_name, sale_price
FROM products
WHERE sale_price BETWEEN 10000 AND 30000
ORDER BY sale_price DESC
LIMIT 15;

-- F3 [LIKE]: Атауында 'Premium' сөзі бар тауарлар
SELECT product_id, sku, product_name, sale_price
FROM products
WHERE product_name LIKE '%Premium%'
ORDER BY product_name
LIMIT 20;

-- F4 [IN + AND, көп шартты]: Алматы, Астана, Шымкенттегі белсенді жеткізушілер, рейтингі 3.5-тен жоғары
SELECT supplier_id, company_name, city, rating
FROM suppliers
WHERE city IN ('Almaty', 'Astana', 'Shymkent')
  AND status = 'Active'
  AND rating >= 3.5
ORDER BY rating DESC;

-- F5 [AND / OR / NOT, көп шартты]: Белсенді, 'pcs' емес өлшем бірлігі бар және (қалдық деңгейі ≥ 50 НЕМЕСЕ салмағы > 10 кг) тауарлар
SELECT product_id, product_name, unit_of_measure, min_stock_level, weight_kg
FROM products
WHERE is_active = 1
  AND (min_stock_level >= 50 OR weight_kg > 10)
  AND NOT unit_of_measure = 'pcs'
ORDER BY weight_kg DESC
LIMIT 20;

-- F6 [BETWEEN (күн) + AND]: 2026 жылдың 1-тоқсанындағы қабылданған ең ірі сатып алу тапсырыстары
SELECT po_id, supplier_id, warehouse_id, order_date, total_amount
FROM purchase_orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-03-31'
  AND status = 'Received'
ORDER BY total_amount DESC
LIMIT 10;

-- F7 [IN + BETWEEN + AND, көп шартты]: 2022 жылдан кейін қабылданған, жалақысы 200 000 – 300 000 аралығындағы қоймашылар мен жүктеушілер
SELECT employee_id, first_name, last_name, position, hire_date, salary
FROM employees
WHERE position IN ('Storekeeper', 'Loader')
  AND hire_date >= '2022-01-01'
  AND salary BETWEEN 200000 AND 300000
ORDER BY salary DESC
LIMIT 20;

-- F8 [LIKE]: Тегі 'A' әрпінен басталатын қызметкерлер
SELECT employee_id, first_name, last_name, position
FROM employees
WHERE last_name LIKE 'A%'
ORDER BY last_name, first_name;

-- F9 [NOT IN + ORDER BY + LIMIT]: Аяқталмаған немесе тоқтатылған соңғы ауыстырулар
SELECT transfer_id, from_warehouse_id, to_warehouse_id, transfer_date, status
FROM stock_transfers
WHERE status NOT IN ('Completed')
ORDER BY transfer_date DESC
LIMIT 10;

-- F10 [WHERE + ORDER BY]: Қалдығы 20 данадан аз жолдар (қойма, тауар)
SELECT stock_id, warehouse_id, product_id, quantity
FROM warehouse_stock
WHERE quantity < 20
ORDER BY quantity ASC, warehouse_id
LIMIT 20;

-- F11 [<> + ORDER BY ABS]: Инвентаризацияда айырмасы табылған ең үлкен 10 жол
SELECT check_item_id, check_id, product_id, system_quantity, actual_quantity, difference
FROM inventory_check_items
WHERE difference <> 0
ORDER BY ABS(difference) DESC
LIMIT 10;
