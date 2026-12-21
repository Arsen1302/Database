# Auto Parts Shop Database — Technical Documentation

## 1. Purpose and scope

This project defines a relational database for an auto parts retailer operating one or more store locations. It models the product catalog, vehicle compatibility, per-store stock, retail sales and payments, and supplier purchasing.

The database is implemented in Oracle SQL. `AUTOPARTS_SHOP_DATABASE.sql` contains the table definitions, example data, a `COMMIT`, and four example reporting queries. The entity relationships are shown in [AUTOPARTS_SHOP_ERD.svg](./AUTOPARTS_SHOP_ERD.svg).

## 2. Technology and conventions

- **Database platform:** Oracle Database.
- **SQL types:** Oracle types such as `NUMBER`, `VARCHAR2`, `CHAR`, and `DATE`.
- **Identifiers:** Primary key values are supplied explicitly. The schema does not define identity columns, sequences, or triggers.
- **Names:** Table and column names use descriptive names with underscores where appropriate.
- **Currency:** Prices and costs use `NUMBER(10, 2)`. The schema does not store a currency code; sample amounts are illustrative and use the shop's local currency.
- **Dates:** Sample date values use Oracle date literals, for example `DATE '2026-10-25'`.

## 3. Entity overview

### People and locations

| Table | Purpose | Key fields |
|---|---|---|
| `Customers` | Optional customer records associated with retail sales. | `Customer_id` (PK); `Email` is unique. |
| `Employees` | Employees who process sales and create purchase orders. | `Employee_id` (PK); `Email` is unique. |
| `Stores` | Retail locations that hold stock, make sales, and receive purchase orders. | `Store_id` (PK). |
| `Suppliers` | Vendors from whom the shop purchases parts. | `Supplier_id` (PK). |

### Product catalog and fitment

| Table | Purpose | Key fields |
|---|---|---|
| `Categories` | Product categories such as filters, brakes, engine, and electrical. | `Category_id` (PK); `Category_name` is unique. |
| `Parts` | Catalog of saleable parts, including SKU, brand, category, price, and cost. | `Part_id` (PK); `SKU` is unique; `Category_id` (FK). |
| `Vehicles` | Vehicle configurations used to determine compatible parts. | `Vehicle_id` (PK); make, model, year, and engine form a unique configuration. |
| `Part_Fitments` | Many-to-many association between parts and compatible vehicles, with optional notes. | Composite PK: (`Part_id`, `Vehicle_id`); both columns are FKs. |

### Inventory, sales, and purchasing

| Table | Purpose | Key fields |
|---|---|---|
| `Inventory` | Quantity and reorder threshold for each part at each store. | Composite PK: (`Store_id`, `Part_id`); both columns are FKs. |
| `Sales` | Sale receipt header, including store, employee, date, optional customer, and status. | `Sale_id` (PK); customer, employee, and store are FKs. |
| `Sale_Items` | Parts and quantities recorded on each sale, with the sale-time unit price and discount. | Composite PK: (`Sale_id`, `Line_number`); sale and part are FKs. |
| `Payments` | One or more payment records associated with a sale. | `Payment_id` (PK); `Sale_id` (FK). |
| `Purchase_Orders` | Supplier order header, including destination store, employee, date, and status. | `Purchase_order_id` (PK); supplier, employee, and store are FKs. |
| `Purchase_Order_Items` | Parts and quantities requested on each purchase order. | Composite PK: (`Purchase_order_id`, `Line_number`); order and part are FKs. |

## 4. Relationships

- A category can contain multiple parts; each part belongs to one category.
- Parts and vehicle configurations have a many-to-many relationship through `Part_Fitments`.
- Stores and parts have a many-to-many relationship through `Inventory`; each inventory row records one part at one store.
- A customer can have multiple sales. A sale may have no customer, which supports guest checkout.
- Each sale is processed by one employee at one store and can contain multiple `Sale_Items`.
- Each sale can have multiple payment records.
- A supplier can have multiple purchase orders. Each purchase order is created by one employee for one destination store and can contain multiple `Purchase_Order_Items`.

Primary and foreign keys enforce row identity and referential integrity. The composite keys prevent duplicate part/vehicle fitments, duplicate store/part inventory rows, and duplicate line numbers within a sale or purchase order.

## 5. Constraints and business rules

The schema includes the following database-level checks:

- Vehicle model years must be between 1900 and 2100.
- Part prices, part costs, and purchase-order item costs cannot be negative.
- Inventory quantity and reorder level cannot be negative.
- Sale item quantities and payment amounts must be greater than zero.
- Sale item discounts must be between 0 and 100 percent.
- Part active status must be `Y` or `N`.
- Sale status must be `COMPLETED`, `REFUNDED`, or `VOID`.
- Purchase-order status must be `ORDERED`, `RECEIVED`, or `CANCELLED`.
- Payment method must be `CASH`, `CARD`, `TRANSFER`, or `GIFT_CARD`.
- Email fields on customers and employees, category names, SKUs, and vehicle configurations have uniqueness constraints.

The `Unit_price` stored in `Sale_Items` is the price captured for the sale line. This preserves the recorded sale price even if the current catalog price in `Parts` changes.

## 6. Included reports

The SQL script ends with four example `SELECT` statements:

1. **Vehicle fitment lookup:** Finds parts matched to a selected make, model, and model year.
2. **Reorder report:** Lists inventory rows whose on-hand quantity is at or below their reorder level.
3. **Completed sale totals:** Calculates each completed receipt total using line quantity, sale-time price, and discount.
4. **Open purchase order details:** Lists ordered (not yet received) purchase order lines with supplier and part information.

These are illustrative queries. They do not create database views or alter data.

## 7. Running the script

1. Connect to an Oracle schema in Oracle SQL Developer or another Oracle SQL client.
2. Use a schema that does not already contain tables with these names. The script does not drop or replace existing objects.
3. Run `AUTOPARTS_SHOP_DATABASE.sql` as a script. It creates the tables in dependency order, inserts sample rows, commits the inserts, and executes the report queries.
4. Review the result sets from the four reports.

The sample identifiers are explicit numeric values. When adding more data, choose unused identifiers or add sequences/identity columns and update the insert strategy as appropriate.

## 8. Sample data

The script contains example customers, employees, suppliers, stores, categories, vehicle configurations, parts, fitments, inventory, sales, payments, and purchase orders. Names and locations use Armenian examples; contact details and prices are sample data and should be replaced before operational use.

## 9. Scope and operational considerations

- The schema stores inventory counts and reorder thresholds, but the script does not include triggers or procedures that automatically decrement stock after sales or increase stock when purchase orders are received. An application or additional database logic must perform and validate those inventory updates.
- Purchase-order and sale status values are constrained, but allowed status transitions are not enforced.
- Payment records are linked to sales, but the schema does not ensure that the sum of payments equals the sale total.
- No tax, shipping, returns workflow, reservations, supplier-specific part catalog, or currency conversion is modeled.
- The schema does not define application users, roles, or grants; access control must be configured separately.
- The sample script is a schema-and-demo-data starter, not a complete point-of-sale or inventory transaction system.

## 10. Repository files

| File | Description |
|---|---|
| `AUTOPARTS_SHOP_DATABASE.sql` | Oracle table definitions, sample data, commit, and report queries. |
| `AUTOPARTS_SHOP_ERD.svg` | Rendered entity relationship diagram. |
| `README.md` | Short project introduction and quick-start notes. |
| `TECHNICAL_DOCUMENTATION.md` | This schema and usage reference. |
