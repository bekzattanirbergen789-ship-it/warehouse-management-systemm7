# Деректер қорының құжаттамасы — Warehouse Management System

**Пән:** SQL және деректер қорын басқару | **Кейс:** CASE 11 | **ДҚБЖ:** MySQL 8.0+ | **Дерекқор:** `warehouse_db`

## 1. Жүйе сипаттамасы
Дистрибьюторлық компанияның орталық қоймасы және аймақтық филиалдары. Жүйе тауар қабылдауды, қоймалар арасында ауыстыруды, инвентаризацияны, минималды қалдықты бақылауды және жеткізушілермен жұмысты қамтиды.

## 2. Жобалау шешімдері
- **Нормализация (3NF):** анықтамалықтар (categories, suppliers, warehouses, warehouse_locations) бөлек; транзакция тақырыбы мен құрамы бөлек (purchase_orders / purchase_order_items, goods_receipts / goods_receipt_items, stock_transfers / stock_transfer_items, inventory_checks / inventory_check_items).
- **1:M байланыстар:** categories→products, suppliers→products, warehouses→employees, purchase_orders→purchase_order_items және т.б.
- **M:M байланыс:** `products` ↔ `warehouses` — `warehouse_stock` аралық кестесі арқылы (бір тауар көп қоймада, бір қоймада көп тауар). Сонымен қатар `products` ↔ `purchase_orders` — `purchase_order_items` арқылы.
- **Тауар қозғалысы журналы:** `stock_movements` барлық кіріс/шығыс/ауыстыру/түзетуді сақтайды; `warehouse_stock.quantity` осы қозғалыстардың қосындысына тең (деректер генерациясында тексерілген).
- **Шектеулер:** PK, FK (ON DELETE CASCADE тек құрам кестелерінде), NOT NULL, UNIQUE, DEFAULT, CHECK (оң сан, статус тізімі, `sale_price >= purchase_price`, `reserved_quantity <= quantity`, `from_warehouse_id <> to_warehouse_id`).

## 3. Деректер көлемі
Барлығы **8818** жазба, 16 кесте: categories — 15, suppliers — 25, warehouses — 10, warehouse_locations — 200, employees — 120, products — 200, warehouse_stock — 1191, purchase_orders — 400, purchase_order_items — 1138, goods_receipts — 342, goods_receipt_items — 969, stock_transfers — 150, stock_transfer_items — 352, inventory_checks — 60, inventory_check_items — 307, stock_movements — 3339.

## 4. Кестелер сөздігі

### `categories` — Тауар категорияларының анықтамалығы

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `category_id` | INT | **PK**, AUTO_INCREMENT | Категорияның бірегей идентификаторы |
| `category_name` | VARCHAR(80) | NOT NULL UNIQUE | Категория атауы |
| `description` | VARCHAR(255) | NULL | Категорияның қысқаша сипаттамасы |
| `is_active` | BOOLEAN | NOT NULL DEFAULT TRUE | Категория белсенді ме (1/0) |
| `created_at` | DATETIME | NOT NULL DEFAULT CURRENT_TIMESTAMP | Жазба құрылған уақыты |

Жазба саны: **15**

### `suppliers` — Тауар жеткізушілер (поставщиктер)

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `supplier_id` | INT | **PK**, AUTO_INCREMENT | Жеткізушінің идентификаторы |
| `company_name` | VARCHAR(120) | NOT NULL UNIQUE | Компания атауы |
| `contact_person` | VARCHAR(100) | NOT NULL | Байланыс адамы |
| `phone` | VARCHAR(20) | NOT NULL | Телефон |
| `email` | VARCHAR(120) | NOT NULL UNIQUE | Электрондық пошта |
| `city` | VARCHAR(60) | NOT NULL | Қала |
| `rating` | DECIMAL(2,1) | NOT NULL DEFAULT 3.0 CHECK (rating BETWEEN 1.0 AND 5.0) | Рейтинг (1.0–5.0) |
| `payment_terms_days` | INT | NOT NULL DEFAULT 30 CHECK (payment_terms_days >= 0) | Төлем мерзімі (күн) |
| `status` | VARCHAR(20) | NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Inactive','Blocked')) | Жеткізуші статусы |
| `created_at` | DATETIME | NOT NULL DEFAULT CURRENT_TIMESTAMP | Жазба құрылған уақыты |

Жазба саны: **25**

