-- =====================================================================
-- 04_joins.sql | Реляциялық JOIN
-- INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL OUTER JOIN (UNION арқылы)
-- =====================================================================
USE warehouse_db;

-- J1 [INNER JOIN, 3 кесте]: Тауар + категория + жеткізуші
SELECT p.product_id, p.product_name, c.category_name, s.company_name AS supplier, p.purchase_price
FROM products p
INNER JOIN categories c ON c.category_id = p.category_id
INNER JOIN suppliers s ON s.supplier_id = p.supplier_id
ORDER BY p.purchase_price DESC
LIMIT 15;

-- J2 [INNER JOIN, 3 кесте]: Қойма + қалдық + тауар – қалдығы минималды деңгейден төмен позициялар
SELECT w.warehouse_name, p.product_name, ws.quantity, p.min_stock_level
FROM warehouse_stock ws
INNER JOIN warehouses w ON w.warehouse_id = ws.warehouse_id
INNER JOIN products p ON p.product_id = ws.product_id
WHERE ws.quantity < p.min_stock_level
ORDER BY (p.min_stock_level - ws.quantity) DESC
LIMIT 15;

-- J3 [INNER JOIN, 4 кесте]: Сатып алу тапсырысы + жеткізуші + қойма + тапсырысты ашқан қызметкер
SELECT po.po_id, po.order_date, s.company_name, w.warehouse_name,
       CONCAT(e.first_name, ' ', e.last_name) AS created_by, po.total_amount
FROM purchase_orders po
INNER JOIN suppliers s ON s.supplier_id = po.supplier_id
INNER JOIN warehouses w ON w.warehouse_id = po.warehouse_id
INNER JOIN employees e ON e.employee_id = po.created_by
ORDER BY po.total_amount DESC
LIMIT 10;

-- J4 [LEFT JOIN]: Барлық тауар және олардың жөнелтілген (OUT) көлемі (0 болса – қозғалыссыз тауар)
SELECT p.product_id, p.product_name, COALESCE(SUM(m.quantity), 0) AS shipped_units
FROM products p
LEFT JOIN stock_movements m ON m.product_id = p.product_id AND m.movement_type = 'OUT'
GROUP BY p.product_id, p.product_name
ORDER BY shipped_units ASC, p.product_id
LIMIT 15;

-- J5 [RIGHT JOIN]: Барлық қоймалар және олардан шыққан ауыстырулар саны (ауыстыруы жоқ қойма да көрінеді)
SELECT w.warehouse_name, COUNT(t.transfer_id) AS outgoing_transfers
FROM stock_transfers t
RIGHT JOIN warehouses w ON w.warehouse_id = t.from_warehouse_id
GROUP BY w.warehouse_id, w.warehouse_name
ORDER BY outgoing_transfers DESC;

-- J6 [FULL OUTER JOIN = LEFT JOIN UNION RIGHT JOIN]: Жеткізушілер мен тауарлардың толық сәйкестігі (жұбы жоқтары да көрінеді)
SELECT s.supplier_id, s.company_name, p.product_id, p.product_name
FROM suppliers s
LEFT JOIN products p ON p.supplier_id = s.supplier_id
UNION
SELECT s.supplier_id, s.company_name, p.product_id, p.product_name
FROM suppliers s
RIGHT JOIN products p ON p.supplier_id = s.supplier_id
ORDER BY 1, 3
LIMIT 20;

-- J7 [INNER JOIN, 4 кесте + GROUP BY]: Жеткізуші бойынша қабылдау нәтижесі – келген және жарамсыз тауар үлесі
SELECT s.company_name,
       SUM(gri.quantity_received) AS received_units,
       SUM(gri.quantity_rejected) AS rejected_units,
       ROUND(SUM(gri.quantity_rejected) * 100.0 / SUM(gri.quantity_received), 2) AS reject_pct
FROM goods_receipt_items gri
INNER JOIN goods_receipts gr ON gr.receipt_id = gri.receipt_id
INNER JOIN purchase_orders po ON po.po_id = gr.po_id
INNER JOIN suppliers s ON s.supplier_id = po.supplier_id
GROUP BY s.supplier_id, s.company_name
ORDER BY reject_pct DESC
LIMIT 10;

-- J8 [SELF-кестемен JOIN (2 рет warehouses)]: Ауыстыру бағыты – қайдан және қайда
SELECT t.transfer_id, wf.warehouse_name AS from_warehouse, wt.warehouse_name AS to_warehouse, t.transfer_date, t.status
FROM stock_transfers t
INNER JOIN warehouses wf ON wf.warehouse_id = t.from_warehouse_id
INNER JOIN warehouses wt ON wt.warehouse_id = t.to_warehouse_id
ORDER BY t.transfer_date DESC
LIMIT 10;

-- J9 [INNER JOIN, 4 кесте]: Инвентаризациядағы айырмалар – қойма, тауар, қызметкер
SELECT ic.check_date, w.warehouse_name, p.product_name, ici.system_quantity, ici.actual_quantity, ici.difference,
       CONCAT(e.first_name, ' ', e.last_name) AS conducted_by
FROM inventory_check_items ici
INNER JOIN inventory_checks ic ON ic.check_id = ici.check_id
INNER JOIN warehouses w ON w.warehouse_id = ic.warehouse_id
INNER JOIN products p ON p.product_id = ici.product_id
INNER JOIN employees e ON e.employee_id = ic.conducted_by
WHERE ici.difference <> 0
ORDER BY ici.difference ASC
LIMIT 10;
