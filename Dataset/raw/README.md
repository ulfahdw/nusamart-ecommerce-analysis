# NusaMart Commerce — SQL & Power BI Portfolio Dataset

## Business scenario
NusaMart Commerce is an Indonesian omnichannel retail and e-commerce business.
It sells products through a website, mobile app, marketplaces, and physical stores.
Management wants to understand sales performance, customer behavior, product profitability,
payment behavior, fulfillment speed, branch performance, supplier quality, and customer satisfaction.

## Dataset scope
- Period: 2024-01-01 to 2025-12-31
- Core relational tables: 10
- Core rows: 10,012
- Currency: Indonesian Rupiah (IDR)
- Dates: ISO format YYYY-MM-DD
- Encoding: UTF-8 with BOM, compatible with Excel/MySQL import tools

## Core tables
1. customers.csv — 500 rows
2. categories.csv — 8 rows
3. suppliers.csv — 20 rows
4. products.csv — 150 rows
5. branches.csv — 10 rows
6. employees.csv — 24 rows
7. orders.csv — 2,000 rows
8. order_items.csv — 4,200 rows
9. payments.csv — 2,100 rows
10. reviews.csv — 1,000 rows

## Suggested analysis areas
- Revenue, net sales, cost, gross profit, and margin
- Month-over-month and year-over-year growth
- Product/category/supplier performance
- Customer segmentation and repeat purchase behavior
- Payment success rate and DATEDIFF(order_date, payment_date)
- Shipping and delivery duration
- Branch, island, employee, and channel performance
- Return/cancellation patterns
- Promotion and discount effectiveness
- Review score and operational-performance relationships

## Data-quality challenge
The data deliberately contains a small number of realistic issues:
- Missing values
- Leading/trailing spaces
- Case and naming inconsistencies
- Duplicate business keys
- Invalid date sequences
- Invalid quantities or rating ranges
- Recorded totals and payment amounts that need validation

The exact row locations are not listed, so the cleaning stage remains a genuine analyst exercise.
Primary and foreign-key IDs remain valid so the files can still be loaded relationally.

## Recommended import order
categories → suppliers → branches → customers → employees → products →
orders → order_items → payments → reviews

## Supporting files
- data_dictionary.csv
- relationships.csv
- mysql_create_schema.sql
- portfolio_business_brief.md
- dataset_manifest.csv
