# Retail Supply Chain & Warehousing Analytics

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-SQL%20Analysis-336791?logo=postgresql&logoColor=white)
![Status](https://img.shields.io/badge/status-complete-brightgreen)

A SQL analytics project on the procurement and logistics data of **NorthPeak Retail Supply Co.**, a retailer that restocks its stores through regional warehouses. Using PostgreSQL, the project turns six linked tables (11,190 records) into findings for the **Procurement** and **Operations** teams.

Completed as part of the Innomatics Research Labs data analytics programme.

---

## Table of contents

- [Business scenario](#business-scenario)
- [Business objectives](#business-objectives)
- [Dataset](#dataset)
- [Database design](#database-design)
- [Key findings](#key-findings)
- [Business recommendations](#business-recommendations)
- [Data and query notes](#data-and-query-notes)
- [Repository structure](#repository-structure)
- [How to run](#how-to-run)
- [Tech stack](#tech-stack)
- [Team](#team)

---

## Business scenario

NorthPeak Retail Supply Co. runs regional warehouses that keep retail stores stocked by raising purchase orders with external suppliers. Orders are fulfilled through shipments coordinated by logistics staff and a company-owned fleet of vehicles.

As data analysts supporting Operations, our job is to answer two questions:

1. Where and how is procurement demand generated, and what does it cost?
2. How well are orders delivered, and why do some shipments fail?

```
Warehouse → Purchase order (with Supplier) → Shipment → Staff + Vehicle → Delivery status
```

## Business objectives

| # | Objective | Audience | What is analysed |
|---|-----------|----------|------------------|
| 4.1 | Understand Purchase Order Demand | Procurement | Orders by warehouse, supplier, priority, product category and month |
| 4.2 | Understand Warehouse Ordering Behaviour | Operations | Ordering by region and warehouse type, spend and cost per unit |
| 4.3 | Evaluate Shipment Performance | Operations | Delivery status, transit duration, warehouses, vehicles and monthly trends |
| 4.4 | Understand Staff and Vehicle Performance | Operations | Workload, success rate and distance by staff, vehicle and vehicle type |
| 4.5 | Identify Shipment Problems | Operations | Repeat attempts, delays, damage and long-transit patterns |

## Dataset

Six relational tables, **11,190 records** in total. Orders were placed from **Jan 2024 to Aug 2026** (Aug 2026 is a partial month).

| Table | Rows | Columns | Description |
|-------|-----:|--------:|-------------|
| `warehouses` | 30 | 7 | Location, type (Distribution / Regional / Local), storage capacity, region |
| `suppliers` | 150 | 6 | Category, city, reliability rating |
| `vehicles` | 90 | 7 | Vehicle and fuel type, payload, depot warehouse |
| `purchase_orders` | 5,000 | 8 | Product category, priority, quantity, total cost |
| `shipments` | 5,800 | 10 | Status, attempts, distance, transit hours |
| `staff` | 120 | 6 | Rating, employment type, hire date |

Shipment statuses: `Delivered`, `Delayed`, `Damaged`, `In-Transit`.

## Database design

```mermaid
erDiagram
    SUPPLIERS ||--o{ PURCHASE_ORDERS : "serves"
    WAREHOUSES ||--o{ PURCHASE_ORDERS : "raises"
    WAREHOUSES ||--o{ VEHICLES : "depot for"
    PURCHASE_ORDERS ||--o{ SHIPMENTS : "fulfilled by"
    STAFF ||--o{ SHIPMENTS : "handles"
    VEHICLES ||--o{ SHIPMENTS : "carries"
```

| Table | Columns (PK / FK marked) |
|-------|--------------------------|
| `suppliers` | `supplier_id` (PK), supplier_name, city, supplier_category, reliability_rating, contract_since |
| `warehouses` | `warehouse_id` (PK), warehouse_name, city, warehouse_type, storage_capacity_units, region, opened_date |
| `vehicles` | `vehicle_id` (PK), vehicle_type, fuel_type, max_payload_kg, `depot_warehouse_id` (FK), last_service_date, is_active |
| `purchase_orders` | `po_id` (PK), `warehouse_id` (FK), `supplier_id` (FK), order_date, product_category, order_priority, quantity_ordered, total_cost |
| `shipments` | `shipment_id` (PK), `po_id` (FK), `staff_id` (FK), `vehicle_id` (FK), dispatch_date, arrival_date, status, shipment_attempt, distance_km, transit_duration_hrs |
| `staff` | `staff_id` (PK), staff_name, hire_date, rating, employment_type, is_active |

## Key findings

### 4.1 Purchase order demand
- **5,000** purchase orders worth **₹409.37 Cr** (average order value ₹8.19 lakh).
- Order count peaks in **Aug 2025 (199)**; Hyderabad warehouse (W027) has the highest quantity demand (**434,838** units).
- **Bulk orders are 67.7%** of procurement spend (25.7% of orders).
- **Electronics (₹179.71 Cr)** is the highest-spend category; with Furniture it makes up **78.9% of spend from 21% of orders**. Grocery leads on quantity (1.54 million units).
- Spend is well diversified: no supplier exceeds **1.63%** of total spend.

### 4.2 Warehouse ordering behaviour
- **South** leads with **1,858** purchase orders and ₹1.509 billion spend.
- Local warehouses have the highest total spend (₹1.478 billion), but only because there are 16 of 30. Per site, Distribution warehouses spend about **₹29.8 Cr vs ₹9.2 Cr** for Local.
- Hyderabad ordered the most units (434,838) despite 25,000 storage capacity.
- Chandigarh warehouses (W003, W022, W012) have the highest cost per unit (**₹1,041–1,086** vs ₹760 network average).

### 4.3 Shipment performance
- Only **63.6%** of 5,800 shipments were delivered; **33.05%** were delayed or damaged; 1,050 needed more than one attempt.
- Average transit is **27.71 hrs**; the longest shipment took 125 hrs.
- Shipment volume peaks in **Dec 2025 (235)**. Warehouse W001 handles the most shipments (477); W014 has the lowest delivery rate (58.2%).
- Vehicle type and region barely change outcomes (delivery rate 62.7–64.7% across vehicle types; average transit 27.4–27.9 hrs across regions).

### 4.4 Staff and vehicle performance
- 120 staff handle an average of **48.33** shipments each; **E042** handled the most (66).
- Success rates vary widely: **42% to 79%** across staff and **48% to 77%** across vehicles, so individuals and assets matter more than vehicle type.
- Mini Trucks carry the most shipments (**1,739** across 27 vehicles).

### 4.5 Shipment problems
- **1,917** shipments (33.05%) were delayed or damaged.
- **82.1%** of shipments with transit above the 90th percentile (**53 hrs**) were delayed or damaged, versus 33.05% overall. Transit time is the strongest warning signal.
- Failure rate is similar in every distance band (32–35%); shipments above 500 km simply make up 74% of volume.
- Staff rating has almost no relationship with failure rate (r ≈ 0.09).

## Business recommendations

**Procurement**
1. **Control bulk-order costs:** add approval limits and benchmark unit prices before large orders.
2. **Negotiate high-value categories:** use framework contracts and price audits for Electronics and Furniture; review Chandigarh unit costs.
3. **Protect supplier diversity:** about 16.3% of spend goes to suppliers rated below 3.5, so review or replace the weakest.

**Operations**
4. **Plan for peaks and hubs:** orders peak around Aug and Dec, and four hubs (W027, W001, W030, W006) hold 29% of ordered units.
5. **Act early on slow shipments:** alert when a shipment passes 53 hours and review 500 km+ routes and handling.
6. **Balance workload and fix tracking:** share best practice from top staff and vehicles, rebalance loads, and close the 197 stale `In-Transit` records.

## Data and query notes

- **Delivery rate:** the original 4.3 query divides whole numbers, which shows 63.00%. The accurate figure is 3,686 / 5,800 = **63.6%**. Cast to `numeric` or multiply by `100.0` to avoid integer division.
- **Stale in-transit records:** 197 shipments are still `In-Transit` about 560 days after dispatch (at the time of the query), which points to a tracking or data-quality gap.
- **Partial month:** Aug 2026 contains only part of the month, so its totals are lower than other months.
- **Units:** monetary values are in Indian rupees (₹). Objective 4.1 reports in ₹ Cr and 4.2 in ₹ billion (1 billion = 100 Cr).

## Repository structure

```
.
├── Datasets/
│   ├── purchase_orders.csv
│   ├── shipments.csv
│   ├── staff.csv
│   ├── suppliers.csv
│   ├── vehicles.csv
│   └── warehouses.csv
│
├── Diagrams/
│   └── ER Diagram.pgerd
│
├── Documents/
│   ├── Retail_Supply_Chain_Warehousing_Analytics.pptx
│   └── Retail_Supply_Chain_documentation.docx
│
├── SQL Project/
│   ├── PSQLProject.sql
│   ├── 4.1_Understand_Purchase_Order_Demand_Main_Insights.sql
│   ├── 4.2_Understand_Warehouse_Ordering_Behaviour.sql
│   ├── 4.3_Evaluate_Shipment_Performance.sql
│   ├── 4.4_Staff_and_Vehicle_Performance_Analysis.sql
│   └── 4.5_Main_Shipment_Insights.sql
│
├── LICENSE
└── README.md
```

## How to run

1. **Install PostgreSQL** (version 13 or later recommended) and create a database:
   ```sql
   CREATE DATABASE retail_supply_chain;
   ```
2. **Create and load the six tables** (`warehouses`, `suppliers`, `vehicles`, `staff`, `purchase_orders`, `shipments`) from your data files. Load the parent tables first so foreign keys resolve.
3. **Run each analysis script** against the database, for example:
   ```bash
   psql -d retail_supply_chain -f sql/4.1_Understand_Purchase_Order_Demand_Main_Insights.sql
   ```
   Each script has numbered sections with the business question above every query.
4. Open the slide deck in `presentation/` for the business story built from the results.

## Tech stack

- **PostgreSQL**: joins, CTEs, window functions (`SUM() OVER ()`), `FILTER` aggregates, percentiles
- **SQL** for all analysis; results summarised in a PowerPoint presentation

## Team

> Replace with your own details.

| Name | Role | LinkedIn | GitHub |
|------|------|----------|--------|
| Venkata Nithin Inturi | Team Leader | [profile](http://linkedin.com/in/venkata-nithin-inturi/) | [username](https://github.com/Nithininturi) |
| C H Bharghavateja vardhan | Team Member | [profile](http://linkedin.com/in/bharghavateja/) | [username](http://github.com/Bharghava-teja) |

## Acknowledgements

Project guidance and template by [Innomatics Research Labs](https://innomatics.in).