### `warehouses` — Қоймалар (филиалдар) тізімі

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `warehouse_id` | INT | **PK**, AUTO_INCREMENT | Қойма идентификаторы |
| `warehouse_name` | VARCHAR(100) | NOT NULL UNIQUE | Қойма атауы |
| `city` | VARCHAR(60) | NOT NULL | Қала |
| `address` | VARCHAR(200) | NOT NULL | Мекенжайы |
| `warehouse_type` | VARCHAR(20) | NOT NULL DEFAULT 'Regional' CHECK (warehouse_type IN ('Central','Regional','Distribution')) | Қойма түрі |
| `capacity_m3` | INT | NOT NULL CHECK (capacity_m3 > 0) | Сыйымдылығы (м3) |
| `phone` | VARCHAR(20) | NULL | Қойма телефоны |
| `is_active` | BOOLEAN | NOT NULL DEFAULT TRUE | Жұмыс істеп тұр ма (1/0) |
| `opened_date` | DATE | NOT NULL | Ашылған күні |
| `created_at` | DATETIME | NOT NULL DEFAULT CURRENT_TIMESTAMP | Жазба құрылған уақыты |

Жазба саны: **10**

### `warehouse_locations` — Қойма ішіндегі сақтау орындары (зона/сөре/сап)

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `location_id` | INT | **PK**, AUTO_INCREMENT | Орын идентификаторы |
| `warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Қойма |
| `zone` | CHAR(1) | NOT NULL | Зона (A, B, ...) |
| `rack_number` | INT | NOT NULL CHECK (rack_number > 0) | Сөре нөмірі |
| `shelf_number` | INT | NOT NULL CHECK (shelf_number > 0) | Қабат нөмірі |
| `location_code` | VARCHAR(20) | NOT NULL UNIQUE | Орынның бірегей коды |
| `max_weight_kg` | INT | NOT NULL DEFAULT 1000 CHECK (max_weight_kg > 0) | Максималды жүк (кг) |
| `is_active` | BOOLEAN | NOT NULL DEFAULT TRUE | Қолданыста ма (1/0) |

Жазба саны: **200**

### `employees` — Қойма қызметкерлері

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `employee_id` | INT | **PK**, AUTO_INCREMENT | Қызметкер идентификаторы |
| `warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Жұмыс істейтін қойма |
| `first_name` | VARCHAR(50) | NOT NULL | Аты |
| `last_name` | VARCHAR(50) | NOT NULL | Тегі |
| `position` | VARCHAR(40) | NOT NULL CHECK (position IN ('Warehouse Manager','Procurement Manager','Logistics Coordinator','Inventory Specialist','Storekeeper','Loader')) | Лауазымы |
| `email` | VARCHAR(120) | NOT NULL UNIQUE | Электрондық пошта |
| `phone` | VARCHAR(20) | NOT NULL | Телефон |
| `hire_date` | DATE | NOT NULL | Жұмысқа қабылданған күні |
| `salary` | DECIMAL(10,2) | NOT NULL CHECK (salary > 0) | Жалақы (KZT) |
| `status` | VARCHAR(20) | NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','On Leave','Terminated')) | Қызметкер статусы |

Жазба саны: **120**

### `products` — Тауарлар каталогы

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `product_id` | INT | **PK**, AUTO_INCREMENT | Тауар идентификаторы |
| `sku` | VARCHAR(20) | NOT NULL UNIQUE | Артикул (SKU) |
| `product_name` | VARCHAR(150) | NOT NULL | Тауар атауы |
| `category_id` | INT | NOT NULL **FK → categories(category_id)** | Категория |
| `supplier_id` | INT | NOT NULL **FK → suppliers(supplier_id)** | Негізгі жеткізуші |
| `unit_of_measure` | VARCHAR(10) | NOT NULL DEFAULT 'pcs' CHECK (unit_of_measure IN ('pcs','kg','box','pack','l')) | Өлшем бірлігі |
| `purchase_price` | DECIMAL(12,2) | NOT NULL CHECK (purchase_price > 0) | Сатып алу бағасы (KZT) |
| `sale_price` | DECIMAL(12,2) | NOT NULL CHECK (sale_price > 0) | Сату бағасы (KZT) |
| `min_stock_level` | INT | NOT NULL DEFAULT 20 CHECK (min_stock_level >= 0) | Минималды қалдық деңгейі |
| `weight_kg` | DECIMAL(8,3) | NOT NULL DEFAULT 0.1 CHECK (weight_kg > 0) | Бірлік салмағы (кг) |
| `is_active` | BOOLEAN | NOT NULL DEFAULT TRUE | Белсенді ме (1/0) |
| `created_at` | DATETIME | NOT NULL DEFAULT CURRENT_TIMESTAMP | Жазба құрылған уақыты |

Кесте деңгейіндегі шектеулер: CHECK(sale_price >= purchase_price)

Жазба саны: **200**

