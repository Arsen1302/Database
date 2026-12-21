# Auto Parts Shop Database

An Oracle SQL database project for managing an auto parts retailer. The schema covers customers, employees, suppliers, stores, parts and categories, vehicle fitments, inventory, sales, payments, and supplier purchase orders.

## Database diagram

The diagram uses the same table-card and relationship-line style as the reference project.

![Auto Parts Shop Entity Relationship Diagram](./AUTOPARTS_SHOP_ERD.svg)

## Run

Run `AUTOPARTS_SHOP_DATABASE.sql` in an Oracle database or Oracle SQL Developer worksheet using a schema where these tables do not already exist. The script creates the tables, adds example data, commits the inserts, and runs example reports.

The sample data uses Armenian names, addresses, and phone numbers. Prices are illustrative and are stored as numeric amounts in the shop's local currency.

For the full schema description, relationships, constraints, and operating notes, see [TECHNICAL_DOCUMENTATION.md](./TECHNICAL_DOCUMENTATION.md).

## Included reports

- Find parts compatible with a vehicle
- Identify items at or below their reorder level
- Calculate completed sale totals with line discounts
- Review items on purchase orders that have not yet been received
