-- =====================================================================
-- 03_constraints.sql | Қосымша шектеулер, индекстер және View-лар
-- Іске қосу реті: 01_create_tables.sql -> 02_insert_data.sql -> 03_constraints.sql
-- (PK, FK, NOT NULL, UNIQUE, DEFAULT, CHECK негізгі шектеулері 01 файлда берілген)
-- =====================================================================
USE warehouse_db;

-- ---------- 1. Қосымша CHECK шектеулері (MySQL 8.0.16+) ----------
ALTER TABLE products  ADD CONSTRAINT chk_products_min_stock CHECK (min_stock_level <= 1000);
ALTER TABLE employees ADD CONSTRAINT chk_employees_hire_date CHECK (hire_date >= '2000-01-01');
ALTER TABLE warehouse_stock ADD CONSTRAINT chk_stock_quantity_limit CHECK (quantity <= 1000000);

-- ---------- 2. Индекстер (JOIN және сүзу жылдамдығы үшін) ----------
CREATE INDEX idx_products_category      ON products (category_id);
CREATE INDEX idx_products_supplier      ON products (supplier_id);
CREATE INDEX idx_stock_product          ON warehouse_stock (product_id);
CREATE INDEX idx_po_supplier            ON purchase_orders (supplier_id);
CREATE INDEX idx_po_order_date          ON purchase_orders (order_date);
CREATE INDEX idx_movements_product_date ON stock_movements (product_id, movement_date);
CREATE INDEX idx_movements_type         ON stock_movements (movement_type);
CREATE INDEX idx_transfers_route        ON stock_transfers (from_warehouse_id, to_warehouse_id);

-- ---------- 3. View-лар (қайта қолданылатын есептер) ----------
CREATE VIEW v_stock_value AS
SELECT ws.warehouse_id, ws.product_id, ws.quantity,
       ws.quantity * p.purchase_price AS stock_value
FROM warehouse_stock ws
INNER JOIN products p ON p.product_id = ws.product_id;

CREATE VIEW v_low_stock AS
SELECT w.warehouse_name, p.product_id, p.product_name, ws.quantity, p.min_stock_level
FROM warehouse_stock ws
INNER JOIN warehouses w ON w.warehouse_id = ws.warehouse_id
INNER JOIN products p ON p.product_id = ws.product_id
WHERE ws.quantity < p.min_stock_level;

-- ---------- 4. Шектеулерді тексеру (келесі командалар қате беруі ТИІС) ----------
-- INSERT INTO products (sku, product_name, category_id, supplier_id, purchase_price, sale_price)
--   VALUES ('SKU-X', 'Test', 1, 1, 5000, 1000);        -- CHECK: sale_price >= purchase_price бұзылады
-- INSERT INTO warehouse_stock (warehouse_id, product_id, location_id, quantity) VALUES (1, 1, 1, -5);  -- CHECK: quantity >= 0
-- DELETE FROM warehouses WHERE warehouse_id = 1;        -- FK: байланысты жазбалар бар
