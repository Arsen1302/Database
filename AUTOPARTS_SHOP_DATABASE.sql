CREATE TABLE Customers (
    Customer_id NUMBER,
    First_name VARCHAR2(50) NOT NULL,
    Last_name VARCHAR2(50) NOT NULL,
    Email VARCHAR2(255) UNIQUE,
    Phone VARCHAR2(30),
    CONSTRAINT pk_customers PRIMARY KEY (Customer_id)
);

CREATE TABLE Employees (
    Employee_id NUMBER,
    First_name VARCHAR2(50) NOT NULL,
    Last_name VARCHAR2(50) NOT NULL,
    Email VARCHAR2(255) UNIQUE,
    Phone VARCHAR2(30),
    Hire_date DATE NOT NULL,
    CONSTRAINT pk_employees PRIMARY KEY (Employee_id)
);

CREATE TABLE Suppliers (
    Supplier_id NUMBER,
    Supplier_name VARCHAR2(150) NOT NULL,
    Contact_name VARCHAR2(100),
    Email VARCHAR2(255),
    Phone VARCHAR2(30),
    Address VARCHAR2(250),
    CONSTRAINT pk_suppliers PRIMARY KEY (Supplier_id)
);

CREATE TABLE Categories (
    Category_id NUMBER,
    Category_name VARCHAR2(100) NOT NULL UNIQUE,
    Description VARCHAR2(500),
    CONSTRAINT pk_categories PRIMARY KEY (Category_id)
);

CREATE TABLE Stores (
    Store_id NUMBER,
    Store_name VARCHAR2(120) NOT NULL,
    Address VARCHAR2(250) NOT NULL,
    Phone VARCHAR2(30),
    CONSTRAINT pk_stores PRIMARY KEY (Store_id)
);

CREATE TABLE Vehicles (
    Vehicle_id NUMBER,
    Make VARCHAR2(60) NOT NULL,
    Model VARCHAR2(60) NOT NULL,
    Model_year NUMBER(4) NOT NULL,
    Engine VARCHAR2(100),
    CONSTRAINT pk_vehicles PRIMARY KEY (Vehicle_id),
    CONSTRAINT uq_vehicle_configuration UNIQUE (Make, Model, Model_year, Engine),
    CONSTRAINT ck_vehicle_year CHECK (Model_year BETWEEN 1900 AND 2100)
);

CREATE TABLE Parts (
    Part_id NUMBER,
    SKU VARCHAR2(40) NOT NULL UNIQUE,
    Part_name VARCHAR2(150) NOT NULL,
    Brand VARCHAR2(100) NOT NULL,
    Description VARCHAR2(500),
    Category_id NUMBER NOT NULL,
    Unit_price NUMBER(10, 2) NOT NULL,
    Unit_cost NUMBER(10, 2) NOT NULL,
    Is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    CONSTRAINT pk_parts PRIMARY KEY (Part_id),
    CONSTRAINT fk_parts_category FOREIGN KEY (Category_id)
        REFERENCES Categories (Category_id),
    CONSTRAINT ck_parts_price CHECK (Unit_price >= 0),
    CONSTRAINT ck_parts_cost CHECK (Unit_cost >= 0),
    CONSTRAINT ck_parts_active CHECK (Is_active IN ('Y', 'N'))
);

CREATE TABLE Part_Fitments (
    Part_id NUMBER NOT NULL,
    Vehicle_id NUMBER NOT NULL,
    Fitment_notes VARCHAR2(250),
    CONSTRAINT pk_part_fitments PRIMARY KEY (Part_id, Vehicle_id),
    CONSTRAINT fk_fitments_part FOREIGN KEY (Part_id)
        REFERENCES Parts (Part_id),
    CONSTRAINT fk_fitments_vehicle FOREIGN KEY (Vehicle_id)
        REFERENCES Vehicles (Vehicle_id)
);

