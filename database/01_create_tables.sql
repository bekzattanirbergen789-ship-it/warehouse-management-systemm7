-- =====================================================================
-- 01_create_tables.sql | DDL: дерекқор және 16 кесте
-- CASE 11: Warehouse Management System | ДБЖЖ: MySQL 8.0+
-- =====================================================================
DROP DATABASE IF EXISTS warehouse_db;
CREATE DATABASE warehouse_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE warehouse_db;

-- Тауар категорияларының анықтамалығы
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL UNIQUE,
    description VARCHAR(255) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Тауар жеткізушілер (поставщиктер)
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(120) NOT NULL UNIQUE,
    contact_person VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    city VARCHAR(60) NOT NULL,
    rating DECIMAL(2,1) NOT NULL DEFAULT 3.0 CHECK (rating BETWEEN 1.0 AND 5.0),
    payment_terms_days INT NOT NULL DEFAULT 30 CHECK (payment_terms_days >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Inactive','Blocked')),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Қоймалар (филиалдар) тізімі
CREATE TABLE warehouses (
    warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL UNIQUE,
    city VARCHAR(60) NOT NULL,
    address VARCHAR(200) NOT NULL,
    warehouse_type VARCHAR(20) NOT NULL DEFAULT 'Regional' CHECK (warehouse_type IN ('Central','Regional','Distribution')),
    capacity_m3 INT NOT NULL CHECK (capacity_m3 > 0),
    phone VARCHAR(20) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    opened_date DATE NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Қойма ішіндегі сақтау орындары (зона/сөре/сап)
CREATE TABLE warehouse_locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_id INT NOT NULL,
    zone CHAR(1) NOT NULL,
    rack_number INT NOT NULL CHECK (rack_number > 0),
    shelf_number INT NOT NULL CHECK (shelf_number > 0),
    location_code VARCHAR(20) NOT NULL UNIQUE,
    max_weight_kg INT NOT NULL DEFAULT 1000 CHECK (max_weight_kg > 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_warehouse_locations_warehouse_id FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Қойма қызметкерлері
CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(40) NOT NULL CHECK (position IN ('Warehouse Manager','Procurement Manager','Logistics Coordinator','Inventory Specialist','Storekeeper','Loader')),
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL,
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2) NOT NULL CHECK (salary > 0),
    status VARCHAR(20) NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','On Leave','Terminated')),
    CONSTRAINT fk_employees_warehouse_id FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Тауарлар каталогы
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(20) NOT NULL UNIQUE,
    product_name VARCHAR(150) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    unit_of_measure VARCHAR(10) NOT NULL DEFAULT 'pcs' CHECK (unit_of_measure IN ('pcs','kg','box','pack','l')),
    purchase_price DECIMAL(12,2) NOT NULL CHECK (purchase_price > 0),
    sale_price DECIMAL(12,2) NOT NULL CHECK (sale_price > 0),
    min_stock_level INT NOT NULL DEFAULT 20 CHECK (min_stock_level >= 0),
    weight_kg DECIMAL(8,3) NOT NULL DEFAULT 0.1 CHECK (weight_kg > 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_category_id FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CONSTRAINT fk_products_supplier_id FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    CONSTRAINT chk_products_price CHECK (sale_price >= purchase_price)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Қоймалардағы тауар қалдығы (products және warehouses арасындағы M:M байланыс кестесі)
CREATE TABLE warehouse_stock (
    stock_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,
    location_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    reserved_quantity INT NOT NULL DEFAULT 0 CHECK (reserved_quantity >= 0),
    last_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_warehouse_stock_warehouse_id FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    CONSTRAINT fk_warehouse_stock_product_id FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT fk_warehouse_stock_location_id FOREIGN KEY (location_id) REFERENCES warehouse_locations(location_id),
    CONSTRAINT uq_stock_wh_product UNIQUE (warehouse_id, product_id),
    CONSTRAINT chk_stock_reserved CHECK (reserved_quantity <= quantity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Жеткізушілерге берілген сатып алу тапсырыстары
CREATE TABLE purchase_orders (
    po_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    created_by INT NOT NULL,
    order_date DATE NOT NULL,
    expected_delivery_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending','Approved','Partial','Received','Cancelled')),
    total_amount DECIMAL(14,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    notes VARCHAR(255) NULL,
    CONSTRAINT fk_purchase_orders_supplier_id FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    CONSTRAINT fk_purchase_orders_warehouse_id FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    CONSTRAINT fk_purchase_orders_created_by FOREIGN KEY (created_by) REFERENCES employees(employee_id),
    CONSTRAINT chk_po_dates CHECK (expected_delivery_date >= order_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Сатып алу тапсырысының құрамы
CREATE TABLE purchase_order_items (
    po_item_id INT AUTO_INCREMENT PRIMARY KEY,
    po_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT fk_purchase_order_items_po_id FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id) ON DELETE CASCADE,
    CONSTRAINT fk_purchase_order_items_product_id FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT uq_poi_po_product UNIQUE (po_id, product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Тауарды қабылдау актілері
CREATE TABLE goods_receipts (
    receipt_id INT AUTO_INCREMENT PRIMARY KEY,
    po_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    received_by INT NOT NULL,
    receipt_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Complete' CHECK (status IN ('Complete','Partial')),
    notes VARCHAR(255) NULL,
    CONSTRAINT fk_goods_receipts_po_id FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id),
    CONSTRAINT fk_goods_receipts_warehouse_id FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    CONSTRAINT fk_goods_receipts_received_by FOREIGN KEY (received_by) REFERENCES employees(employee_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Қабылдау актісінің жолдары
CREATE TABLE goods_receipt_items (
    receipt_item_id INT AUTO_INCREMENT PRIMARY KEY,
    receipt_id INT NOT NULL,
    product_id INT NOT NULL,
    location_id INT NOT NULL,
    quantity_received INT NOT NULL CHECK (quantity_received >= 0),
    quantity_rejected INT NOT NULL DEFAULT 0 CHECK (quantity_rejected >= 0),
    CONSTRAINT fk_goods_receipt_items_receipt_id FOREIGN KEY (receipt_id) REFERENCES goods_receipts(receipt_id) ON DELETE CASCADE,
    CONSTRAINT fk_goods_receipt_items_product_id FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT fk_goods_receipt_items_location_id FOREIGN KEY (location_id) REFERENCES warehouse_locations(location_id),
    CONSTRAINT uq_gri_receipt_product UNIQUE (receipt_id, product_id),
    CONSTRAINT chk_gri_rejected CHECK (quantity_rejected <= quantity_received)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Қоймалар арасындағы тауар ауыстыру құжаттары
CREATE TABLE stock_transfers (
    transfer_id INT AUTO_INCREMENT PRIMARY KEY,
    from_warehouse_id INT NOT NULL,
    to_warehouse_id INT NOT NULL,
    requested_by INT NOT NULL,
    transfer_date DATE NOT NULL,
    received_date DATE NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'In Transit' CHECK (status IN ('In Transit','Completed','Cancelled')),
    notes VARCHAR(255) NULL,
    CONSTRAINT fk_stock_transfers_from_warehouse_id FOREIGN KEY (from_warehouse_id) REFERENCES warehouses(warehouse_id),
    CONSTRAINT fk_stock_transfers_to_warehouse_id FOREIGN KEY (to_warehouse_id) REFERENCES warehouses(warehouse_id),
    CONSTRAINT fk_stock_transfers_requested_by FOREIGN KEY (requested_by) REFERENCES employees(employee_id),
    CONSTRAINT chk_transfer_wh CHECK (from_warehouse_id <> to_warehouse_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Ауыстыру құжатының құрамы
CREATE TABLE stock_transfer_items (
    transfer_item_id INT AUTO_INCREMENT PRIMARY KEY,
    transfer_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    CONSTRAINT fk_stock_transfer_items_transfer_id FOREIGN KEY (transfer_id) REFERENCES stock_transfers(transfer_id) ON DELETE CASCADE,
    CONSTRAINT fk_stock_transfer_items_product_id FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT uq_sti_transfer_product UNIQUE (transfer_id, product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Инвентаризация (түгендеу) актілері
CREATE TABLE inventory_checks (
    check_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_id INT NOT NULL,
    conducted_by INT NOT NULL,
    check_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Completed' CHECK (status IN ('In Progress','Completed','Cancelled')),
    notes VARCHAR(255) NULL,
    CONSTRAINT fk_inventory_checks_warehouse_id FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    CONSTRAINT fk_inventory_checks_conducted_by FOREIGN KEY (conducted_by) REFERENCES employees(employee_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Инвентаризация нәтижелері (тауар бойынша)
CREATE TABLE inventory_check_items (
    check_item_id INT AUTO_INCREMENT PRIMARY KEY,
    check_id INT NOT NULL,
    product_id INT NOT NULL,
    system_quantity INT NOT NULL CHECK (system_quantity >= 0),
    actual_quantity INT NOT NULL CHECK (actual_quantity >= 0),
    difference INT NOT NULL,
    CONSTRAINT fk_inventory_check_items_check_id FOREIGN KEY (check_id) REFERENCES inventory_checks(check_id) ON DELETE CASCADE,
    CONSTRAINT fk_inventory_check_items_product_id FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT uq_ici_check_product UNIQUE (check_id, product_id),
    CONSTRAINT chk_ici_diff CHECK (difference = actual_quantity - system_quantity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Тауар қозғалысының толық журналы (кіріс, шығыс, ауыстыру, түзету)
CREATE TABLE stock_movements (
    movement_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    movement_type VARCHAR(20) NOT NULL CHECK (movement_type IN ('IN','OUT','TRANSFER_IN','TRANSFER_OUT','ADJUSTMENT_PLUS','ADJUSTMENT_MINUS')),
    quantity INT NOT NULL CHECK (quantity > 0),
    movement_date DATETIME NOT NULL,
    reference_type VARCHAR(30) NOT NULL CHECK (reference_type IN ('OPENING_BALANCE','PURCHASE_RECEIPT','TRANSFER','SHIPMENT','INVENTORY_CHECK')),
    reference_id INT NULL,
    performed_by INT NOT NULL,
    notes VARCHAR(255) NULL,
    CONSTRAINT fk_stock_movements_product_id FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT fk_stock_movements_warehouse_id FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    CONSTRAINT fk_stock_movements_performed_by FOREIGN KEY (performed_by) REFERENCES employees(employee_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
