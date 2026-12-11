-- =====================================================================
-- 06_business_analysis.sql | Компания басшылығына арналған 10 бизнес-талдау
-- Есептеу күні: 2026-12-04
-- =====================================================================
USE warehouse_db;

-- B1: Қоймалар бойынша жалпы капиталдану (қалдық * сатып алу бағасы)
SELECT w.warehouse_name,
       SUM(ws.quantity) AS units,
       SUM(ws.quantity * p.purchase_price) AS stock_capitalization
FROM warehouse_stock ws
INNER JOIN warehouses w ON w.warehouse_id = ws.warehouse_id
INNER JOIN products p ON p.product_id = ws.product_id
GROUP BY w.warehouse_id, w.warehouse_name
ORDER BY stock_capitalization DESC;

-- B2: Категория бойынша капиталдану және үлесі
SELECT c.category_name,
       SUM(ws.quantity * p.purchase_price) AS capitalization,
       ROUND(SUM(ws.quantity * p.purchase_price) * 100.0 /
             (SELECT SUM(ws2.quantity * p2.purchase_price) FROM warehouse_stock ws2 INNER JOIN products p2 ON p2.product_id = ws2.product_id), 2) AS share_pct
FROM warehouse_stock ws
INNER JOIN products p ON p.product_id = ws.product_id
INNER JOIN categories c ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY capitalization DESC;

-- B3: Баяу қозғалатын тауарлар (Deadstock) – 2026-06-01-ден бері жөнелтілмеген, бірақ қалдығы бар
SELECT p.product_id, p.product_name, SUM(ws.quantity) AS units_on_hand,
       SUM(ws.quantity * p.purchase_price) AS frozen_capital,
       MAX(m.last_out) AS last_shipment
FROM products p
INNER JOIN warehouse_stock ws ON ws.product_id = p.product_id
LEFT JOIN (SELECT product_id, MAX(movement_date) AS last_out
           FROM stock_movements WHERE movement_type = 'OUT' GROUP BY product_id) m ON m.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING MAX(m.last_out) IS NULL OR MAX(m.last_out) < '2026-06-01'
ORDER BY frozen_capital DESC
LIMIT 15;

-- B4: Жеткізушілер рейтингі – көлем, уақытылық және ақау үлесі бойынша
SELECT s.company_name, s.rating AS declared_rating,
       COUNT(DISTINCT po.po_id) AS orders_received,
       SUM(po.total_amount) AS spend,
       ROUND(AVG(DATEDIFF(gr.receipt_date, po.order_date)), 1) AS avg_lead_days,
       ROUND(SUM(CASE WHEN gr.receipt_date <= po.expected_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS on_time_pct
FROM suppliers s
INNER JOIN purchase_orders po ON po.supplier_id = s.supplier_id
INNER JOIN goods_receipts gr ON gr.po_id = po.po_id
GROUP BY s.supplier_id, s.company_name, s.rating
ORDER BY on_time_pct DESC, avg_lead_days ASC
LIMIT 10;

-- B5: Минималды қалдықты авто-бақылау – тапсырыс беру қажет тауарлар (жоспар: min * 3 деңгейіне дейін толтыру)
SELECT w.warehouse_name, p.product_name, ws.quantity, p.min_stock_level,
       (p.min_stock_level * 3 - ws.quantity) AS suggested_order_qty,
       s.company_name AS supplier
FROM warehouse_stock ws
INNER JOIN warehouses w ON w.warehouse_id = ws.warehouse_id
INNER JOIN products p ON p.product_id = ws.product_id
INNER JOIN suppliers s ON s.supplier_id = p.supplier_id
WHERE ws.quantity < p.min_stock_level
ORDER BY suggested_order_qty DESC
LIMIT 15;

-- B6: Қоймалар арасындағы ең белсенді ауыстыру бағыттары (аяқталғандар)
SELECT wf.warehouse_name AS from_warehouse, wt.warehouse_name AS to_warehouse,
       COUNT(DISTINCT t.transfer_id) AS transfers, SUM(ti.quantity) AS moved_units
FROM stock_transfers t
INNER JOIN stock_transfer_items ti ON ti.transfer_id = t.transfer_id
INNER JOIN warehouses wf ON wf.warehouse_id = t.from_warehouse_id
INNER JOIN warehouses wt ON wt.warehouse_id = t.to_warehouse_id
WHERE t.status = 'Completed'
GROUP BY t.from_warehouse_id, t.to_warehouse_id, wf.warehouse_name, wt.warehouse_name
ORDER BY moved_units DESC
LIMIT 10;

-- B7: Инвентаризация жоғалтуы – қойма бойынша жетіспеген және артық тауар құны
SELECT w.warehouse_name,
       SUM(CASE WHEN ici.difference < 0 THEN -ici.difference ELSE 0 END) AS shortage_units,
       SUM(CASE WHEN ici.difference < 0 THEN -ici.difference * p.purchase_price ELSE 0 END) AS shortage_value,
       SUM(CASE WHEN ici.difference > 0 THEN ici.difference ELSE 0 END) AS surplus_units
FROM inventory_check_items ici
INNER JOIN inventory_checks ic ON ic.check_id = ici.check_id
INNER JOIN warehouses w ON w.warehouse_id = ic.warehouse_id
INNER JOIN products p ON p.product_id = ici.product_id
WHERE ic.status = 'Completed'
GROUP BY w.warehouse_id, w.warehouse_name
ORDER BY shortage_value DESC;

-- B8: Айлық сатып алу (қабылдау) құнының динамикасы – 2026 жыл
SELECT DATE_FORMAT(gr.receipt_date, '%Y-%m') AS month,
       COUNT(DISTINCT gr.receipt_id) AS receipts,
       SUM((gri.quantity_received - gri.quantity_rejected) * poi.unit_price) AS received_value
FROM goods_receipts gr
INNER JOIN goods_receipt_items gri ON gri.receipt_id = gr.receipt_id
INNER JOIN purchase_order_items poi ON poi.po_id = gr.po_id AND poi.product_id = gri.product_id
WHERE gr.receipt_date >= '2026-01-01'
GROUP BY DATE_FORMAT(gr.receipt_date, '%Y-%m')
ORDER BY month;

-- B9: Ең жоғары айналымды Top 10 тауар (жөнелтілген көлемі бойынша)
SELECT p.product_name, c.category_name, SUM(m.quantity) AS shipped_units,
       SUM(m.quantity * p.sale_price) AS shipped_sales_value
FROM stock_movements m
INNER JOIN products p ON p.product_id = m.product_id
INNER JOIN categories c ON c.category_id = p.category_id
WHERE m.movement_type = 'OUT'
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY shipped_units DESC
LIMIT 10;

-- B10: Сатып алу тапсырыстарының статус құрылымы және жалпы құны
SELECT status, COUNT(*) AS orders, SUM(total_amount) AS amount,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM purchase_orders), 1) AS pct
FROM purchase_orders
GROUP BY status
ORDER BY orders DESC;