CREATE TABLE Inventory (
    Store_id NUMBER NOT NULL,
    Part_id NUMBER NOT NULL,
    Quantity_on_hand NUMBER DEFAULT 0 NOT NULL,
    Reorder_level NUMBER DEFAULT 0 NOT NULL,
    CONSTRAINT pk_inventory PRIMARY KEY (Store_id, Part_id),
    CONSTRAINT fk_inventory_store FOREIGN KEY (Store_id)
        REFERENCES Stores (Store_id),
    CONSTRAINT fk_inventory_part FOREIGN KEY (Part_id)
        REFERENCES Parts (Part_id),
    CONSTRAINT ck_inventory_quantity CHECK (Quantity_on_hand >= 0),
    CONSTRAINT ck_inventory_reorder CHECK (Reorder_level >= 0)
);

CREATE TABLE Sales (
    Sale_id NUMBER,
    Customer_id NUMBER,
    Employee_id NUMBER NOT NULL,
    Store_id NUMBER NOT NULL,
    Sale_date DATE DEFAULT SYSDATE NOT NULL,
    Status VARCHAR2(20) DEFAULT 'COMPLETED' NOT NULL,
    CONSTRAINT pk_sales PRIMARY KEY (Sale_id),
    CONSTRAINT fk_sales_customer FOREIGN KEY (Customer_id)
        REFERENCES Customers (Customer_id),
    CONSTRAINT fk_sales_employee FOREIGN KEY (Employee_id)
        REFERENCES Employees (Employee_id),
    CONSTRAINT fk_sales_store FOREIGN KEY (Store_id)
        REFERENCES Stores (Store_id),
    CONSTRAINT ck_sales_status CHECK (Status IN ('COMPLETED', 'REFUNDED', 'VOID'))
);

CREATE TABLE Sale_Items (
    Sale_id NUMBER NOT NULL,
    Line_number NUMBER NOT NULL,
    Part_id NUMBER NOT NULL,
    Quantity NUMBER NOT NULL,
    Unit_price NUMBER(10, 2) NOT NULL,
    Discount_percent NUMBER(5, 2) DEFAULT 0 NOT NULL,
    CONSTRAINT pk_sale_items PRIMARY KEY (Sale_id, Line_number),
    CONSTRAINT fk_sale_items_sale FOREIGN KEY (Sale_id)
        REFERENCES Sales (Sale_id),
    CONSTRAINT fk_sale_items_part FOREIGN KEY (Part_id)
        REFERENCES Parts (Part_id),
    CONSTRAINT ck_sale_items_quantity CHECK (Quantity > 0),
    CONSTRAINT ck_sale_items_price CHECK (Unit_price >= 0),
    CONSTRAINT ck_sale_items_discount CHECK (Discount_percent BETWEEN 0 AND 100)
);

CREATE TABLE Payments (
    Payment_id NUMBER,
    Sale_id NUMBER NOT NULL,
    Payment_date DATE DEFAULT SYSDATE NOT NULL,
    Payment_method VARCHAR2(20) NOT NULL,
    Amount NUMBER(10, 2) NOT NULL,
    CONSTRAINT pk_payments PRIMARY KEY (Payment_id),
    CONSTRAINT fk_payments_sale FOREIGN KEY (Sale_id)
        REFERENCES Sales (Sale_id),
    CONSTRAINT ck_payments_method CHECK (
        Payment_method IN ('CASH', 'CARD', 'TRANSFER', 'GIFT_CARD')
    ),
    CONSTRAINT ck_payments_amount CHECK (Amount > 0)
);

CREATE TABLE Purchase_Orders (
    Purchase_order_id NUMBER,
    Supplier_id NUMBER NOT NULL,
    Employee_id NUMBER NOT NULL,
    Store_id NUMBER NOT NULL,
    Order_date DATE DEFAULT SYSDATE NOT NULL,
    Status VARCHAR2(20) DEFAULT 'ORDERED' NOT NULL,
    CONSTRAINT pk_purchase_orders PRIMARY KEY (Purchase_order_id),
    CONSTRAINT fk_po_supplier FOREIGN KEY (Supplier_id)
        REFERENCES Suppliers (Supplier_id),
    CONSTRAINT fk_po_employee FOREIGN KEY (Employee_id)
        REFERENCES Employees (Employee_id),
    CONSTRAINT fk_po_store FOREIGN KEY (Store_id)
        REFERENCES Stores (Store_id),
    CONSTRAINT ck_po_status CHECK (
        Status IN ('ORDERED', 'RECEIVED', 'CANCELLED')
    )
);