### `warehouse_stock` — Қоймалардағы тауар қалдығы (products және warehouses арасындағы M:M байланыс кестесі)

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `stock_id` | INT | **PK**, AUTO_INCREMENT | Қалдық жазбасының идентификаторы |
| `warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Қойма |
| `product_id` | INT | NOT NULL **FK → products(product_id)** | Тауар |
| `location_id` | INT | NOT NULL **FK → warehouse_locations(location_id)** | Сақтау орны |
| `quantity` | INT | NOT NULL DEFAULT 0 CHECK (quantity >= 0) | Қолда бар саны |
| `reserved_quantity` | INT | NOT NULL DEFAULT 0 CHECK (reserved_quantity >= 0) | Резервтегі саны |
| `last_updated` | DATETIME | NOT NULL DEFAULT CURRENT_TIMESTAMP | Соңғы жаңартылған уақыт |

Кесте деңгейіндегі шектеулер: UNIQUE(warehouse_id, product_id), CHECK(reserved_quantity <= quantity)

Жазба саны: **1191**

### `purchase_orders` — Жеткізушілерге берілген сатып алу тапсырыстары

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `po_id` | INT | **PK**, AUTO_INCREMENT | Тапсырыс идентификаторы |
| `supplier_id` | INT | NOT NULL **FK → suppliers(supplier_id)** | Жеткізуші |
| `warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Тауар келетін қойма |
| `created_by` | INT | NOT NULL **FK → employees(employee_id)** | Тапсырысты ашқан қызметкер |
| `order_date` | DATE | NOT NULL | Тапсырыс күні |
| `expected_delivery_date` | DATE | NOT NULL | Жоспарланған жеткізу күні |
| `status` | VARCHAR(20) | NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending','Approved','Partial','Received','Cancelled')) | Тапсырыс статусы |
| `total_amount` | DECIMAL(14,2) | NOT NULL DEFAULT 0 CHECK (total_amount >= 0) | Жалпы сома (KZT) |
| `notes` | VARCHAR(255) | NULL | Ескертпе |

Кесте деңгейіндегі шектеулер: CHECK(expected_delivery_date >= order_date)

Жазба саны: **400**

### `purchase_order_items` — Сатып алу тапсырысының құрамы

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `po_item_id` | INT | **PK**, AUTO_INCREMENT | Жол идентификаторы |
| `po_id` | INT | NOT NULL **FK → purchase_orders(po_id)** ON DELETE CASCADE | Тапсырыс |
| `product_id` | INT | NOT NULL **FK → products(product_id)** | Тауар |
| `quantity` | INT | NOT NULL CHECK (quantity > 0) | Тапсырылған саны |
| `unit_price` | DECIMAL(12,2) | NOT NULL CHECK (unit_price > 0) | Келісілген баға (KZT) |

Кесте деңгейіндегі шектеулер: UNIQUE(po_id, product_id)

Жазба саны: **1138**