CREATE TABLE Purchase_Order_Items (
    Purchase_order_id NUMBER NOT NULL,
    Line_number NUMBER NOT NULL,
    Part_id NUMBER NOT NULL,
    Quantity NUMBER NOT NULL,
    Unit_cost NUMBER(10, 2) NOT NULL,
    CONSTRAINT pk_purchase_order_items PRIMARY KEY (Purchase_order_id, Line_number),
    CONSTRAINT fk_poi_order FOREIGN KEY (Purchase_order_id)
        REFERENCES Purchase_Orders (Purchase_order_id),
    CONSTRAINT fk_poi_part FOREIGN KEY (Part_id)
        REFERENCES Parts (Part_id),
    CONSTRAINT ck_poi_quantity CHECK (Quantity > 0),
    CONSTRAINT ck_poi_cost CHECK (Unit_cost >= 0)
);

INSERT INTO Customers (Customer_id, First_name, Last_name, Email, Phone)
VALUES (1, 'Arman', 'Hakobyan', 'arman.hakobyan@example.com', '+374 91 123456');
INSERT INTO Customers (Customer_id, First_name, Last_name, Email, Phone)
VALUES (2, 'Ani', 'Petrosyan', 'ani.petrosyan@example.com', '+374 99 234567');
INSERT INTO Customers (Customer_id, First_name, Last_name, Email, Phone)
VALUES (3, 'David', 'Sargsyan', 'david.sargsyan@example.com', '+374 77 345678');

INSERT INTO Employees (Employee_id, First_name, Last_name, Email, Phone, Hire_date)
VALUES (1, 'Mariam', 'Avetisyan', 'mariam@autoparts.example', '+374 10 111111', DATE '2022-03-14');
INSERT INTO Employees (Employee_id, First_name, Last_name, Email, Phone, Hire_date)
VALUES (2, 'Gor', 'Grigoryan', 'gor@autoparts.example', '+374 10 222222', DATE '2023-06-01');

INSERT INTO Suppliers (Supplier_id, Supplier_name, Contact_name, Email, Phone, Address)
VALUES (1, 'RoadPro Distribution', 'Narek Melikyan', 'orders@roadpro.example', '+374 10 555111', '12 Arshakunyats Ave, Yerevan');
INSERT INTO Suppliers (Supplier_id, Supplier_name, Contact_name, Email, Phone, Address)
VALUES (2, 'AutoLine Wholesale', 'Lilit Martirosyan', 'sales@autoline.example', '+374 10 555222', '48 Komitas Ave, Yerevan');

INSERT INTO Categories (Category_id, Category_name, Description)
VALUES (1, 'Filters', 'Oil, air, cabin, and fuel filters');
INSERT INTO Categories (Category_id, Category_name, Description)
VALUES (2, 'Brakes', 'Brake pads, discs, and related parts');
INSERT INTO Categories (Category_id, Category_name, Description)
VALUES (3, 'Engine', 'Engine service and replacement parts');
INSERT INTO Categories (Category_id, Category_name, Description)
VALUES (4, 'Electrical', 'Batteries, bulbs, and electrical components');

INSERT INTO Stores (Store_id, Store_name, Address, Phone)
VALUES (1, 'Yerevan Central', '18 Tigran Mets Ave, Yerevan', '+374 10 600100');
INSERT INTO Stores (Store_id, Store_name, Address, Phone)
VALUES (2, 'Arabkir Branch', '7 Mamikonyants St, Yerevan', '+374 10 600200');

INSERT INTO Vehicles (Vehicle_id, Make, Model, Model_year, Engine)
VALUES (1, 'Toyota', 'Corolla', 2018, '1.8L 2ZR-FE');
INSERT INTO Vehicles (Vehicle_id, Make, Model, Model_year, Engine)
VALUES (2, 'Toyota', 'Camry', 2020, '2.5L A25A-FKS');
INSERT INTO Vehicles (Vehicle_id, Make, Model, Model_year, Engine)
VALUES (3, 'Honda', 'Civic', 2019, '2.0L K20C2');
INSERT INTO Vehicles (Vehicle_id, Make, Model, Model_year, Engine)
VALUES (4, 'Hyundai', 'Elantra', 2017, '2.0L G4NA');
INSERT INTO Vehicles (Vehicle_id, Make, Model, Model_year, Engine)
VALUES (5, 'Toyota', 'Corolla', 2020, '1.8L 2ZR-FAE');

INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (1, 'FLT-TOY-001', 'Oil Filter', 'Denso', 'Spin-on engine oil filter', 1, 4500, 2800);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (2, 'FLT-AIR-002', 'Engine Air Filter', 'Bosch', 'Panel air filter', 1, 7000, 4300);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (3, 'BRK-PAD-003', 'Front Brake Pad Set', 'Akebono', 'Ceramic front brake pads, one axle set', 2, 32000, 21500);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (4, 'BRK-DISC-004', 'Front Brake Disc', 'Brembo', 'Vented front brake rotor', 2, 28000, 19000);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (5, 'ENG-PLG-005', 'Spark Plug', 'NGK', 'Iridium spark plug, single', 3, 6500, 3900);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (6, 'FLT-CAB-006', 'Cabin Air Filter', 'Mann-Filter', 'Cabin pollen filter', 1, 8500, 5200);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (7, 'ELC-BAT-007', 'Car Battery 60Ah', 'Varta', '12V maintenance-free battery', 4, 52000, 41000);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (8, 'ENG-BELT-008', 'Serpentine Belt', 'Gates', 'Accessory drive belt', 3, 14500, 9000);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (9, 'BRK-PAD-009', 'Rear Brake Pad Set', 'Bosch', 'Rear brake pads, one axle set', 2, 26000, 17000);
INSERT INTO Parts (Part_id, SKU, Part_name, Brand, Description, Category_id, Unit_price, Unit_cost)
VALUES (10, 'ELC-BULB-010', 'Headlight Bulb H7', 'Philips', 'Halogen headlight bulb, single', 4, 5000, 2900);

INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (1, 1, 'Check engine configuration before installation');
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (1, 5, 'Check engine configuration before installation');
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (2, 1, NULL);
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (2, 5, NULL);
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (3, 1, 'Front axle');
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (3, 2, 'Front axle');
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (4, 1, 'Front axle');
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (5, 3, 'Four plugs required per vehicle');
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (6, 2, NULL);
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (6, 4, NULL);
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (7, 1, 'Verify dimensions and terminal layout');
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (8, 4, NULL);
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (9, 3, 'Rear axle');
INSERT INTO Part_Fitments (Part_id, Vehicle_id, Fitment_notes) VALUES (10, 2, 'Confirm bulb type for trim');

INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (1, 1, 24, 8);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (1, 2, 12, 5);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (1, 3, 6, 4);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (1, 4, 3, 4);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (1, 5, 30, 12);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (1, 6, 9, 5);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (1, 7, 2, 3);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (1, 8, 7, 3);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (2, 1, 10, 5);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (2, 3, 5, 3);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (2, 6, 2, 4);
INSERT INTO Inventory (Store_id, Part_id, Quantity_on_hand, Reorder_level) VALUES (2, 10, 15, 6);

INSERT INTO Sales (Sale_id, Customer_id, Employee_id, Store_id, Sale_date, Status)
VALUES (1, 1, 1, 1, DATE '2026-10-25', 'COMPLETED');
INSERT INTO Sales (Sale_id, Customer_id, Employee_id, Store_id, Sale_date, Status)
VALUES (2, 2, 2, 1, DATE '2026-10-26', 'COMPLETED');
INSERT INTO Sales (Sale_id, Customer_id, Employee_id, Store_id, Sale_date, Status)
VALUES (3, NULL, 1, 2, DATE '2026-10-27', 'COMPLETED');

INSERT INTO Sale_Items (Sale_id, Line_number, Part_id, Quantity, Unit_price, Discount_percent)
VALUES (1, 1, 1, 1, 4500, 0);
INSERT INTO Sale_Items (Sale_id, Line_number, Part_id, Quantity, Unit_price, Discount_percent)
VALUES (1, 2, 2, 1, 7000, 0);
INSERT INTO Sale_Items (Sale_id, Line_number, Part_id, Quantity, Unit_price, Discount_percent)
VALUES (2, 1, 3, 1, 32000, 5);
INSERT INTO Sale_Items (Sale_id, Line_number, Part_id, Quantity, Unit_price, Discount_percent)
VALUES (2, 2, 5, 4, 6500, 0);
INSERT INTO Sale_Items (Sale_id, Line_number, Part_id, Quantity, Unit_price, Discount_percent)
VALUES (3, 1, 10, 2, 5000, 0);

INSERT INTO Payments (Payment_id, Sale_id, Payment_date, Payment_method, Amount)
VALUES (1, 1, DATE '2026-10-25', 'CARD', 11500);
INSERT INTO Payments (Payment_id, Sale_id, Payment_date, Payment_method, Amount)
VALUES (2, 2, DATE '2026-10-26', 'CASH', 56400);
INSERT INTO Payments (Payment_id, Sale_id, Payment_date, Payment_method, Amount)
VALUES (3, 3, DATE '2026-10-27', 'CARD', 10000);

INSERT INTO Purchase_Orders (Purchase_order_id, Supplier_id, Employee_id, Store_id, Order_date, Status)
VALUES (1, 1, 2, 1, DATE '2026-10-20', 'RECEIVED');
INSERT INTO Purchase_Orders (Purchase_order_id, Supplier_id, Employee_id, Store_id, Order_date, Status)
VALUES (2, 2, 1, 2, DATE '2026-10-28', 'ORDERED');

INSERT INTO Purchase_Order_Items (Purchase_order_id, Line_number, Part_id, Quantity, Unit_cost)
VALUES (1, 1, 1, 20, 2700);
INSERT INTO Purchase_Order_Items (Purchase_order_id, Line_number, Part_id, Quantity, Unit_cost)
VALUES (1, 2, 3, 8, 20500);
INSERT INTO Purchase_Order_Items (Purchase_order_id, Line_number, Part_id, Quantity, Unit_cost)
VALUES (2, 1, 7, 5, 40000);
INSERT INTO Purchase_Order_Items (Purchase_order_id, Line_number, Part_id, Quantity, Unit_cost)
VALUES (2, 2, 6, 10, 5000);

COMMIT;

SELECT p.SKU, p.Part_name, p.Brand, p.Unit_price, pf.Fitment_notes
FROM Parts p
JOIN Part_Fitments pf ON pf.Part_id = p.Part_id
JOIN Vehicles v ON v.Vehicle_id = pf.Vehicle_id
WHERE v.Make = 'Toyota'
  AND v.Model = 'Corolla'
  AND v.Model_year = 2018
ORDER BY p.Part_name;

SELECT s.Store_name, p.SKU, p.Part_name, i.Quantity_on_hand, i.Reorder_level
FROM Inventory i
JOIN Stores s ON s.Store_id = i.Store_id
JOIN Parts p ON p.Part_id = i.Part_id
WHERE i.Quantity_on_hand <= i.Reorder_level
ORDER BY s.Store_name, p.Part_name;

SELECT s.Sale_id,
       s.Sale_date,
       c.First_name || ' ' || c.Last_name AS Customer_name,
       SUM(si.Quantity * si.Unit_price * (1 - si.Discount_percent / 100)) AS Sale_total
FROM Sales s
LEFT JOIN Customers c ON c.Customer_id = s.Customer_id
JOIN Sale_Items si ON si.Sale_id = s.Sale_id
WHERE s.Status = 'COMPLETED'
GROUP BY s.Sale_id, s.Sale_date, c.First_name, c.Last_name
ORDER BY s.Sale_date;

SELECT po.Purchase_order_id,
       sup.Supplier_name,
       p.SKU,
       p.Part_name,
       poi.Quantity,
       poi.Unit_cost
FROM Purchase_Orders po
JOIN Suppliers sup ON sup.Supplier_id = po.Supplier_id
JOIN Purchase_Order_Items poi ON poi.Purchase_order_id = po.Purchase_order_id
JOIN Parts p ON p.Part_id = poi.Part_id
WHERE po.Status = 'ORDERED'
ORDER BY po.Order_date, po.Purchase_order_id, poi.Line_number;