### `goods_receipts` — Тауарды қабылдау актілері

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `receipt_id` | INT | **PK**, AUTO_INCREMENT | Қабылдау актісінің идентификаторы |
| `po_id` | INT | NOT NULL **FK → purchase_orders(po_id)** | Сатып алу тапсырысы |
| `warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Қабылдаған қойма |
| `received_by` | INT | NOT NULL **FK → employees(employee_id)** | Қабылдаған қызметкер |
| `receipt_date` | DATE | NOT NULL | Қабылдау күні |
| `status` | VARCHAR(20) | NOT NULL DEFAULT 'Complete' CHECK (status IN ('Complete','Partial')) | Толық / ішінара қабылдау |
| `notes` | VARCHAR(255) | NULL | Ескертпе |

Жазба саны: **342**

### `goods_receipt_items` — Қабылдау актісінің жолдары

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `receipt_item_id` | INT | **PK**, AUTO_INCREMENT | Жол идентификаторы |
| `receipt_id` | INT | NOT NULL **FK → goods_receipts(receipt_id)** ON DELETE CASCADE | Қабылдау актісі |
| `product_id` | INT | NOT NULL **FK → products(product_id)** | Тауар |
| `location_id` | INT | NOT NULL **FK → warehouse_locations(location_id)** | Орналастырылған сақтау орны |
| `quantity_received` | INT | NOT NULL CHECK (quantity_received >= 0) | Келген саны |
| `quantity_rejected` | INT | NOT NULL DEFAULT 0 CHECK (quantity_rejected >= 0) | Жарамсыз деп қайтарылған саны |

Кесте деңгейіндегі шектеулер: UNIQUE(receipt_id, product_id), CHECK(quantity_rejected <= quantity_received)

Жазба саны: **969**

### `stock_transfers` — Қоймалар арасындағы тауар ауыстыру құжаттары

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `transfer_id` | INT | **PK**, AUTO_INCREMENT | Ауыстыру идентификаторы |
| `from_warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Жөнелтуші қойма |
| `to_warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Қабылдаушы қойма |
| `requested_by` | INT | NOT NULL **FK → employees(employee_id)** | Сұраныс берген қызметкер |
| `transfer_date` | DATE | NOT NULL | Жөнелту күні |
| `received_date` | DATE | NULL | Қабылдау күні |
| `status` | VARCHAR(20) | NOT NULL DEFAULT 'In Transit' CHECK (status IN ('In Transit','Completed','Cancelled')) | Ауыстыру статусы |
| `notes` | VARCHAR(255) | NULL | Ескертпе |

Кесте деңгейіндегі шектеулер: CHECK(from_warehouse_id <> to_warehouse_id)

Жазба саны: **150**

### `stock_transfer_items` — Ауыстыру құжатының құрамы

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `transfer_item_id` | INT | **PK**, AUTO_INCREMENT | Жол идентификаторы |
| `transfer_id` | INT | NOT NULL **FK → stock_transfers(transfer_id)** ON DELETE CASCADE | Ауыстыру құжаты |
| `product_id` | INT | NOT NULL **FK → products(product_id)** | Тауар |
| `quantity` | INT | NOT NULL CHECK (quantity > 0) | Ауыстырылатын саны |

Кесте деңгейіндегі шектеулер: UNIQUE(transfer_id, product_id)

Жазба саны: **352**

### `inventory_checks` — Инвентаризация (түгендеу) актілері

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `check_id` | INT | **PK**, AUTO_INCREMENT | Инвентаризация идентификаторы |
| `warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Қойма |
| `conducted_by` | INT | NOT NULL **FK → employees(employee_id)** | Жүргізген қызметкер |
| `check_date` | DATE | NOT NULL | Түгендеу күні |
| `status` | VARCHAR(20) | NOT NULL DEFAULT 'Completed' CHECK (status IN ('In Progress','Completed','Cancelled')) | Статусы |
| `notes` | VARCHAR(255) | NULL | Ескертпе |

Жазба саны: **60**

### `inventory_check_items` — Инвентаризация нәтижелері (тауар бойынша)

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `check_item_id` | INT | **PK**, AUTO_INCREMENT | Жол идентификаторы |
| `check_id` | INT | NOT NULL **FK → inventory_checks(check_id)** ON DELETE CASCADE | Инвентаризация актісі |
| `product_id` | INT | NOT NULL **FK → products(product_id)** | Тауар |
| `system_quantity` | INT | NOT NULL CHECK (system_quantity >= 0) | Жүйедегі саны |
| `actual_quantity` | INT | NOT NULL CHECK (actual_quantity >= 0) | Нақты саны |
| `difference` | INT | NOT NULL | Айырма (нақты - жүйе) |

Кесте деңгейіндегі шектеулер: UNIQUE(check_id, product_id), CHECK(difference = actual_quantity - system_quantity)

Жазба саны: **307**

### `stock_movements` — Тауар қозғалысының толық журналы (кіріс, шығыс, ауыстыру, түзету)

| Баған | Түрі | Шектеулер | Сипаттамасы |
|---|---|---|---|
| `movement_id` | INT | **PK**, AUTO_INCREMENT | Қозғалыс идентификаторы |
| `product_id` | INT | NOT NULL **FK → products(product_id)** | Тауар |
| `warehouse_id` | INT | NOT NULL **FK → warehouses(warehouse_id)** | Қойма |
| `movement_type` | VARCHAR(20) | NOT NULL CHECK (movement_type IN ('IN','OUT','TRANSFER_IN','TRANSFER_OUT','ADJUSTMENT_PLUS','ADJUSTMENT_MINUS')) | Қозғалыс түрі |
| `quantity` | INT | NOT NULL CHECK (quantity > 0) | Саны (әрдайым оң) |
| `movement_date` | DATETIME | NOT NULL | Қозғалыс уақыты |
| `reference_type` | VARCHAR(30) | NOT NULL CHECK (reference_type IN ('OPENING_BALANCE','PURCHASE_RECEIPT','TRANSFER','SHIPMENT','INVENTORY_CHECK')) | Негіз құжат түрі |
| `reference_id` | INT | NULL | Негіз құжат нөмірі |
| `performed_by` | INT | NOT NULL **FK → employees(employee_id)** | Орындаған қызметкер |
| `notes` | VARCHAR(255) | NULL | Ескертпе |

Жазба саны: **3339**


## 5. ERD
Қараңыз: `docs/erd.png`.
