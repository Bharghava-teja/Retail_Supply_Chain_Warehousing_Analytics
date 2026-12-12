-- create a Database
create database NorthPeak_Retail_db;

-- creating tables using ER diagram
-- 1. Suppliers Table
CREATE TABLE suppliers (
    supplier_id VARCHAR(10) PRIMARY KEY,
    supplier_name VARCHAR(100),
    city VARCHAR(50),
    supplier_category VARCHAR(20), -- Truncated in diagram; defaulted to 20
    reliability_rating DECIMAL(3,2),
    contract_since DATE
);

-- 2. Warehouses Table
CREATE TABLE warehouses (
    warehouse_id VARCHAR(10) PRIMARY KEY,
    warehouse_name VARCHAR(100), -- Truncated in diagram; defaulted to 100
    city VARCHAR(50),
    warehouse_type VARCHAR(20),
    storage_capacity_units INT,
    region VARCHAR(20),
    opened_date DATE
);

-- 3. Staff Table
CREATE TABLE staff (
    staff_id VARCHAR(10) PRIMARY KEY,
    staff_name VARCHAR(100),
    hire_date DATE,
    rating DECIMAL(3,2),
    employment_type VARCHAR(20), -- Truncated in diagram; defaulted to 20
    is_active VARCHAR(3)
);

-- 4. Vehicles Table
CREATE TABLE vehicles (
    vehicle_id VARCHAR(10) PRIMARY KEY,
    vehicle_type VARCHAR(20),
    fuel_type VARCHAR(20),
    max_payload_kg DECIMAL(8,2),
    depot_warehouse_id VARCHAR(10), -- Truncated in diagram; matched to warehouses.warehouse_id
    last_service_date DATE,
    is_active VARCHAR(3),
    CONSTRAINT fk_vehicles_warehouse 
        FOREIGN KEY (depot_warehouse_id) REFERENCES warehouses(warehouse_id)
);

-- 5. Purchase Orders Table
CREATE TABLE purchase_orders (
    po_id VARCHAR(20) PRIMARY KEY,
    warehouse_id VARCHAR(10),
    supplier_id VARCHAR(10),
    order_date DATE,
    product_category VARCHAR(30),
    order_priority VARCHAR(10),
    quantity_ordered INT,
    total_cost DECIMAL(12,2),
    CONSTRAINT fk_po_warehouse 
        FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id),
    CONSTRAINT fk_po_supplier 
        FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- 6. Shipments Table
CREATE TABLE shipments (
    shipment_id VARCHAR(20) PRIMARY KEY,
    po_id VARCHAR(20),
    staff_id VARCHAR(10),
    vehicle_id VARCHAR(10),
    dispatch_date DATE,
    arrival_date DATE,
    status VARCHAR(20),
    shipment_attempt SMALLINT, -- Converted from MySQL TINYINT to PostgreSQL SMALLINT
    distance_km DECIMAL(6,2),
    transit_duration_hrs INT,
    CONSTRAINT fk_shipments_po 
        FOREIGN KEY (po_id) REFERENCES purchase_orders(po_id),
    CONSTRAINT fk_shipments_staff 
        FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
    CONSTRAINT fk_shipments_vehicle 
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id)
);
--data import and check
-- sanity check
select * from warehouses;
select * from suppliers;
select * from purchase_orders;
select * from vehicles;
select * from staff;
select * from shipments;

-- Basic Analysis / Data Exploration
-- 1. What is the total number of warehouses?
select count(*) as total_warehouses from warehouses; -- 30

-- 2. What is the total number of purchase orders?
select count(*) as total_purchase_orders from purchase_orders; -- 5000

-- 3. What is the total number of shipments?
select count(*) as total_shipments from shipments; -- 5800

-- 4. What are the different product categories ordered?
select distinct product_category from purchase_orders;
-- "Grocery"
-- "Furniture"
-- "Electronics"
-- "Home & Kitchen"
-- "Apparel"
-- "Stationery"
-- "Personal Care"

-- 5. How many staff members are currently active?
select count(*) from staff where is_active = 'Yes'; -- 105

-- 6. What are the different vehicle types in the fleet?
select distinct vehicle_type from vehicles;
-- "Trailer"
-- "Mini Truck"
-- "Container Truck"
-- "Refrigerated Truck"

-- 7. What is the total cost of all purchase orders?
select sum(total_cost) as total_cost from purchase_orders; --4093689531.08

-- 8. What is the average quantity ordered per purchase order?
select round(avg(quantity_ordered),2) from purchase_orders; -- 1077.91



-- Sprint 4: Objective-Based Analysis
-- 4.1 Understand Purchase Order Demand
-- find the which categeory is highest sale
select product_category,count(*) from purchase_orders
group by product_category
order by count(*) desc;
-- "Grocery"	1406
-- "Apparel"	887
-- "Electronics"	720
-- "Home & Kitchen"	699
-- "Personal Care"	595
-- "Stationery"	364
-- "Furniture"	329

--most demand acorss products category
-- "Grocery"	1406

-- demand concentration acorss warehouses
select w.warehouse_id, w.warehouse_name, w.region, count(p.po_id) as total_orders,sum(p.quantity_ordered)as total_quantity
from purchase_orders p inner join warehouses w on p.warehouse_id = w.warehouse_id
group by w.warehouse_id
order by sum(p.quantity_ordered) desc;

-- 4.2 Understand Warehouse Ordering Behaviour
-- Which warehouses have placed the highest number of purchase orders?
select w.warehouse_id,w.warehouse_name, w.region, count(p.*) as no_purchase_order
from purchase_orders p inner join warehouses w on p.warehouse_id = w.warehouse_id
group by w.warehouse_id
order by no_purchase_order desc;
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	"South"	399

-- Which warehouses have the highest total procurement spending?
select w.warehouse_id,w.warehouse_name, w.region, sum(p.total_cost) as total_costs
from purchase_orders p inner join warehouses w on p.warehouse_id = w.warehouse_id
group by w.warehouse_id
order by sum(p.total_cost) desc;
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"South"	357193289.11


-- Which warehouses have ordered the highest quantities?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.region,
    SUM(p.quantity_ordered) AS total_quantity
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    w.region
ORDER BY total_quantity DESC;
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"South"	434838

-- What is the average purchase order value for each warehouse?
select w.warehouse_id,w.warehouse_name, w.region, round(avg(p.total_cost),2) as avg_costs
from purchase_orders p inner join warehouses w on p.warehouse_id = w.warehouse_id
group by w.warehouse_id
order by avg_costs desc;
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	"North"	1198597.82

-- Which warehouses have the lowest procurement activity?
select w.warehouse_id,w.warehouse_name, w.region, count(p.*) as no_purchase_order
from purchase_orders p inner join warehouses w on p.warehouse_id = w.warehouse_id
group by w.warehouse_id
order by no_purchase_order;
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	"East"	77




-- Which product categories are ordered most frequently?
select product_category, count(*) as most_frequently
from purchase_orders
group by product_category
order by most_frequently desc;
-- "Grocery"	1406

-- Which product categories account for the highest procurement spending?
SELECT
    product_category,
    SUM(total_cost) AS total_procurement_spending
FROM purchase_orders
GROUP BY product_category
ORDER BY total_procurement_spending DESC;
-- "Electronics"	1797127739.93

-- Which warehouses purchase the highest quantities in each product category?
WITH warehouse_category AS (
    SELECT
        w.warehouse_id,
        w.warehouse_name,
        p.product_category,
        SUM(p.quantity_ordered) AS total_quantity
    FROM purchase_orders p
    JOIN warehouses w
        ON p.warehouse_id = w.warehouse_id
    GROUP BY
        w.warehouse_id,
        w.warehouse_name,
        p.product_category
),
ranked AS (
    SELECT *,
        RANK() OVER (
            PARTITION BY product_category
            ORDER BY total_quantity DESC
        ) AS rnk
    FROM warehouse_category
)
SELECT *
FROM ranked
WHERE rnk = 1
ORDER BY product_category;
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"Apparel"	75444	1
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"Electronics"	85475	1
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	"Furniture"	26775	1
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	"Grocery"	117068	1
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	"Home & Kitchen"	81682	1
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"Personal Care"	54066	1
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	"Stationery"	42258	1

-- 6. Which warehouses spend the most on individual product categories?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    p.product_category,
    SUM(p.total_cost) AS total_category_spending
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    p.product_category
ORDER BY
    p.product_category,
    total_category_spending DESC;
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"Apparel"	24261324.19
"W027"	"NorthPeak Hyderabad Distribution Warehouse"	"Electronics"	193328178.31
"W006"	"NorthPeak Mumbai Distribution Warehouse"	"Furniture"	99706608.25
"W030"	"NorthPeak Lucknow Distribution Warehouse"	"Grocery"	7285886.37
"W001"	"NorthPeak Kochi Distribution Warehouse"	"Home & Kitchen"	41047651.66
"W027"	"NorthPeak Hyderabad Distribution Warehouse"	"Personal Care"	7737001.74
"W006"	"NorthPeak Mumbai Distribution Warehouse"	"Stationery"	1953906.17




-- 10. Which suppliers receive the highest number of purchase orders?
SELECT
    s.supplier_id,
    s.supplier_name,
    COUNT(p.po_id) AS total_purchase_orders
FROM purchase_orders p
JOIN suppliers s
    ON p.supplier_id = s.supplier_id
GROUP BY
    s.supplier_id,
    s.supplier_name
ORDER BY total_purchase_orders DESC;
-- "SUP0040"	"Baker Inc"	50
-- "SUP0047"	"Lee and Sons"	48
-- "SUP0124"	"Walters LLC"	46
-- "SUP0054"	"Castillo-Collins"	46
-- "SUP0035"	"Ware-Fuentes"	46
-- "SUP0083"	"Downs-Lee"	46
-- "SUP0020"	"Lynch-Jones"	46
-- "SUP0140"	"Haas LLC"	45
-- "SUP0073"	"Cooper, Day and Davenport"	44
-- "SUP0106"	"Prince and Sons"	42
-- "SUP0101"	"Mcdowell, Dunlap and Green"	42
-- "SUP0121"	"Duncan, Graves and Davis"	41
-- "SUP0074"	"Browning Ltd"	41
-- "SUP0109"	"Cisneros, Sanders and Freeman"	41
-- "SUP0017"	"Hale and Sons"	41
-- "SUP0063"	"Fields-Austin"	41
-- "SUP0091"	"Franklin and Sons"	41
-- "SUP0061"	"Odonnell-Kelly"	40
-- "SUP0103"	"Martinez-Ramos"	40
-- "SUP0026"	"Duffy Group"	40
-- "SUP0007"	"Mccoy PLC"	40
-- "SUP0117"	"Baker Inc"	40
-- "SUP0078"	"Moore, Kaiser and Johnson"	39
-- "SUP0105"	"Lewis LLC"	39
-- "SUP0099"	"Hunt, Schwartz and Chavez"	39
-- "SUP0147"	"George-Schwartz"	39
-- "SUP0122"	"Marsh and Sons"	38
-- "SUP0072"	"Galloway, Bishop and Smith"	38
-- "SUP0087"	"Brown Ltd"	38
-- "SUP0107"	"Schneider, Diaz and King"	38
-- "SUP0018"	"Andrews PLC"	38
-- "SUP0144"	"Garrett LLC"	37
-- "SUP0032"	"Rodgers Group"	37
-- "SUP0082"	"Santos, Rose and Peck"	37
-- "SUP0112"	"Bowen Inc"	37
-- "SUP0011"	"Duncan PLC"	37
-- "SUP0002"	"Jones PLC"	37
-- "SUP0023"	"Duran PLC"	37
-- "SUP0062"	"Patel PLC"	37
-- "SUP0118"	"Nelson and Sons"	37
-- "SUP0141"	"Collier Ltd"	37
-- "SUP0131"	"Williams-Harris"	37
-- "SUP0119"	"Atkinson-Lowe"	37
-- "SUP0136"	"Arnold, Lopez and Wells"	36
-- "SUP0097"	"Wolf Inc"	36
-- "SUP0080"	"Baird, Sandoval and Bell"	36
-- "SUP0004"	"Lewis, Miller and Barnes"	36
-- "SUP0014"	"Brown, Harris and Becker"	36
-- "SUP0005"	"Davis Group"	36
-- "SUP0075"	"Woods and Sons"	36
-- "SUP0076"	"Mccormick-Cook"	36
-- "SUP0115"	"Phillips, Yu and Rodriguez"	36
-- "SUP0113"	"Spencer-Alexander"	36
-- "SUP0001"	"Gould-Foster"	36
-- "SUP0022"	"Fisher-Hayden"	35
-- "SUP0009"	"Cherry Inc"	35
-- "SUP0134"	"Thompson, Reed and Smith"	35
-- "SUP0060"	"Boyer, Horton and Green"	35
-- "SUP0033"	"Rangel-Crawford"	35
-- "SUP0114"	"Cruz PLC"	35
-- "SUP0029"	"Cruz, Barnett and Johnson"	35
-- "SUP0079"	"Stein, Drake and Thomas"	35
-- "SUP0069"	"Friedman-Diaz"	34
-- "SUP0132"	"Fuller-Schmidt"	34
-- "SUP0150"	"Kaufman-Payne"	34
-- "SUP0102"	"Orozco, Harris and West"	34
-- "SUP0008"	"Ray Group"	34
-- "SUP0095"	"Brown, Lee and Williams"	34
-- "SUP0025"	"Riley-Bryant"	34
-- "SUP0098"	"Nguyen-Mcpherson"	34
-- "SUP0015"	"Waters-Owens"	34
-- "SUP0028"	"Lane, Maldonado and Griffin"	34
-- "SUP0034"	"Cole PLC"	34
-- "SUP0012"	"White, Perkins and Fowler"	33
-- "SUP0145"	"Martin-Miller"	33
-- "SUP0021"	"Barnes, Sherman and Hernandez"	33
-- "SUP0058"	"Thomas-Daniels"	33
-- "SUP0143"	"Hood Inc"	33
-- "SUP0024"	"Peterson-Bell"	33
-- "SUP0071"	"Morgan Group"	33
-- "SUP0120"	"Sullivan-Herrera"	33
-- "SUP0116"	"Bonilla Inc"	32
-- "SUP0013"	"Davis-Joseph"	32
-- "SUP0065"	"Pratt, Gonzalez and Vasquez"	32
-- "SUP0100"	"Aguirre, Romero and Wright"	32
-- "SUP0055"	"Garcia LLC"	32
-- "SUP0135"	"Johnson-Smith"	32
-- "SUP0139"	"Waller-Parker"	32
-- "SUP0110"	"Wall, Martin and Reynolds"	32
-- "SUP0056"	"Baker, Poole and Martin"	32
-- "SUP0096"	"Romero PLC"	31
-- "SUP0010"	"Garrison, Roberts and Thomas"	31
-- "SUP0137"	"Rodriguez-Fuentes"	31
-- "SUP0142"	"Fields, Sullivan and Bailey"	31
-- "SUP0085"	"Mason-Gallagher"	31
-- "SUP0044"	"Lam-Deleon"	31
-- "SUP0138"	"Douglas-Gardner"	31
-- "SUP0006"	"Serrano Inc"	31
-- "SUP0039"	"Smith PLC"	30
-- "SUP0089"	"Fisher, Hardin and Shaw"	30
-- "SUP0048"	"Martin-Peterson"	30
-- "SUP0130"	"Hurley and Sons"	30
-- "SUP0127"	"Smith-Gamble"	30
-- "SUP0052"	"Walters LLC"	30
-- "SUP0042"	"Knight, Benton and Vaughn"	30
-- "SUP0092"	"Thomas PLC"	30
-- "SUP0045"	"Yates, Long and Ross"	30
-- "SUP0128"	"Mcintosh-Adams"	30
-- "SUP0094"	"Peters, Mueller and Rodriguez"	30
-- "SUP0037"	"Rosario-Hernandez"	29
-- "SUP0125"	"Franklin and Sons"	29
-- "SUP0081"	"Kelley, Smith and Lloyd"	29
-- "SUP0041"	"Barnes LLC"	29
-- "SUP0070"	"Garcia Group"	29
-- "SUP0030"	"Kelly-Carr"	29
-- "SUP0068"	"West-Giles"	29
-- "SUP0146"	"Harrell-Lambert"	29
-- "SUP0050"	"Herrera LLC"	29
-- "SUP0108"	"Ponce and Sons"	29
-- "SUP0067"	"Lee-Jacobs"	29
-- "SUP0043"	"Clements, Pena and Singh"	29
-- "SUP0019"	"Golden-Blair"	29
-- "SUP0093"	"Martinez, Brown and Fleming"	28
-- "SUP0126"	"Baker Inc"	28
-- "SUP0053"	"Diaz, Martinez and Sweeney"	28
-- "SUP0059"	"Chang LLC"	28
-- "SUP0088"	"Hurst-Bates"	28
-- "SUP0086"	"Green-Barnes"	27
-- "SUP0003"	"Diaz Inc"	27
-- "SUP0104"	"Lambert Group"	27
-- "SUP0051"	"Johnson, Sawyer and Mendez"	27
-- "SUP0123"	"Woodard-Adams"	27
-- "SUP0031"	"Brown-Tate"	27
-- "SUP0049"	"Garcia PLC"	27
-- "SUP0129"	"Williams Ltd"	26
-- "SUP0016"	"Ward-Wright"	26
-- "SUP0036"	"Ramirez, Perry and Howard"	26
-- "SUP0066"	"Johnson, Johnson and Ramirez"	26
-- "SUP0046"	"Olson Group"	25
-- "SUP0077"	"Foster, Morales and Arroyo"	25
-- "SUP0027"	"Beck, Brown and Miles"	24
-- "SUP0149"	"Griffin-Baker"	24
-- "SUP0064"	"Shaffer Group"	24
-- "SUP0133"	"Roberts PLC"	24
-- "SUP0148"	"Stevens and Sons"	23
-- "SUP0084"	"Johnson and Sons"	22
-- "SUP0057"	"Harris PLC"	22
-- "SUP0038"	"Hernandez Ltd"	21
-- "SUP0111"	"Powell, Fisher and Kelly"	21
-- "SUP0090"	"Hernandez, Dixon and Salas"	18

-- 11. Which suppliers account for the highest procurement spending?
SELECT
    s.supplier_id,
    SUM(p.total_cost) AS total_procurement_spending
from purchase_orders p inner join suppliers s on p.supplier_id = s.supplier_id
GROUP BY s.supplier_id
ORDER BY total_procurement_spending DESC;
-- "SUP0072"	66570940.84

-- 12. How many unique suppliers does each warehouse purchase from?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.region,
    COUNT(DISTINCT p.supplier_id) AS unique_suppliers
FROM purchase_orders p
INNER JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    w.region
ORDER BY unique_suppliers DESC;
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	"South"	145
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	"North"	143
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"South"	136
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	"West"	131
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	"North"	124
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	"South"	117
-- "W009"	"NorthPeak Indore Regional Warehouse"	"Central"	111
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	"South"	108
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	"South"	106
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	"North"	104
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	"North"	102
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	"South"	96
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	"North"	95
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	"Central"	94
-- "W026"	"NorthPeak Nagpur Local Warehouse"	"Central"	93
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	"South"	93
-- "W010"	"NorthPeak Nagpur Local Warehouse"	"Central"	91
-- "W025"	"NorthPeak Nagpur Local Warehouse"	"Central"	88
-- "W019"	"NorthPeak Bhopal Local Warehouse"	"Central"	86
-- "W020"	"NorthPeak Surat Local Warehouse"	"West"	82
-- "W028"	"NorthPeak Mumbai Local Warehouse"	"West"	78
-- "W024"	"NorthPeak Surat Local Warehouse"	"West"	76
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	"South"	72
-- "W017"	"NorthPeak Nagpur Local Warehouse"	"Central"	69
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	"East"	69
-- "W016"	"NorthPeak Delhi Local Warehouse"	"North"	69
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	"North"	67
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	"South"	66
-- "W011"	"NorthPeak Mumbai Local Warehouse"	"West"	61
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	"East"	56

-- 13. Which warehouses depend heavily on a limited number of suppliers?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.region,
    COUNT(DISTINCT p.supplier_id) AS total_suppliers,
    COUNT(p.po_id) AS total_orders,
    ROUND(
        COUNT(p.po_id)::NUMERIC /
        NULLIF(COUNT(DISTINCT p.supplier_id), 0), 2
    ) AS orders_per_supplier
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    w.region
ORDER BY
    total_suppliers ASC,
    orders_per_supplier DESC;
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	"East"	56	77	1.38
-- "W011"	"NorthPeak Mumbai Local Warehouse"	"West"	61	80	1.31
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	"South"	66	93	1.41
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	"North"	67	86	1.28
-- "W016"	"NorthPeak Delhi Local Warehouse"	"North"	69	94	1.36
-- "W017"	"NorthPeak Nagpur Local Warehouse"	"Central"	69	93	1.35
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	"East"	69	87	1.26
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	"South"	72	99	1.38
-- "W024"	"NorthPeak Surat Local Warehouse"	"West"	76	106	1.39
-- "W028"	"NorthPeak Mumbai Local Warehouse"	"West"	78	110	1.41
-- "W020"	"NorthPeak Surat Local Warehouse"	"West"	82	123	1.50
-- "W019"	"NorthPeak Bhopal Local Warehouse"	"Central"	86	126	1.47
-- "W025"	"NorthPeak Nagpur Local Warehouse"	"Central"	88	145	1.65
-- "W010"	"NorthPeak Nagpur Local Warehouse"	"Central"	91	138	1.52
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	"South"	93	147	1.58
-- "W026"	"NorthPeak Nagpur Local Warehouse"	"Central"	93	139	1.49
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	"Central"	94	146	1.55
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	"North"	95	146	1.54
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	"South"	96	151	1.57
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	"North"	102	171	1.68
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	"North"	104	165	1.59
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	"South"	106	190	1.79
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	"South"	108	188	1.74
-- "W009"	"NorthPeak Indore Regional Warehouse"	"Central"	111	191	1.72
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	"South"	117	208	1.78
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	"North"	124	238	1.92
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	"West"	131	312	2.38
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"South"	136	383	2.82
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	"North"	143	369	2.58
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	"South"	145	399	2.75

-- Q14. Which suppliers have the highest reliability ratings?
SELECT
    supplier_id,
    supplier_name,
    supplier_category,
    reliability_rating
FROM suppliers
ORDER BY reliability_rating DESC;
-- "SUP0048"	"Martin-Peterson"	"Manufacturer"	5.00
-- "SUP0097"	"Wolf Inc"	"Distributor"	5.00
-- "SUP0024"	"Peterson-Bell"	"Distributor"	5.00
-- "SUP0051"	"Johnson, Sawyer and Mendez"	"Distributor"	4.96
-- "SUP0039"	"Smith PLC"	"Distributor"	4.88
-- "SUP0120"	"Sullivan-Herrera"	"Manufacturer"	4.87
-- "SUP0109"	"Cisneros, Sanders and Freeman"	"Distributor"	4.86
-- "SUP0064"	"Shaffer Group"	"Manufacturer"	4.85
-- "SUP0001"	"Gould-Foster"	"Distributor"	4.85
-- "SUP0021"	"Barnes, Sherman and Hernandez"	"Manufacturer"	4.83
-- "SUP0089"	"Fisher, Hardin and Shaw"	"Wholesaler"	4.76
-- "SUP0071"	"Morgan Group"	"Manufacturer"	4.75
-- "SUP0075"	"Woods and Sons"	"Manufacturer"	4.75
-- "SUP0038"	"Hernandez Ltd"	"Manufacturer"	4.73
-- "SUP0074"	"Browning Ltd"	"Wholesaler"	4.72
-- "SUP0107"	"Schneider, Diaz and King"	"Manufacturer"	4.71
-- "SUP0088"	"Hurst-Bates"	"Wholesaler"	4.65
-- "SUP0060"	"Boyer, Horton and Green"	"Wholesaler"	4.60
-- "SUP0032"	"Rodgers Group"	"Distributor"	4.54
-- "SUP0113"	"Spencer-Alexander"	"Manufacturer"	4.53
-- "SUP0029"	"Cruz, Barnett and Johnson"	"Distributor"	4.52
-- "SUP0009"	"Cherry Inc"	"Distributor"	4.51
-- "SUP0129"	"Williams Ltd"	"Distributor"	4.48
-- "SUP0082"	"Santos, Rose and Peck"	"Manufacturer"	4.45
-- "SUP0098"	"Nguyen-Mcpherson"	"Distributor"	4.43
-- "SUP0041"	"Barnes LLC"	"Wholesaler"	4.42
-- "SUP0126"	"Baker Inc"	"Distributor"	4.39
-- "SUP0078"	"Moore, Kaiser and Johnson"	"Importer"	4.37
-- "SUP0092"	"Thomas PLC"	"Wholesaler"	4.34
-- "SUP0081"	"Kelley, Smith and Lloyd"	"Wholesaler"	4.33
-- "SUP0090"	"Hernandez, Dixon and Salas"	"Manufacturer"	4.33
-- "SUP0123"	"Woodard-Adams"	"Manufacturer"	4.32
-- "SUP0010"	"Garrison, Roberts and Thomas"	"Wholesaler"	4.30
-- "SUP0043"	"Clements, Pena and Singh"	"Importer"	4.28
-- "SUP0017"	"Hale and Sons"	"Distributor"	4.28
-- "SUP0114"	"Cruz PLC"	"Manufacturer"	4.28
-- "SUP0091"	"Franklin and Sons"	"Manufacturer"	4.27
-- "SUP0034"	"Cole PLC"	"Distributor"	4.27
-- "SUP0058"	"Thomas-Daniels"	"Manufacturer"	4.25
-- "SUP0142"	"Fields, Sullivan and Bailey"	"Distributor"	4.25
-- "SUP0013"	"Davis-Joseph"	"Distributor"	4.25
-- "SUP0127"	"Smith-Gamble"	"Distributor"	4.24
-- "SUP0105"	"Lewis LLC"	"Distributor"	4.24
-- "SUP0083"	"Downs-Lee"	"Distributor"	4.21
-- "SUP0103"	"Martinez-Ramos"	"Wholesaler"	4.20
-- "SUP0004"	"Lewis, Miller and Barnes"	"Importer"	4.20
-- "SUP0140"	"Haas LLC"	"Distributor"	4.19
-- "SUP0102"	"Orozco, Harris and West"	"Manufacturer"	4.19
-- "SUP0047"	"Lee and Sons"	"Manufacturer"	4.19
-- "SUP0128"	"Mcintosh-Adams"	"Manufacturer"	4.18
-- "SUP0077"	"Foster, Morales and Arroyo"	"Distributor"	4.17
-- "SUP0112"	"Bowen Inc"	"Distributor"	4.15
-- "SUP0130"	"Hurley and Sons"	"Manufacturer"	4.14
-- "SUP0019"	"Golden-Blair"	"Manufacturer"	4.14
-- "SUP0054"	"Castillo-Collins"	"Wholesaler"	4.13
-- "SUP0049"	"Garcia PLC"	"Distributor"	4.13
-- "SUP0052"	"Walters LLC"	"Manufacturer"	4.12
-- "SUP0134"	"Thompson, Reed and Smith"	"Manufacturer"	4.10
-- "SUP0116"	"Bonilla Inc"	"Manufacturer"	4.09
-- "SUP0108"	"Ponce and Sons"	"Manufacturer"	4.08
-- "SUP0022"	"Fisher-Hayden"	"Distributor"	4.08
-- "SUP0124"	"Walters LLC"	"Distributor"	4.07
-- "SUP0018"	"Andrews PLC"	"Manufacturer"	4.06
-- "SUP0073"	"Cooper, Day and Davenport"	"Wholesaler"	4.05
-- "SUP0053"	"Diaz, Martinez and Sweeney"	"Importer"	4.05
-- "SUP0137"	"Rodriguez-Fuentes"	"Wholesaler"	4.04
-- "SUP0003"	"Diaz Inc"	"Manufacturer"	4.02
-- "SUP0117"	"Baker Inc"	"Manufacturer"	4.01
-- "SUP0006"	"Serrano Inc"	"Manufacturer"	4.00
-- "SUP0007"	"Mccoy PLC"	"Distributor"	4.00
-- "SUP0093"	"Martinez, Brown and Fleming"	"Manufacturer"	3.99
-- "SUP0025"	"Riley-Bryant"	"Manufacturer"	3.98
-- "SUP0096"	"Romero PLC"	"Wholesaler"	3.97
-- "SUP0094"	"Peters, Mueller and Rodriguez"	"Importer"	3.96
-- "SUP0125"	"Franklin and Sons"	"Distributor"	3.96
-- "SUP0063"	"Fields-Austin"	"Distributor"	3.95
-- "SUP0059"	"Chang LLC"	"Importer"	3.95
-- "SUP0055"	"Garcia LLC"	"Manufacturer"	3.93
-- "SUP0012"	"White, Perkins and Fowler"	"Distributor"	3.91
-- "SUP0042"	"Knight, Benton and Vaughn"	"Wholesaler"	3.91
-- "SUP0079"	"Stein, Drake and Thomas"	"Manufacturer"	3.90
-- "SUP0085"	"Mason-Gallagher"	"Manufacturer"	3.90
-- "SUP0076"	"Mccormick-Cook"	"Distributor"	3.89
-- "SUP0015"	"Waters-Owens"	"Manufacturer"	3.88
-- "SUP0014"	"Brown, Harris and Becker"	"Manufacturer"	3.87
-- "SUP0149"	"Griffin-Baker"	"Importer"	3.86
-- "SUP0072"	"Galloway, Bishop and Smith"	"Distributor"	3.86
-- "SUP0111"	"Powell, Fisher and Kelly"	"Importer"	3.86
-- "SUP0147"	"George-Schwartz"	"Wholesaler"	3.86
-- "SUP0056"	"Baker, Poole and Martin"	"Distributor"	3.85
-- "SUP0069"	"Friedman-Diaz"	"Distributor"	3.85
-- "SUP0087"	"Brown Ltd"	"Manufacturer"	3.85
-- "SUP0040"	"Baker Inc"	"Distributor"	3.84
-- "SUP0099"	"Hunt, Schwartz and Chavez"	"Manufacturer"	3.83
-- "SUP0132"	"Fuller-Schmidt"	"Importer"	3.82
-- "SUP0061"	"Odonnell-Kelly"	"Distributor"	3.82
-- "SUP0023"	"Duran PLC"	"Manufacturer"	3.81
-- "SUP0065"	"Pratt, Gonzalez and Vasquez"	"Manufacturer"	3.81
-- "SUP0027"	"Beck, Brown and Miles"	"Importer"	3.80
-- "SUP0121"	"Duncan, Graves and Davis"	"Manufacturer"	3.80
-- "SUP0030"	"Kelly-Carr"	"Importer"	3.79
-- "SUP0118"	"Nelson and Sons"	"Wholesaler"	3.79
-- "SUP0002"	"Jones PLC"	"Wholesaler"	3.77
-- "SUP0110"	"Wall, Martin and Reynolds"	"Distributor"	3.77
-- "SUP0100"	"Aguirre, Romero and Wright"	"Manufacturer"	3.76
-- "SUP0133"	"Roberts PLC"	"Importer"	3.74
-- "SUP0050"	"Herrera LLC"	"Importer"	3.74
-- "SUP0146"	"Harrell-Lambert"	"Importer"	3.74
-- "SUP0143"	"Hood Inc"	"Distributor"	3.73
-- "SUP0106"	"Prince and Sons"	"Distributor"	3.72
-- "SUP0086"	"Green-Barnes"	"Distributor"	3.70
-- "SUP0131"	"Williams-Harris"	"Manufacturer"	3.69
-- "SUP0011"	"Duncan PLC"	"Distributor"	3.69
-- "SUP0119"	"Atkinson-Lowe"	"Importer"	3.68
-- "SUP0036"	"Ramirez, Perry and Howard"	"Manufacturer"	3.67
-- "SUP0095"	"Brown, Lee and Williams"	"Manufacturer"	3.66
-- "SUP0141"	"Collier Ltd"	"Wholesaler"	3.64
-- "SUP0031"	"Brown-Tate"	"Importer"	3.63
-- "SUP0044"	"Lam-Deleon"	"Wholesaler"	3.62
-- "SUP0005"	"Davis Group"	"Manufacturer"	3.61
-- "SUP0148"	"Stevens and Sons"	"Importer"	3.59
-- "SUP0122"	"Marsh and Sons"	"Wholesaler"	3.58
-- "SUP0101"	"Mcdowell, Dunlap and Green"	"Wholesaler"	3.57
-- "SUP0066"	"Johnson, Johnson and Ramirez"	"Distributor"	3.56
-- "SUP0084"	"Johnson and Sons"	"Distributor"	3.54
-- "SUP0068"	"West-Giles"	"Manufacturer"	3.47
-- "SUP0135"	"Johnson-Smith"	"Wholesaler"	3.46
-- "SUP0144"	"Garrett LLC"	"Importer"	3.44
-- "SUP0070"	"Garcia Group"	"Distributor"	3.41
-- "SUP0037"	"Rosario-Hernandez"	"Wholesaler"	3.40
-- "SUP0067"	"Lee-Jacobs"	"Manufacturer"	3.40
-- "SUP0115"	"Phillips, Yu and Rodriguez"	"Wholesaler"	3.38
-- "SUP0145"	"Martin-Miller"	"Manufacturer"	3.38
-- "SUP0138"	"Douglas-Gardner"	"Wholesaler"	3.33
-- "SUP0057"	"Harris PLC"	"Manufacturer"	3.28
-- "SUP0104"	"Lambert Group"	"Manufacturer"	3.28
-- "SUP0016"	"Ward-Wright"	"Manufacturer"	3.27
-- "SUP0026"	"Duffy Group"	"Manufacturer"	3.27
-- "SUP0020"	"Lynch-Jones"	"Distributor"	3.24
-- "SUP0150"	"Kaufman-Payne"	"Wholesaler"	3.23
-- "SUP0033"	"Rangel-Crawford"	"Wholesaler"	3.17
-- "SUP0045"	"Yates, Long and Ross"	"Manufacturer"	3.15
-- "SUP0008"	"Ray Group"	"Manufacturer"	3.12
-- "SUP0080"	"Baird, Sandoval and Bell"	"Manufacturer"	3.11
-- "SUP0046"	"Olson Group"	"Distributor"	3.10
-- "SUP0136"	"Arnold, Lopez and Wells"	"Importer"	3.08
-- "SUP0062"	"Patel PLC"	"Manufacturer"	3.05
-- "SUP0139"	"Waller-Parker"	"Manufacturer"	3.02
-- "SUP0035"	"Ware-Fuentes"	"Wholesaler"	2.97
-- "SUP0028"	"Lane, Maldonado and Griffin"	"Importer"	2.86




-- 15. What is the distribution of high, medium and low-priority purchase orders?
SELECT
    order_priority,
    COUNT(po_id) AS total_purchase_orders,
    ROUND(
        COUNT(po_id) * 100.0 / (SELECT COUNT(*) FROM purchase_orders),
        2
    ) AS percentage
FROM purchase_orders
GROUP BY order_priority
ORDER BY total_purchase_orders DESC;
-- "Standard"	2720	54.40
-- "Bulk"	1286	25.72
-- "Urgent"	994	19.88

-- 16. Which warehouses place the highest number of high-priority orders?
SELECT
    p.order_priority,
	w.warehouse_id,
    COUNT(p.po_id) AS total_purchase_orders,
    ROUND(
        COUNT(p.po_id) * 100.0 / (SELECT COUNT(*) FROM purchase_orders),
        2
    ) AS percentage
FROM purchase_orders p inner join warehouses w on p.warehouse_id = w.warehouse_id
where p.order_priority = 'Urgent'
GROUP BY p.order_priority, w.warehouse_id
ORDER BY total_purchase_orders DESC;
-- "Urgent"	"W030"	84	1.68
-- "Urgent"	"W001"	80	1.60
-- "Urgent"	"W027"	74	1.48
-- "Urgent"	"W006"	55	1.10
-- "Urgent"	"W015"	52	1.04
-- "Urgent"	"W002"	50	1.00
-- "Urgent"	"W005"	48	0.96
-- "Urgent"	"W008"	39	0.78
-- "Urgent"	"W026"	36	0.72
-- "Urgent"	"W009"	35	0.70
-- "Urgent"	"W004"	33	0.66
-- "Urgent"	"W012"	30	0.60
-- "Urgent"	"W010"	30	0.60
-- "Urgent"	"W025"	29	0.58
-- "Urgent"	"W019"	26	0.52
-- "Urgent"	"W018"	26	0.52
-- "Urgent"	"W022"	25	0.50
-- "Urgent"	"W029"	24	0.48
-- "Urgent"	"W020"	24	0.48
-- "Urgent"	"W013"	23	0.46
-- "Urgent"	"W023"	22	0.44
-- "Urgent"	"W016"	19	0.38
-- "Urgent"	"W028"	18	0.36
-- "Urgent"	"W017"	18	0.36
-- "Urgent"	"W014"	18	0.36
-- "Urgent"	"W003"	17	0.34
-- "Urgent"	"W007"	16	0.32
-- "Urgent"	"W021"	15	0.30
-- "Urgent"	"W011"	15	0.30
-- "Urgent"	"W024"	13	0.26

-- 17. Which product categories receive the most high-priority orders?
select product_category,order_priority, count(*)
from purchase_orders
where order_priority = 'Urgent'
group by product_category,order_priority
order by count(*);
-- "Furniture"	"Urgent"	59
-- "Stationery"	"Urgent"	74
-- "Personal Care"	"Urgent"	123
-- "Home & Kitchen"	"Urgent"	143
-- "Electronics"	"Urgent"	162
-- "Apparel"	"Urgent"	166
-- "Grocery"	"Urgent"	267

-- 18. What percentage of each warehouse's purchase orders are high priority?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    COUNT(p.po_id) AS total_purchase_orders,
    SUM(
        CASE
            WHEN LOWER(p.order_priority) = 'urgent' THEN 1
            ELSE 0
        END
    ) AS urgent_orders,
    ROUND(
        SUM(
            CASE
                WHEN LOWER(p.order_priority) = 'urgent' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(p.po_id),
        2
    ) AS urgent_order_percentage
FROM warehouses w
JOIN purchase_orders p
    ON w.warehouse_id = p.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name
ORDER BY urgent_order_percentage DESC;
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	188	50	26.60
-- "W026"	"NorthPeak Nagpur Local Warehouse"	139	36	25.90
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	208	52	25.00
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	99	23	23.23
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	171	39	22.81
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	369	84	22.76
-- "W010"	"NorthPeak Nagpur Local Warehouse"	138	30	21.74
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	87	18	20.69
-- "W019"	"NorthPeak Bhopal Local Warehouse"	126	26	20.63
-- "W016"	"NorthPeak Delhi Local Warehouse"	94	19	20.21
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	238	48	20.17
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	399	80	20.05
-- "W025"	"NorthPeak Nagpur Local Warehouse"	145	29	20.00
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	86	17	19.77
-- "W020"	"NorthPeak Surat Local Warehouse"	123	24	19.51
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	77	15	19.48
-- "W017"	"NorthPeak Nagpur Local Warehouse"	93	18	19.35
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	383	74	19.32
-- "W011"	"NorthPeak Mumbai Local Warehouse"	80	15	18.75
-- "W009"	"NorthPeak Indore Regional Warehouse"	191	35	18.32
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	165	30	18.18
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	312	55	17.63
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	190	33	17.37
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	151	26	17.22
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	93	16	17.20
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	146	25	17.12
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	146	24	16.44
-- "W028"	"NorthPeak Mumbai Local Warehouse"	110	18	16.36
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	147	22	14.97
-- "W024"	"NorthPeak Surat Local Warehouse"	106	13	12.26



-- Q19. How does the number of purchase orders change month by month?
SELECT
    EXTRACT(YEAR FROM order_date) AS order_year,
    EXTRACT(MONTH FROM order_date) AS order_month,
    TO_CHAR(order_date, 'YYYY-Month') AS month_name,
    COUNT(po_id) AS total_purchase_orders
FROM purchase_orders
GROUP BY
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'YYYY-Month')
ORDER BY order_year, order_month;
-- 2024	1	"2024-January  "	129
-- 2024	2	"2024-February "	139
-- 2024	3	"2024-March    "	161
-- 2024	4	"2024-April    "	148
-- 2024	5	"2024-May      "	175
-- 2024	6	"2024-June     "	165
-- 2024	7	"2024-July     "	158
-- 2024	8	"2024-August   "	156
-- 2024	9	"2024-September"	133
-- 2024	10	"2024-October  "	147
-- 2024	11	"2024-November "	158
-- 2024	12	"2024-December "	153
-- 2025	1	"2025-January  "	173
-- 2025	2	"2025-February "	140
-- 2025	3	"2025-March    "	174
-- 2025	4	"2025-April    "	148
-- 2025	5	"2025-May      "	157
-- 2025	6	"2025-June     "	173
-- 2025	7	"2025-July     "	169
-- 2025	8	"2025-August   "	199
-- 2025	9	"2025-September"	155
-- 2025	10	"2025-October  "	152
-- 2025	11	"2025-November "	166
-- 2025	12	"2025-December "	194
-- 2026	1	"2026-January  "	174
-- 2026	2	"2026-February "	143
-- 2026	3	"2026-March    "	153
-- 2026	4	"2026-April    "	135
-- 2026	5	"2026-May      "	159
-- 2026	6	"2026-June     "	167
-- 2026	7	"2026-July     "	181
-- 2026	8	"2026-August   "	66

-- Q20. How does procurement spending change over time?
SELECT
    EXTRACT(YEAR FROM p.order_date) AS order_year,
    EXTRACT(MONTH FROM p.order_date) AS order_month,
    TO_CHAR(p.order_date, 'YYYY-Month') AS month_name,
    ROUND(SUM(p.total_cost), 2) AS total_procurement_spending
FROM purchase_orders p
GROUP BY
    EXTRACT(YEAR FROM p.order_date),
    EXTRACT(MONTH FROM p.order_date),
    TO_CHAR(p.order_date, 'YYYY-Month')
ORDER BY order_year, order_month;

-- 2024	1	"2024-January  "	70849163.33
-- 2024	2	"2024-February "	119075638.38
-- 2024	3	"2024-March    "	122762870.62
-- 2024	4	"2024-April    "	114070546.43
-- 2024	5	"2024-May      "	154010254.88
-- 2024	6	"2024-June     "	136911892.42
-- 2024	7	"2024-July     "	104931168.83
-- 2024	8	"2024-August   "	120470760.54
-- 2024	9	"2024-September"	63709596.68
-- 2024	10	"2024-October  "	112298319.09
-- 2024	11	"2024-November "	131220178.45
-- 2024	12	"2024-December "	113215878.99
-- 2025	1	"2025-January  "	137100972.13
-- 2025	2	"2025-February "	125076798.31
-- 2025	3	"2025-March    "	164002166.68
-- 2025	4	"2025-April    "	102298180.72
-- 2025	5	"2025-May      "	130094004.66
-- 2025	6	"2025-June     "	202664829.84
-- 2025	7	"2025-July     "	133435915.69
-- 2025	8	"2025-August   "	137486402.37
-- 2025	9	"2025-September"	113195973.15
-- 2025	10	"2025-October  "	126569871.40
-- 2025	11	"2025-November "	173188255.95
-- 2025	12	"2025-December "	169734869.95
-- 2026	1	"2026-January  "	163091249.22
-- 2026	2	"2026-February "	96013078.82
-- 2026	3	"2026-March    "	165539976.06
-- 2026	4	"2026-April    "	121427722.42
-- 2026	5	"2026-May      "	108795348.99
-- 2026	6	"2026-June     "	183857272.25
-- 2026	7	"2026-July     "	136532971.64
-- 2026	8	"2026-August   "	40057402.19

-- Which months have the highest procurement activity?
SELECT
    EXTRACT(MONTH FROM order_date) AS order_month,
    TO_CHAR(order_date, 'Month') AS month_name,
    COUNT(po_id) AS total_purchase_orders
FROM purchase_orders
GROUP BY
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'Month')
ORDER BY total_purchase_orders DESC;
-- 7	"July     "	508
-- 6	"June     "	505
-- 5	"May      "	491
-- 3	"March    "	488
-- 1	"January  "	476
-- 4	"April    "	431
-- 2	"February "	422
-- 8	"August   "	421
-- 12	"December "	347
-- 11	"November "	324
-- 10	"October  "	299
-- 9	"September"	288

-- Q22. Which warehouses show increasing or decreasing ordering trends?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    EXTRACT(YEAR FROM p.order_date) AS order_year,
    COUNT(p.po_id) AS total_purchase_orders
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    EXTRACT(YEAR FROM p.order_date)
ORDER BY
    w.warehouse_id,
    order_year;
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	2024	149
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	2025	164
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	2026	86
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	2024	72
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	2025	74
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	2026	42
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	2024	23
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	2025	42
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	2026	21
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	2024	69
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	2025	70
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	2026	51
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	2024	81
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	2025	96
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	2026	61
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	2024	106
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	2025	120
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	2026	86
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	2024	36
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	2025	39
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	2026	18
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	2024	55
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	2025	87
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	2026	29
-- "W009"	"NorthPeak Indore Regional Warehouse"	2024	71
-- "W009"	"NorthPeak Indore Regional Warehouse"	2025	78
-- "W009"	"NorthPeak Indore Regional Warehouse"	2026	42
-- "W010"	"NorthPeak Nagpur Local Warehouse"	2024	44
-- "W010"	"NorthPeak Nagpur Local Warehouse"	2025	62
-- "W010"	"NorthPeak Nagpur Local Warehouse"	2026	32
-- "W011"	"NorthPeak Mumbai Local Warehouse"	2024	31
-- "W011"	"NorthPeak Mumbai Local Warehouse"	2025	32
-- "W011"	"NorthPeak Mumbai Local Warehouse"	2026	17
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	2024	63
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	2025	65
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	2026	37
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	2024	43
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	2025	29
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	2026	27
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	2024	24
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	2025	37
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	2026	26
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	2024	81
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	2025	87
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	2026	40
-- "W016"	"NorthPeak Delhi Local Warehouse"	2024	27
-- "W016"	"NorthPeak Delhi Local Warehouse"	2025	44
-- "W016"	"NorthPeak Delhi Local Warehouse"	2026	23
-- "W017"	"NorthPeak Nagpur Local Warehouse"	2024	29
-- "W017"	"NorthPeak Nagpur Local Warehouse"	2025	40
-- "W017"	"NorthPeak Nagpur Local Warehouse"	2026	24
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	2024	57
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	2025	51
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	2026	43
-- "W019"	"NorthPeak Bhopal Local Warehouse"	2024	56
-- "W019"	"NorthPeak Bhopal Local Warehouse"	2025	42
-- "W019"	"NorthPeak Bhopal Local Warehouse"	2026	28
-- "W020"	"NorthPeak Surat Local Warehouse"	2024	46
-- "W020"	"NorthPeak Surat Local Warehouse"	2025	47
-- "W020"	"NorthPeak Surat Local Warehouse"	2026	30
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	2024	29
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	2025	28
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	2026	20
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	2024	52
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	2025	60
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	2026	34
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	2024	58
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	2025	60
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	2026	29
-- "W024"	"NorthPeak Surat Local Warehouse"	2024	39
-- "W024"	"NorthPeak Surat Local Warehouse"	2025	41
-- "W024"	"NorthPeak Surat Local Warehouse"	2026	26
-- "W025"	"NorthPeak Nagpur Local Warehouse"	2024	56
-- "W025"	"NorthPeak Nagpur Local Warehouse"	2025	64
-- "W025"	"NorthPeak Nagpur Local Warehouse"	2026	25
-- "W026"	"NorthPeak Nagpur Local Warehouse"	2024	55
-- "W026"	"NorthPeak Nagpur Local Warehouse"	2025	47
-- "W026"	"NorthPeak Nagpur Local Warehouse"	2026	37
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	2024	147
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	2025	151
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	2026	85
-- "W028"	"NorthPeak Mumbai Local Warehouse"	2024	37
-- "W028"	"NorthPeak Mumbai Local Warehouse"	2025	48
-- "W028"	"NorthPeak Mumbai Local Warehouse"	2026	25
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	2024	59
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	2025	55
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	2026	32
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	2024	127
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	2025	140
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	2026	102



-- Q23. Which warehouse type has the highest procurement spending?
SELECT
    w.warehouse_type,
    ROUND(SUM(p.total_cost), 2) AS total_procurement_spending,
    COUNT(p.po_id) AS total_purchase_orders
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY w.warehouse_type
ORDER BY total_procurement_spending DESC;
-- "Local"	1478258146.47	1742
-- "Regional"	1422956480.96	1795
-- "Distribution Center"	1192474903.65	1463

-- Q24. Which region has the highest procurement activity?
SELECT
    w.region,
    COUNT(p.po_id) AS total_purchase_orders,
    ROUND(SUM(p.total_cost), 2) AS total_procurement_spending
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY w.region
ORDER BY total_purchase_orders DESC;
-- "South"	1858	1509159760.94
-- "North"	1269	1078467296.44
-- "Central"	978	762545717.08
-- "West"	731	644721193.85
-- "East"	164	98795562.77

-- Q25. Does warehouse storage capacity relate to the quantity ordered?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.storage_capacity_units,
    SUM(p.quantity_ordered) AS total_quantity_ordered
FROM warehouses w
JOIN purchase_orders p
    ON w.warehouse_id = p.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    w.storage_capacity_units
ORDER BY w.storage_capacity_units DESC;
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	50000	176447
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	50000	358989
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	40000	179425
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	30000	254111
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	30000	211676
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	30000	408496
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	30000	374375
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	25000	434838
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	20000	204210
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	20000	162753
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	20000	176128
-- "W009"	"NorthPeak Indore Regional Warehouse"	15000	205644
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	15000	144776
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	15000	194605
-- "W020"	"NorthPeak Surat Local Warehouse"	10000	134421
-- "W025"	"NorthPeak Nagpur Local Warehouse"	10000	157132
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	10000	94886
-- "W010"	"NorthPeak Nagpur Local Warehouse"	10000	138866
-- "W011"	"NorthPeak Mumbai Local Warehouse"	10000	75333
-- "W026"	"NorthPeak Nagpur Local Warehouse"	10000	135732
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	10000	153808
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	8000	87797
-- "W019"	"NorthPeak Bhopal Local Warehouse"	8000	147562
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	8000	110087
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	8000	122964
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	8000	95406
-- "W017"	"NorthPeak Nagpur Local Warehouse"	8000	92380
-- "W016"	"NorthPeak Delhi Local Warehouse"	5000	103030
-- "W024"	"NorthPeak Surat Local Warehouse"	5000	128307
-- "W028"	"NorthPeak Mumbai Local Warehouse"	5000	125385


-- Which warehouses have high procurement spending but relatively low order quantities?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    COUNT(p.po_id) AS total_purchase_orders,
    SUM(p.quantity_ordered) AS total_quantity_ordered,
    ROUND(SUM(p.total_cost), 2) AS total_procurement_spending,
    ROUND(
        SUM(p.total_cost) / NULLIF(SUM(p.quantity_ordered), 0),
        2
    ) AS average_cost_per_unit
FROM warehouses w
JOIN purchase_orders p
    ON w.warehouse_id = p.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name
ORDER BY average_cost_per_unit DESC;
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	86	94886	103079412.72	1086.35
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	146	153808	166422316.78	1082.01
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	165	176447	183631365.51	1040.72
-- "W026"	"NorthPeak Nagpur Local Warehouse"	139	135732	137837472.23	1015.51
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	99	110087	110033300.86	999.51
-- "W020"	"NorthPeak Surat Local Warehouse"	123	134421	123421211.98	918.17
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	188	179425	162203540.60	904.02
-- "W024"	"NorthPeak Surat Local Warehouse"	106	128307	115378310.52	899.24
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	190	211676	190334348.22	899.18
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	312	358989	295750912.07	823.84
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	383	434838	357193289.11	821.44
-- "W009"	"NorthPeak Indore Regional Warehouse"	191	205644	154592993.58	751.75
-- "W016"	"NorthPeak Delhi Local Warehouse"	94	103030	76152878.47	739.13
-- "W010"	"NorthPeak Nagpur Local Warehouse"	138	138866	101336685.03	729.74
-- "W017"	"NorthPeak Nagpur Local Warehouse"	93	92380	66398575.05	718.75
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	369	374375	267921105.87	715.65
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	238	254111	179408756.88	706.03
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	147	144776	101773434.81	702.97
-- "W025"	"NorthPeak Nagpur Local Warehouse"	145	157132	108604145.17	691.17
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	151	194605	131692985.64	676.72
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	399	408496	271609596.60	664.90
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	146	162753	106519128.89	654.48
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	77	87797	57252758.11	652.10
-- "W011"	"NorthPeak Mumbai Local Warehouse"	80	75333	46201835.27	613.30
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	93	122964	73370798.48	596.69
-- "W019"	"NorthPeak Bhopal Local Warehouse"	126	147562	87256717.13	591.32
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	171	176128	101851460.21	578.28
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	208	204210	110948466.62	543.31
-- "W028"	"NorthPeak Mumbai Local Warehouse"	110	125385	63968924.01	510.18
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	87	95406	41542804.66	435.43









-- 4.4 Understand Staff and Vehicle Performance
select * from staff;
select * from purchase_orders;
select * from vehicles;
select * from shipments;
-- Which staff members handle the highest number of shipments?
select staff_id, count(*) as no_shipments
from shipments
group by staff_id
order by no_shipments desc;
-- "staff_id"	"no_shipments"
-- "E042"	66
-- "E081"	65
-- "E039"	64
-- "E043"	64
-- "E052"	61
-- "E034"	59
-- "E048"	58
-- "E087"	58
-- "E026"	57
-- "E004"	57
-- "E075"	56
-- "E066"	56
-- "E120"	56
-- "E100"	56
-- "E036"	55
-- "E077"	55
-- "E085"	55
-- "E005"	55
-- "E006"	55
-- "E054"	55
-- "E105"	54
-- "E088"	54
-- "E114"	54
-- "E091"	54
-- "E016"	54
-- "E024"	53
-- "E002"	53
-- "E030"	53
-- "E083"	53
-- "E059"	53
-- "E050"	53
-- "E028"	53
-- "E031"	53
-- "E107"	53
-- "E089"	53
-- "E010"	52
-- "E011"	52
-- "E074"	52
-- "E071"	51
-- "E118"	51
-- "E099"	51
-- "E101"	51
-- "E033"	51
-- "E029"	51
-- "E037"	51
-- "E044"	51
-- "E102"	50
-- "E079"	50
-- "E084"	50
-- "E057"	50
-- "E013"	50
-- "E021"	49
-- "E009"	49
-- "E019"	49
-- "E106"	49
-- "E068"	49
-- "E111"	49
-- "E067"	48
-- "E082"	48
-- "E032"	48
-- "E051"	48
-- "E001"	48
-- "E007"	47
-- "E063"	47
-- "E103"	47
-- "E027"	47
-- "E065"	47
-- "E086"	47
-- "E049"	47
-- "E119"	47
-- "E003"	47
-- "E090"	47
-- "E060"	46
-- "E025"	46
-- "E020"	46
-- "E095"	46
-- "E109"	46
-- "E041"	46
-- "E113"	46
-- "E108"	45
-- "E115"	45
-- "E104"	45
-- "E058"	45
-- "E015"	45
-- "E073"	45
-- "E064"	45
-- "E008"	45
-- "E072"	44
-- "E023"	44
-- "E117"	44
-- "E070"	44
-- "E062"	44
-- "E076"	44
-- "E098"	43
-- "E116"	43
-- "E012"	43
-- "E110"	43
-- "E056"	43
-- "E035"	43
-- "E017"	42
-- "E093"	42
-- "E092"	42
-- "E078"	42
-- "E094"	41
-- "E022"	41
-- "E040"	41
-- "E018"	41
-- "E096"	40
-- "E061"	40
-- "E014"	40
-- "E080"	38
-- "E045"	38
-- "E112"	38
-- "E047"	37
-- "E055"	37
-- "E046"	37
-- "E053"	37
-- "E038"	36
-- "E069"	33
-- "E097"	32


-- Which staff members handle the highest total delivery distance?
select staff_id, sum(distance_km) as total_distance
from shipments
group by staff_id
order by total_distance desc;
-- "staff_id"	"total_distance"
-- "E042"	65967.96
-- "E006"	62301.53
-- "E081"	62020.47
-- "E039"	60741.59
-- "E066"	58154.35
-- "E075"	56493.26
-- "E052"	56361.26
-- "E024"	55264.29
-- "E085"	54667.87
-- "E088"	54338.94
-- "E026"	53739.41
-- "E048"	53423.15
-- "E043"	52899.64
-- "E004"	52450.95
-- "E034"	52288.86
-- "E120"	52163.82
-- "E101"	51987.33
-- "E087"	51870.75
-- "E029"	51346.75
-- "E065"	51088.60
-- "E114"	51060.25
-- "E071"	51006.99
-- "E057"	50909.14
-- "E100"	50890.91
-- "E063"	50801.74
-- "E091"	50636.79
-- "E036"	50609.28
-- "E037"	50263.46
-- "E019"	50259.87
-- "E102"	49904.76
-- "E031"	49842.73
-- "E011"	49719.72
-- "E002"	49611.84
-- "E059"	49137.59
-- "E013"	48812.75
-- "E033"	48695.88
-- "E020"	48654.87
-- "E030"	48461.18
-- "E079"	48458.93
-- "E118"	48110.08
-- "E099"	47564.79
-- "E103"	47352.71
-- "E016"	46791.02
-- "E089"	46752.44
-- "E028"	46489.05
-- "E105"	46101.89
-- "E086"	46067.27
-- "E044"	45953.09
-- "E025"	45807.57
-- "E041"	45736.76
-- "E074"	45666.93
-- "E010"	45593.89
-- "E005"	45373.35
-- "E083"	45201.39
-- "E077"	45040.68
-- "E107"	45010.76
-- "E051"	44879.71
-- "E067"	44770.97
-- "E111"	44707.63
-- "E007"	43980.53
-- "E001"	43895.96
-- "E050"	43284.59
-- "E054"	43253.91
-- "E032"	43232.30
-- "E104"	42985.91
-- "E072"	42807.04
-- "E027"	42700.82
-- "E109"	42684.31
-- "E113"	42483.31
-- "E021"	41983.96
-- "E009"	41966.25
-- "E035"	41903.83
-- "E023"	41708.58
-- "E049"	41651.61
-- "E078"	41561.52
-- "E015"	41332.48
-- "E106"	40913.74
-- "E090"	40766.59
-- "E119"	40558.83
-- "E062"	40504.22
-- "E082"	40047.34
-- "E073"	39961.28
-- "E056"	39842.23
-- "E017"	39587.60
-- "E058"	39241.62
-- "E076"	39135.61
-- "E008"	39051.65
-- "E012"	38906.87
-- "E003"	38815.97
-- "E060"	38776.90
-- "E053"	38671.00
-- "E064"	38631.62
-- "E095"	38550.06
-- "E115"	38515.29
-- "E117"	38438.75
-- "E093"	38260.96
-- "E070"	38254.10
-- "E068"	38190.34
-- "E108"	38134.98
-- "E092"	38012.32
-- "E084"	37314.24
-- "E022"	36675.94
-- "E098"	36276.10
-- "E096"	35944.82
-- "E014"	35423.95
-- "E116"	35241.27
-- "E046"	35190.12
-- "E110"	34927.88
-- "E040"	34860.58
-- "E047"	34799.01
-- "E038"	34706.40
-- "E018"	34589.28
-- "E069"	34410.81
-- "E061"	33721.98
-- "E094"	33531.13
-- "E080"	32485.20
-- "E045"	31835.74
-- "E055"	31755.56
-- "E097"	30729.77
-- "E112"	30722.66

select * from shipments;


-- What is the average number of shipments handled by each staff member?
WITH staff_counts (staff_id, total_shipments) AS (
    SELECT 
        staff_id, 
        COUNT(*)
    FROM shipments
    GROUP BY staff_id
)
SELECT round(AVG(total_shipments),2) AS avg_shipments
FROM staff_counts;
-- "avg_shipments"
-- 48.33

-- Which staff members have the highest shipment success rate?
select staff_id, count(*)
from shipments
where status = 'Delivered'
group by staff_id
order by count(*) desc;
-- "staff_id"	"count"
-- "E081"	43
-- "E039"	42
-- "E052"	41
-- "E024"	41
-- "E043"	41
-- "E042"	41
-- "E114"	39
-- "E120"	39
-- "E089"	39
-- "E019"	38
-- "E006"	38
-- "E057"	38
-- "E071"	37
-- "E026"	37
-- "E090"	37
-- "E037"	37
-- "E048"	36
-- "E105"	36
-- "E088"	36
-- "E002"	36
-- "E059"	36
-- "E050"	36
-- "E075"	36
-- "E077"	36
-- "E099"	35
-- "E084"	35
-- "E108"	35
-- "E054"	35
-- "E066"	34
-- "E107"	34
-- "E085"	34
-- "E118"	34
-- "E005"	34
-- "E012"	34
-- "E062"	34
-- "E091"	34
-- "E102"	34
-- "E025"	33
-- "E007"	33
-- "E028"	33
-- "E029"	33
-- "E117"	33
-- "E115"	33
-- "E083"	33
-- "E033"	33
-- "E119"	33
-- "E074"	33
-- "E031"	33
-- "E004"	32
-- "E011"	32
-- "E101"	32
-- "E027"	32
-- "E051"	32
-- "E103"	32
-- "E067"	32
-- "E109"	32
-- "E095"	32
-- "E100"	32
-- "E060"	31
-- "E068"	31
-- "E034"	31
-- "E003"	31
-- "E016"	31
-- "E087"	30
-- "E015"	30
-- "E082"	30
-- "E010"	30
-- "E079"	30
-- "E009"	30
-- "E036"	30
-- "E030"	30
-- "E040"	30
-- "E070"	30
-- "E065"	30
-- "E113"	30
-- "E041"	30
-- "E076"	30
-- "E058"	29
-- "E094"	29
-- "E056"	29
-- "E064"	29
-- "E001"	29
-- "E072"	28
-- "E061"	28
-- "E096"	28
-- "E017"	28
-- "E047"	28
-- "E013"	28
-- "E106"	27
-- "E086"	27
-- "E092"	27
-- "E063"	27
-- "E035"	26
-- "E093"	26
-- "E116"	26
-- "E044"	26
-- "E020"	26
-- "E110"	26
-- "E078"	25
-- "E112"	25
-- "E023"	25
-- "E098"	25
-- "E111"	25
-- "E032"	24
-- "E073"	24
-- "E049"	24
-- "E022"	24
-- "E053"	23
-- "E046"	23
-- "E080"	22
-- "E014"	22
-- "E021"	22
-- "E018"	22
-- "E055"	21
-- "E045"	21
-- "E104"	20
-- "E097"	19
-- "E008"	19
-- "E038"	18
-- "E069"	16


-- Which staff members have the highest number of unsuccessful shipments?
select staff_id, count(*)
from shipments
where status != 'Delivered'
group by staff_id
order by count(*) desc;
-- "staff_id"	"count"
-- "E034"	28
-- "E087"	28
-- "E021"	27
-- "E008"	26
-- "E042"	25
-- "E044"	25
-- "E004"	25
-- "E104"	25
-- "E036"	25
-- "E100"	24
-- "E032"	24
-- "E111"	24
-- "E049"	23
-- "E016"	23
-- "E030"	23
-- "E043"	23
-- "E081"	22
-- "E106"	22
-- "E013"	22
-- "E039"	22
-- "E010"	22
-- "E048"	22
-- "E066"	22
-- "E073"	21
-- "E085"	21
-- "E005"	21
-- "E091"	20
-- "E052"	20
-- "E011"	20
-- "E083"	20
-- "E031"	20
-- "E020"	20
-- "E054"	20
-- "E063"	20
-- "E028"	20
-- "E086"	20
-- "E075"	20
-- "E026"	20
-- "E079"	20
-- "E101"	19
-- "E074"	19
-- "E107"	19
-- "E023"	19
-- "E018"	19
-- "E009"	19
-- "E001"	19
-- "E077"	19
-- "E098"	18
-- "E033"	18
-- "E105"	18
-- "E068"	18
-- "E088"	18
-- "E029"	18
-- "E014"	18
-- "E038"	18
-- "E082"	18
-- "E069"	17
-- "E110"	17
-- "E002"	17
-- "E059"	17
-- "E065"	17
-- "E116"	17
-- "E035"	17
-- "E118"	17
-- "E050"	17
-- "E006"	17
-- "E022"	17
-- "E045"	17
-- "E120"	17
-- "E078"	17
-- "E003"	16
-- "E102"	16
-- "E099"	16
-- "E041"	16
-- "E055"	16
-- "E051"	16
-- "E080"	16
-- "E058"	16
-- "E093"	16
-- "E067"	16
-- "E072"	16
-- "E064"	16
-- "E113"	16
-- "E015"	15
-- "E092"	15
-- "E114"	15
-- "E084"	15
-- "E103"	15
-- "E027"	15
-- "E060"	15
-- "E109"	14
-- "E089"	14
-- "E037"	14
-- "E095"	14
-- "E119"	14
-- "E046"	14
-- "E053"	14
-- "E017"	14
-- "E071"	14
-- "E076"	14
-- "E070"	14
-- "E007"	14
-- "E056"	14
-- "E097"	13
-- "E112"	13
-- "E025"	13
-- "E057"	12
-- "E115"	12
-- "E061"	12
-- "E024"	12
-- "E096"	12
-- "E094"	12
-- "E117"	11
-- "E019"	11
-- "E040"	11
-- "E108"	10
-- "E090"	10
-- "E062"	10
-- "E047"	9
-- "E012"	9


-- Your Q4 query identifies the highest number of delivered shipments, not the highest success rate.
SELECT
    staff_id,
    COUNT(*) AS total_shipments,
    COUNT(*) FILTER (
        WHERE status = 'Delivered'
    ) AS delivered_shipments,
    ROUND(
        COUNT(*) FILTER (WHERE status = 'Delivered') * 100.0
        / COUNT(*), 2
    ) AS success_rate
FROM shipments
GROUP BY staff_id
ORDER BY success_rate DESC;
-- "staff_id"	"total_shipments"	"delivered_shipments"	"success_rate"
-- "E012"	43	34	79.07
-- "E090"	47	37	78.72
-- "E108"	45	35	77.78
-- "E019"	49	38	77.55
-- "E024"	53	41	77.36
-- "E062"	44	34	77.27
-- "E057"	50	38	76.00
-- "E047"	37	28	75.68
-- "E117"	44	33	75.00
-- "E089"	53	39	73.58
-- "E115"	45	33	73.33
-- "E040"	41	30	73.17
-- "E037"	51	37	72.55
-- "E071"	51	37	72.55
-- "E114"	54	39	72.22
-- "E025"	46	33	71.74
-- "E094"	41	29	70.73
-- "E119"	47	33	70.21
-- "E007"	47	33	70.21
-- "E096"	40	28	70.00
-- "E061"	40	28	70.00
-- "E084"	50	35	70.00
-- "E120"	56	39	69.64
-- "E109"	46	32	69.57
-- "E095"	46	32	69.57
-- "E006"	55	38	69.09
-- "E099"	51	35	68.63
-- "E070"	44	30	68.18
-- "E076"	44	30	68.18
-- "E103"	47	32	68.09
-- "E027"	47	32	68.09
-- "E102"	50	34	68.00
-- "E050"	53	36	67.92
-- "E002"	53	36	67.92
-- "E059"	53	36	67.92
-- "E056"	43	29	67.44
-- "E060"	46	31	67.39
-- "E052"	61	41	67.21
-- "E118"	51	34	66.67
-- "E088"	54	36	66.67
-- "E015"	45	30	66.67
-- "E105"	54	36	66.67
-- "E067"	48	32	66.67
-- "E051"	48	32	66.67
-- "E017"	42	28	66.67
-- "E081"	65	43	66.15
-- "E003"	47	31	65.96
-- "E112"	38	25	65.79
-- "E039"	64	42	65.63
-- "E077"	55	36	65.45
-- "E041"	46	30	65.22
-- "E113"	46	30	65.22
-- "E026"	57	37	64.91
-- "E029"	51	33	64.71
-- "E033"	51	33	64.71
-- "E058"	45	29	64.44
-- "E064"	45	29	64.44
-- "E075"	56	36	64.29
-- "E092"	42	27	64.29
-- "E107"	53	34	64.15
-- "E043"	64	41	64.06
-- "E065"	47	30	63.83
-- "E072"	44	28	63.64
-- "E054"	55	35	63.64
-- "E074"	52	33	63.46
-- "E068"	49	31	63.27
-- "E091"	54	34	62.96
-- "E101"	51	32	62.75
-- "E082"	48	30	62.50
-- "E083"	53	33	62.26
-- "E028"	53	33	62.26
-- "E031"	53	33	62.26
-- "E046"	37	23	62.16
-- "E053"	37	23	62.16
-- "E042"	66	41	62.12
-- "E048"	58	36	62.07
-- "E093"	42	26	61.90
-- "E005"	55	34	61.82
-- "E085"	55	34	61.82
-- "E011"	52	32	61.54
-- "E009"	49	30	61.22
-- "E066"	56	34	60.71
-- "E116"	43	26	60.47
-- "E035"	43	26	60.47
-- "E110"	43	26	60.47
-- "E001"	48	29	60.42
-- "E079"	50	30	60.00
-- "E078"	42	25	59.52
-- "E097"	32	19	59.38
-- "E022"	41	24	58.54
-- "E098"	43	25	58.14
-- "E080"	38	22	57.89
-- "E010"	52	30	57.69
-- "E086"	47	27	57.45
-- "E063"	47	27	57.45
-- "E016"	54	31	57.41
-- "E100"	56	32	57.14
-- "E023"	44	25	56.82
-- "E055"	37	21	56.76
-- "E030"	53	30	56.60
-- "E020"	46	26	56.52
-- "E004"	57	32	56.14
-- "E013"	50	28	56.00
-- "E045"	38	21	55.26
-- "E106"	49	27	55.10
-- "E014"	40	22	55.00
-- "E036"	55	30	54.55
-- "E018"	41	22	53.66
-- "E073"	45	24	53.33
-- "E034"	59	31	52.54
-- "E087"	58	30	51.72
-- "E049"	47	24	51.06
-- "E111"	49	25	51.02
-- "E044"	51	26	50.98
-- "E038"	36	18	50.00
-- "E032"	48	24	50.00
-- "E069"	33	16	48.48
-- "E021"	49	22	44.90
-- "E104"	45	20	44.44
-- "E008"	45	19	42.22



select * from shipments;

-- Which staff members have the highest workload?
select staff_id, sum(transit_duration_hrs) as workload
from shipments
group by staff_id
order by workload;
-- "staff_id"	"workload"
-- "E080"	873
-- "E112"	912
-- "E094"	931
-- "E097"	940
-- "E047"	951
-- "E045"	961
-- "E061"	972
-- "E116"	1009
-- "E096"	1019
-- "E046"	1026
-- "E056"	1029
-- "E040"	1035
-- "E022"	1038
-- "E110"	1052
-- "E014"	1057
-- "E069"	1070
-- "E015"	1082
-- "E117"	1086
-- "E090"	1097
-- "E055"	1098
-- "E003"	1099
-- "E070"	1117
-- "E098"	1132
-- "E012"	1136
-- "E035"	1138
-- "E076"	1141
-- "E064"	1148
-- "E060"	1151
-- "E038"	1152
-- "E119"	1153
-- "E092"	1156
-- "E082"	1161
-- "E115"	1174
-- "E095"	1178
-- "E068"	1183
-- "E058"	1184
-- "E053"	1185
-- "E084"	1185
-- "E093"	1191
-- "E018"	1192
-- "E078"	1206
-- "E050"	1213
-- "E108"	1215
-- "E106"	1218
-- "E062"	1245
-- "E113"	1248
-- "E017"	1256
-- "E109"	1256
-- "E027"	1260
-- "E032"	1276
-- "E007"	1283
-- "E054"	1290
-- "E028"	1293
-- "E009"	1296
-- "E077"	1299
-- "E067"	1306
-- "E051"	1308
-- "E105"	1316
-- "E023"	1316
-- "E083"	1320
-- "E071"	1325
-- "E072"	1330
-- "E103"	1331
-- "E016"	1336
-- "E073"	1349
-- "E107"	1353
-- "E089"	1378
-- "E019"	1378
-- "E074"	1380
-- "E065"	1383
-- "E111"	1383
-- "E001"	1384
-- "E005"	1388
-- "E021"	1390
-- "E008"	1391
-- "E118"	1396
-- "E057"	1404
-- "E041"	1409
-- "E025"	1415
-- "E079"	1426
-- "E013"	1441
-- "E033"	1454
-- "E099"	1458
-- "E037"	1460
-- "E002"	1463
-- "E086"	1471
-- "E031"	1474
-- "E010"	1506
-- "E088"	1509
-- "E100"	1510
-- "E020"	1522
-- "E102"	1528
-- "E059"	1528
-- "E024"	1540
-- "E049"	1543
-- "E114"	1545
-- "E011"	1555
-- "E091"	1563
-- "E029"	1569
-- "E104"	1573
-- "E044"	1579
-- "E043"	1584
-- "E063"	1601
-- "E030"	1605
-- "E052"	1609
-- "E026"	1613
-- "E120"	1619
-- "E034"	1632
-- "E087"	1661
-- "E048"	1662
-- "E036"	1695
-- "E085"	1707
-- "E075"	1717
-- "E004"	1740
-- "E101"	1777
-- "E039"	1780
-- "E066"	1791
-- "E081"	1809
-- "E006"	1875
-- "E042"	2079


-- How is shipment workload distributed among staff members?
SELECT
    staff_id,
    COUNT(*) AS total_shipments,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM shipments), 2
    ) AS workload_percentage
FROM shipments
GROUP BY staff_id
ORDER BY total_shipments DESC;
-- "staff_id"	"total_shipments"	"workload_percentage"
-- "E042"	66	1.14
-- "E081"	65	1.12
-- "E039"	64	1.10
-- "E043"	64	1.10
-- "E052"	61	1.05
-- "E034"	59	1.02
-- "E048"	58	1.00
-- "E087"	58	1.00
-- "E026"	57	0.98
-- "E004"	57	0.98
-- "E075"	56	0.97
-- "E066"	56	0.97
-- "E120"	56	0.97
-- "E100"	56	0.97
-- "E036"	55	0.95
-- "E077"	55	0.95
-- "E085"	55	0.95
-- "E005"	55	0.95
-- "E006"	55	0.95
-- "E054"	55	0.95
-- "E105"	54	0.93
-- "E088"	54	0.93
-- "E114"	54	0.93
-- "E091"	54	0.93
-- "E016"	54	0.93
-- "E024"	53	0.91
-- "E002"	53	0.91
-- "E030"	53	0.91
-- "E083"	53	0.91
-- "E059"	53	0.91
-- "E050"	53	0.91
-- "E028"	53	0.91
-- "E031"	53	0.91
-- "E107"	53	0.91
-- "E089"	53	0.91
-- "E010"	52	0.90
-- "E011"	52	0.90
-- "E074"	52	0.90
-- "E071"	51	0.88
-- "E118"	51	0.88
-- "E099"	51	0.88
-- "E101"	51	0.88
-- "E033"	51	0.88
-- "E029"	51	0.88
-- "E037"	51	0.88
-- "E044"	51	0.88
-- "E102"	50	0.86
-- "E079"	50	0.86
-- "E084"	50	0.86
-- "E057"	50	0.86
-- "E013"	50	0.86
-- "E021"	49	0.84
-- "E009"	49	0.84
-- "E019"	49	0.84
-- "E106"	49	0.84
-- "E068"	49	0.84
-- "E111"	49	0.84
-- "E067"	48	0.83
-- "E082"	48	0.83
-- "E032"	48	0.83
-- "E051"	48	0.83
-- "E001"	48	0.83
-- "E007"	47	0.81
-- "E063"	47	0.81
-- "E103"	47	0.81
-- "E027"	47	0.81
-- "E065"	47	0.81
-- "E086"	47	0.81
-- "E049"	47	0.81
-- "E119"	47	0.81
-- "E003"	47	0.81
-- "E090"	47	0.81
-- "E060"	46	0.79
-- "E025"	46	0.79
-- "E020"	46	0.79
-- "E095"	46	0.79
-- "E109"	46	0.79
-- "E041"	46	0.79
-- "E113"	46	0.79
-- "E108"	45	0.78
-- "E115"	45	0.78
-- "E104"	45	0.78
-- "E058"	45	0.78
-- "E015"	45	0.78
-- "E073"	45	0.78
-- "E064"	45	0.78
-- "E008"	45	0.78
-- "E072"	44	0.76
-- "E023"	44	0.76
-- "E117"	44	0.76
-- "E070"	44	0.76
-- "E062"	44	0.76
-- "E076"	44	0.76
-- "E098"	43	0.74
-- "E116"	43	0.74
-- "E012"	43	0.74
-- "E110"	43	0.74
-- "E056"	43	0.74
-- "E035"	43	0.74
-- "E017"	42	0.72
-- "E093"	42	0.72
-- "E092"	42	0.72
-- "E078"	42	0.72
-- "E094"	41	0.71
-- "E022"	41	0.71
-- "E040"	41	0.71
-- "E018"	41	0.71
-- "E096"	40	0.69
-- "E061"	40	0.69
-- "E014"	40	0.69
-- "E080"	38	0.66
-- "E045"	38	0.66
-- "E112"	38	0.66
-- "E047"	37	0.64
-- "E055"	37	0.64
-- "E046"	37	0.64
-- "E053"	37	0.64
-- "E038"	36	0.62
-- "E069"	33	0.57
-- "E097"	32	0.55


-- Which staff members handle the most shipment attempts?
SELECT
    staff_id,
    COUNT(*) AS total_shipment_attempts,
    COUNT(*) FILTER (
        WHERE status = 'Delivered'
    ) AS successful_attempts,
    COUNT(*) FILTER (
        WHERE status != 'Delivered'
    ) AS unsuccessful_attempts
FROM shipments
GROUP BY staff_id
ORDER BY total_shipment_attempts DESC;
-- "staff_id"	"total_shipment_attempts"	"successful_attempts"	"unsuccessful_attempts"
-- "E042"	66	41	25
-- "E081"	65	43	22
-- "E039"	64	42	22
-- "E043"	64	41	23
-- "E052"	61	41	20
-- "E034"	59	31	28
-- "E048"	58	36	22
-- "E087"	58	30	28
-- "E026"	57	37	20
-- "E004"	57	32	25
-- "E075"	56	36	20
-- "E066"	56	34	22
-- "E120"	56	39	17
-- "E100"	56	32	24
-- "E036"	55	30	25
-- "E077"	55	36	19
-- "E085"	55	34	21
-- "E005"	55	34	21
-- "E006"	55	38	17
-- "E054"	55	35	20
-- "E105"	54	36	18
-- "E088"	54	36	18
-- "E114"	54	39	15
-- "E091"	54	34	20
-- "E016"	54	31	23
-- "E024"	53	41	12
-- "E002"	53	36	17
-- "E030"	53	30	23
-- "E083"	53	33	20
-- "E059"	53	36	17
-- "E050"	53	36	17
-- "E028"	53	33	20
-- "E031"	53	33	20
-- "E107"	53	34	19
-- "E089"	53	39	14
-- "E010"	52	30	22
-- "E011"	52	32	20
-- "E074"	52	33	19
-- "E071"	51	37	14
-- "E118"	51	34	17
-- "E099"	51	35	16
-- "E101"	51	32	19
-- "E033"	51	33	18
-- "E029"	51	33	18
-- "E037"	51	37	14
-- "E044"	51	26	25
-- "E102"	50	34	16
-- "E079"	50	30	20
-- "E084"	50	35	15
-- "E057"	50	38	12
-- "E013"	50	28	22
-- "E021"	49	22	27
-- "E009"	49	30	19
-- "E019"	49	38	11
-- "E106"	49	27	22
-- "E068"	49	31	18
-- "E111"	49	25	24
-- "E067"	48	32	16
-- "E082"	48	30	18
-- "E032"	48	24	24
-- "E051"	48	32	16
-- "E001"	48	29	19
-- "E007"	47	33	14
-- "E063"	47	27	20
-- "E103"	47	32	15
-- "E027"	47	32	15
-- "E065"	47	30	17
-- "E086"	47	27	20
-- "E049"	47	24	23
-- "E119"	47	33	14
-- "E003"	47	31	16
-- "E090"	47	37	10
-- "E060"	46	31	15
-- "E025"	46	33	13
-- "E020"	46	26	20
-- "E095"	46	32	14
-- "E109"	46	32	14
-- "E041"	46	30	16
-- "E113"	46	30	16
-- "E108"	45	35	10
-- "E115"	45	33	12
-- "E104"	45	20	25
-- "E058"	45	29	16
-- "E015"	45	30	15
-- "E073"	45	24	21
-- "E064"	45	29	16
-- "E008"	45	19	26
-- "E072"	44	28	16
-- "E023"	44	25	19
-- "E117"	44	33	11
-- "E070"	44	30	14
-- "E062"	44	34	10
-- "E076"	44	30	14
-- "E098"	43	25	18
-- "E116"	43	26	17
-- "E012"	43	34	9
-- "E110"	43	26	17
-- "E056"	43	29	14
-- "E035"	43	26	17
-- "E017"	42	28	14
-- "E093"	42	26	16
-- "E092"	42	27	15
-- "E078"	42	25	17
-- "E094"	41	29	12
-- "E022"	41	24	17
-- "E040"	41	30	11
-- "E018"	41	22	19
-- "E096"	40	28	12
-- "E061"	40	28	12
-- "E014"	40	22	18
-- "E080"	38	22	16
-- "E045"	38	21	17
-- "E112"	38	25	13
-- "E047"	37	28	9
-- "E055"	37	21	16
-- "E046"	37	23	14
-- "E053"	37	23	14
-- "E038"	36	18	18
-- "E069"	33	16	17
-- "E097"	32	19	13

-- Are some staff members handling significantly more shipments than others?
WITH staff_workload AS (
    SELECT
        staff_id,
        COUNT(*) AS total_shipments
    FROM shipments
    GROUP BY staff_id
)
SELECT
    staff_id,
    total_shipments,
    ROUND(AVG(total_shipments) OVER (), 2) AS average_shipments,
    CASE
        WHEN total_shipments > AVG(total_shipments) OVER ()
            THEN 'Above Average'
        WHEN total_shipments < AVG(total_shipments) OVER ()
            THEN 'Below Average'
        ELSE 'Average'
    END AS workload_category
FROM staff_workload
ORDER BY total_shipments DESC;WITH staff_workload AS (
    SELECT
        staff_id,
        COUNT(*) AS total_shipments
    FROM shipments
    GROUP BY staff_id
)
SELECT
    staff_id,
    total_shipments,
    ROUND(AVG(total_shipments) OVER (), 2) AS average_shipments,
    CASE
        WHEN total_shipments > AVG(total_shipments) OVER ()
            THEN 'Above Average'
        WHEN total_shipments < AVG(total_shipments) OVER ()
            THEN 'Below Average'
        ELSE 'Average'
    END AS workload_category
FROM staff_workload
ORDER BY total_shipments DESC;
WITH staff_workload AS (
    SELECT
        staff_id,
        COUNT(*) AS total_shipments
    FROM shipments
    GROUP BY staff_id
)
SELECT
    staff_id,
    total_shipments,
    ROUND(AVG(total_shipments) OVER (), 2) AS average_shipments,
    CASE
        WHEN total_shipments > AVG(total_shipments) OVER ()
            THEN 'Above Average'
        WHEN total_shipments < AVG(total_shipments) OVER ()
            THEN 'Below Average'
        ELSE 'Average'
    END AS workload_category
FROM staff_workload
ORDER BY total_shipments DESC;
-- "staff_id"	"total_shipments"	"average_shipments"	"workload_category"
-- "E042"	66	48.33	"Above Average"
-- "E081"	65	48.33	"Above Average"
-- "E039"	64	48.33	"Above Average"
-- "E043"	64	48.33	"Above Average"
-- "E052"	61	48.33	"Above Average"
-- "E034"	59	48.33	"Above Average"
-- "E048"	58	48.33	"Above Average"
-- "E087"	58	48.33	"Above Average"
-- "E026"	57	48.33	"Above Average"
-- "E004"	57	48.33	"Above Average"
-- "E075"	56	48.33	"Above Average"
-- "E066"	56	48.33	"Above Average"
-- "E120"	56	48.33	"Above Average"
-- "E100"	56	48.33	"Above Average"
-- "E036"	55	48.33	"Above Average"
-- "E077"	55	48.33	"Above Average"
-- "E085"	55	48.33	"Above Average"
-- "E005"	55	48.33	"Above Average"
-- "E006"	55	48.33	"Above Average"
-- "E054"	55	48.33	"Above Average"
-- "E105"	54	48.33	"Above Average"
-- "E088"	54	48.33	"Above Average"
-- "E114"	54	48.33	"Above Average"
-- "E091"	54	48.33	"Above Average"
-- "E016"	54	48.33	"Above Average"
-- "E024"	53	48.33	"Above Average"
-- "E002"	53	48.33	"Above Average"
-- "E030"	53	48.33	"Above Average"
-- "E083"	53	48.33	"Above Average"
-- "E059"	53	48.33	"Above Average"
-- "E050"	53	48.33	"Above Average"
-- "E028"	53	48.33	"Above Average"
-- "E031"	53	48.33	"Above Average"
-- "E107"	53	48.33	"Above Average"
-- "E089"	53	48.33	"Above Average"
-- "E010"	52	48.33	"Above Average"
-- "E011"	52	48.33	"Above Average"
-- "E074"	52	48.33	"Above Average"
-- "E071"	51	48.33	"Above Average"
-- "E118"	51	48.33	"Above Average"
-- "E099"	51	48.33	"Above Average"
-- "E101"	51	48.33	"Above Average"
-- "E033"	51	48.33	"Above Average"
-- "E029"	51	48.33	"Above Average"
-- "E037"	51	48.33	"Above Average"
-- "E044"	51	48.33	"Above Average"
-- "E102"	50	48.33	"Above Average"
-- "E079"	50	48.33	"Above Average"
-- "E084"	50	48.33	"Above Average"
-- "E057"	50	48.33	"Above Average"
-- "E013"	50	48.33	"Above Average"
-- "E021"	49	48.33	"Above Average"
-- "E009"	49	48.33	"Above Average"
-- "E019"	49	48.33	"Above Average"
-- "E106"	49	48.33	"Above Average"
-- "E068"	49	48.33	"Above Average"
-- "E111"	49	48.33	"Above Average"
-- "E067"	48	48.33	"Below Average"
-- "E082"	48	48.33	"Below Average"
-- "E032"	48	48.33	"Below Average"
-- "E051"	48	48.33	"Below Average"
-- "E001"	48	48.33	"Below Average"
-- "E007"	47	48.33	"Below Average"
-- "E063"	47	48.33	"Below Average"
-- "E103"	47	48.33	"Below Average"
-- "E027"	47	48.33	"Below Average"
-- "E065"	47	48.33	"Below Average"
-- "E086"	47	48.33	"Below Average"
-- "E049"	47	48.33	"Below Average"
-- "E119"	47	48.33	"Below Average"
-- "E003"	47	48.33	"Below Average"
-- "E090"	47	48.33	"Below Average"
-- "E060"	46	48.33	"Below Average"
-- "E025"	46	48.33	"Below Average"
-- "E020"	46	48.33	"Below Average"
-- "E095"	46	48.33	"Below Average"
-- "E109"	46	48.33	"Below Average"
-- "E041"	46	48.33	"Below Average"
-- "E113"	46	48.33	"Below Average"
-- "E108"	45	48.33	"Below Average"
-- "E115"	45	48.33	"Below Average"
-- "E104"	45	48.33	"Below Average"
-- "E058"	45	48.33	"Below Average"
-- "E015"	45	48.33	"Below Average"
-- "E073"	45	48.33	"Below Average"
-- "E064"	45	48.33	"Below Average"
-- "E008"	45	48.33	"Below Average"
-- "E072"	44	48.33	"Below Average"
-- "E023"	44	48.33	"Below Average"
-- "E117"	44	48.33	"Below Average"
-- "E070"	44	48.33	"Below Average"
-- "E062"	44	48.33	"Below Average"
-- "E076"	44	48.33	"Below Average"
-- "E098"	43	48.33	"Below Average"
-- "E116"	43	48.33	"Below Average"
-- "E012"	43	48.33	"Below Average"
-- "E110"	43	48.33	"Below Average"
-- "E056"	43	48.33	"Below Average"
-- "E035"	43	48.33	"Below Average"
-- "E017"	42	48.33	"Below Average"
-- "E093"	42	48.33	"Below Average"
-- "E092"	42	48.33	"Below Average"
-- "E078"	42	48.33	"Below Average"
-- "E094"	41	48.33	"Below Average"
-- "E022"	41	48.33	"Below Average"
-- "E040"	41	48.33	"Below Average"
-- "E018"	41	48.33	"Below Average"
-- "E096"	40	48.33	"Below Average"
-- "E061"	40	48.33	"Below Average"
-- "E014"	40	48.33	"Below Average"
-- "E080"	38	48.33	"Below Average"
-- "E045"	38	48.33	"Below Average"
-- "E112"	38	48.33	"Below Average"
-- "E047"	37	48.33	"Below Average"
-- "E055"	37	48.33	"Below Average"
-- "E046"	37	48.33	"Below Average"
-- "E053"	37	48.33	"Below Average"
-- "E038"	36	48.33	"Below Average"
-- "E069"	33	48.33	"Below Average"
-- "E097"	32	48.33	"Below Average"



select * from shipments;
-- Q1. Which vehicles are used for the highest number of shipments?
select vehicle_id,count(*) as no_ship
from shipments
group by vehicle_id
order by no_ship desc;
-- "vehicle_id"	"no_ship"
-- "V060"	79

-- Q2. Which vehicles cover the highest total distance?
select vehicle_id,sum(distance_km) as total_distance
from shipments
group by vehicle_id
order by total_distance desc;
-- "vehicle_id"	"total_distance"
-- "V062"	76348.44

-- Q3. What is the average distance covered per vehicle?
SELECT
    vehicle_id,
    ROUND(AVG(distance_km), 2) AS avg_distance_km,
    COUNT(*) AS total_shipments
FROM shipments
GROUP BY vehicle_id
ORDER BY avg_distance_km DESC;
-- "vehicle_id"	"avg_distance_km"	"total_shipments"
-- "V020"	1086.47	69
-- "V046"	1083.64	64
-- "V062"	1060.40	72
-- "V070"	1030.31	57
-- "V015"	1029.69	62
-- "V006"	1025.71	54
-- "V034"	1025.22	69
-- "V044"	1018.06	73
-- "V017"	1013.10	64
-- "V056"	1012.87	61
-- "V087"	984.04	70
-- "V075"	983.11	59
-- "V045"	980.01	64
-- "V080"	978.84	60
-- "V012"	976.18	69
-- "V036"	973.08	67
-- "V027"	969.87	77
-- "V038"	968.06	70
-- "V037"	966.81	67
-- "V032"	965.82	51
-- "V079"	964.73	57
-- "V089"	962.44	61
-- "V024"	960.96	66
-- "V050"	959.48	56
-- "V010"	954.61	53
-- "V003"	951.12	67
-- "V023"	950.55	57
-- "V005"	949.23	64
-- "V029"	945.58	66
-- "V011"	945.12	71
-- "V022"	943.93	72
-- "V002"	939.26	61
-- "V081"	938.66	68
-- "V058"	936.83	66
-- "V047"	936.18	68
-- "V083"	933.57	55
-- "V086"	930.28	65
-- "V063"	929.08	55
-- "V054"	928.02	67
-- "V067"	927.16	60
-- "V077"	925.77	71
-- "V084"	924.91	68
-- "V039"	921.42	57
-- "V007"	921.28	62
-- "V031"	919.50	58
-- "V076"	917.59	65
-- "V018"	911.90	78
-- "V048"	907.89	59
-- "V078"	907.06	68
-- "V088"	905.64	61
-- "V013"	905.60	49
-- "V035"	903.68	66
-- "V004"	902.49	60
-- "V057"	897.50	75
-- "V065"	896.79	55
-- "V016"	896.28	71
-- "V064"	895.79	49
-- "V019"	895.29	67
-- "V030"	893.95	61
-- "V069"	893.86	78
-- "V042"	889.97	60
-- "V055"	888.36	65
-- "V008"	887.86	63
-- "V061"	885.93	68
-- "V033"	885.75	69
-- "V028"	885.43	54
-- "V043"	882.09	59
-- "V068"	878.23	68
-- "V052"	876.28	71
-- "V001"	875.61	73
-- "V072"	870.42	63
-- "V009"	858.54	69
-- "V060"	854.09	79
-- "V021"	848.58	61
-- "V059"	848.15	72
-- "V049"	847.04	64
-- "V071"	846.60	63
-- "V085"	846.11	75
-- "V014"	842.46	70
-- "V073"	840.71	70
-- "V082"	837.44	69
-- "V053"	834.19	69
-- "V090"	831.14	57
-- "V074"	828.13	68
-- "V025"	817.30	73
-- "V026"	817.19	69
-- "V041"	806.92	57
-- "V051"	799.28	40
-- "V066"	797.31	75
-- "V040"	770.88	55


-- Q4. Which vehicles have the lowest utilization?
SELECT
    vehicle_id,
    COUNT(*) AS total_shipments,
    ROUND(SUM(distance_km), 2) AS total_distance_km
FROM shipments
GROUP BY vehicle_id
ORDER BY total_shipments ASC;
-- "vehicle_id"	"total_shipments"	"total_distance_km"
-- "V051"	40	31971.35
-- "V013"	49	44374.24
-- "V064"	49	43893.82
-- "V032"	51	49256.73
-- "V010"	53	50594.55
-- "V006"	54	55388.36
-- "V028"	54	47813.44
-- "V083"	55	51346.35
-- "V065"	55	49323.43
-- "V063"	55	51099.62
-- "V040"	55	42398.65
-- "V050"	56	53730.95
-- "V079"	57	54989.37
-- "V090"	57	47375.06
-- "V023"	57	54181.17
-- "V041"	57	45994.62
-- "V070"	57	58727.50
-- "V039"	57	52520.66
-- "V031"	58	53330.98
-- "V043"	59	52043.11
-- "V048"	59	53565.44
-- "V075"	59	58003.70
-- "V067"	60	55629.68
-- "V080"	60	58730.21
-- "V042"	60	53398.09
-- "V004"	60	54149.69
-- "V002"	61	57294.62
-- "V089"	61	58709.09
-- "V056"	61	61785.37
-- "V088"	61	55243.87
-- "V030"	61	54530.76
-- "V021"	61	51763.37
-- "V007"	62	57119.23
-- "V015"	62	63840.68
-- "V008"	63	55935.06
-- "V072"	63	54836.68
-- "V071"	63	53336.08
-- "V017"	64	64838.37
-- "V005"	64	60750.70
-- "V049"	64	54210.81
-- "V045"	64	62720.44
-- "V046"	64	69353.21
-- "V076"	65	59643.43
-- "V086"	65	60468.34
-- "V055"	65	57743.24
-- "V029"	66	62408.26
-- "V035"	66	59642.63
-- "V024"	66	63423.36
-- "V058"	66	61830.70
-- "V003"	67	63725.03
-- "V019"	67	59984.27
-- "V054"	67	62177.40
-- "V036"	67	65196.54
-- "V037"	67	64776.22
-- "V074"	68	56312.93
-- "V078"	68	61680.12
-- "V068"	68	59719.60
-- "V061"	68	60243.33
-- "V047"	68	63659.95
-- "V081"	68	63828.68
-- "V084"	68	62894.16
-- "V012"	69	67356.68
-- "V009"	69	59239.15
-- "V020"	69	74966.21
-- "V034"	69	70740.39
-- "V026"	69	56385.92
-- "V082"	69	57783.66
-- "V053"	69	57559.37
-- "V033"	69	61116.49
-- "V014"	70	58972.46
-- "V073"	70	58849.41
-- "V038"	70	67764.49
-- "V087"	70	68882.54
-- "V016"	71	63635.60
-- "V052"	71	62215.79
-- "V077"	71	65729.65
-- "V011"	71	67103.56
-- "V059"	72	61066.89
-- "V062"	72	76348.44
-- "V022"	72	67963.11
-- "V025"	73	59662.83
-- "V001"	73	63919.33
-- "V044"	73	74318.22
-- "V057"	75	67312.62
-- "V085"	75	63458.54
-- "V066"	75	59798.47
-- "V027"	77	74680.26
-- "V069"	78	69721.30
-- "V018"	78	71128.51
-- "V060"	79	67473.47

-- Q5. Which vehicle types are used most frequently?
SELECT
    v.vehicle_type,
    COUNT(s.vehicle_id) AS total_shipments,
    COUNT(DISTINCT v.vehicle_id) AS total_vehicles
FROM vehicles v
JOIN shipments s
    ON v.vehicle_id = s.vehicle_id
GROUP BY v.vehicle_type
ORDER BY total_shipments DESC;
-- "vehicle_type"	"total_shipments"	"total_vehicles"
-- "Mini Truck"	1739	27
-- "Trailer"	1608	25
-- "Container Truck"	1505	24
-- "Refrigerated Truck"	948	14




	
select * from shipments;
-- Q1. Which vehicles have the highest shipment success rate?
SELECT 
    vehicle_id, 
    COUNT(*) FILTER (WHERE status = 'Delivered') AS delivered_count,
    ROUND(
        (COUNT(*) FILTER (WHERE status = 'Delivered') * 100.0) / COUNT(*), 
        2
    ) AS success_rate
FROM shipments
GROUP BY vehicle_id
ORDER BY success_rate DESC;
-- "vehicle_id"	"delivered_count"	"success_rate"
-- "V017"	49	76.56
-- "V042"	45	75.00
-- "V005"	48	75.00
-- "V006"	40	74.07
-- "V001"	54	73.97
-- "V090"	42	73.68
-- "V046"	47	73.44
-- "V031"	42	72.41
-- "V088"	44	72.13
-- "V004"	43	71.67
-- "V074"	48	70.59
-- "V056"	43	70.49
-- "V024"	46	69.70
-- "V058"	46	69.70
-- "V009"	48	69.57
-- "V034"	48	69.57
-- "V061"	47	69.12
-- "V011"	49	69.01
-- "V002"	42	68.85
-- "V008"	43	68.25
-- "V026"	47	68.12
-- "V018"	53	67.95
-- "V076"	44	67.69
-- "V084"	46	67.65
-- "V077"	48	67.61
-- "V089"	41	67.21
-- "V021"	41	67.21
-- "V073"	47	67.14
-- "V057"	50	66.67
-- "V028"	36	66.67
-- "V067"	40	66.67
-- "V047"	45	66.18
-- "V086"	43	66.15
-- "V083"	36	65.45
-- "V069"	51	65.38
-- "V055"	42	64.62
-- "V048"	38	64.41
-- "V038"	45	64.29
-- "V003"	43	64.18
-- "V020"	44	63.77
-- "V035"	42	63.64
-- "V080"	38	63.33
-- "V060"	50	63.29
-- "V013"	31	63.27
-- "V079"	36	63.16
-- "V044"	46	63.01
-- "V015"	39	62.90
-- "V036"	42	62.69
-- "V054"	42	62.69
-- "V085"	47	62.67
-- "V050"	35	62.50
-- "V033"	43	62.32
-- "V030"	38	62.30
-- "V029"	41	62.12
-- "V052"	44	61.97
-- "V016"	44	61.97
-- "V081"	42	61.76
-- "V025"	45	61.64
-- "V087"	43	61.43
-- "V070"	35	61.40
-- "V039"	35	61.40
-- "V059"	44	61.11
-- "V043"	36	61.02
-- "V082"	42	60.87
-- "V010"	32	60.38
-- "V014"	42	60.00
-- "V022"	43	59.72
-- "V041"	34	59.65
-- "V023"	34	59.65
-- "V012"	41	59.42
-- "V053"	41	59.42
-- "V064"	29	59.18
-- "V032"	30	58.82
-- "V062"	42	58.33
-- "V065"	32	58.18
-- "V049"	37	57.81
-- "V068"	39	57.35
-- "V071"	36	57.14
-- "V037"	38	56.72
-- "V066"	42	56.00
-- "V075"	33	55.93
-- "V072"	35	55.56
-- "V078"	37	54.41
-- "V019"	36	53.73
-- "V045"	34	53.13
-- "V051"	21	52.50
-- "V063"	28	50.91
-- "V027"	39	50.65
-- "V040"	27	49.09
-- "V007"	30	48.39

-- Q2. Which vehicles experience the most unsuccessful shipment attempts?
SELECT
    vehicle_id,
    COUNT(*) AS total_shipments,
    COUNT(*) FILTER (WHERE status <> 'Delivered') AS unsuccessful_shipments
FROM shipments
GROUP BY vehicle_id
ORDER BY unsuccessful_shipments DESC;
-- "vehicle_id"	"total_shipments"	"unsuccessful_shipments"
-- "V027"	77	38
-- "V066"	75	33
-- "V007"	62	32
-- "V019"	67	31
-- "V078"	68	31
-- "V062"	72	30
-- "V045"	64	30
-- "V037"	67	29
-- "V022"	72	29
-- "V068"	68	29
-- "V060"	79	29
-- "V012"	69	28
-- "V014"	70	28
-- "V085"	75	28
-- "V053"	69	28
-- "V025"	73	28
-- "V072"	63	28
-- "V059"	72	28
-- "V040"	55	28
-- "V049"	64	27
-- "V082"	69	27
-- "V087"	70	27
-- "V069"	78	27
-- "V052"	71	27
-- "V016"	71	27
-- "V063"	55	27
-- "V044"	73	27
-- "V071"	63	27
-- "V081"	68	26
-- "V033"	69	26
-- "V075"	59	26
-- "V036"	67	25
-- "V054"	67	25
-- "V038"	70	25
-- "V029"	66	25
-- "V020"	69	25
-- "V018"	78	25
-- "V057"	75	25
-- "V003"	67	24
-- "V035"	66	24
-- "V030"	61	23
-- "V043"	59	23
-- "V047"	68	23
-- "V065"	55	23
-- "V015"	62	23
-- "V073"	70	23
-- "V023"	57	23
-- "V055"	65	23
-- "V041"	57	23
-- "V077"	71	23
-- "V026"	69	22
-- "V086"	65	22
-- "V039"	57	22
-- "V084"	68	22
-- "V070"	57	22
-- "V011"	71	22
-- "V080"	60	22
-- "V079"	57	21
-- "V048"	59	21
-- "V034"	69	21
-- "V032"	51	21
-- "V009"	69	21
-- "V010"	53	21
-- "V061"	68	21
-- "V050"	56	21
-- "V076"	65	21
-- "V064"	49	20
-- "V089"	61	20
-- "V074"	68	20
-- "V024"	66	20
-- "V021"	61	20
-- "V008"	63	20
-- "V058"	66	20
-- "V067"	60	20
-- "V051"	40	19
-- "V001"	73	19
-- "V083"	55	19
-- "V002"	61	19
-- "V056"	61	18
-- "V013"	49	18
-- "V028"	54	18
-- "V004"	60	17
-- "V046"	64	17
-- "V088"	61	17
-- "V031"	58	16
-- "V005"	64	16
-- "V017"	64	15
-- "V090"	57	15
-- "V042"	60	15
-- "V006"	54	14


-- Q3. Which vehicles have the highest average transit duration?
SELECT
    vehicle_id,
    COUNT(*) AS total_shipments,
    ROUND(AVG(transit_duration_hrs), 2) AS avg_transit_hours
FROM shipments
GROUP BY vehicle_id
ORDER BY avg_transit_hours DESC;

-- "vehicle_id"	"total_shipments"	"avg_transit_hours"
-- "V027"	77	33.23
-- "V062"	72	32.56
-- "V015"	62	32.37
-- "V083"	55	30.89
-- "V050"	56	30.71
-- "V034"	69	30.68
-- "V045"	64	30.56
-- "V070"	57	30.30
-- "V023"	57	30.28
-- "V030"	61	30.28
-- "V036"	67	30.13
-- "V080"	60	30.10
-- "V032"	51	30.00
-- "V038"	70	29.94
-- "V078"	68	29.72
-- "V056"	61	29.70
-- "V020"	69	29.62
-- "V017"	64	29.53
-- "V011"	71	29.49
-- "V046"	64	29.25
-- "V037"	67	29.21
-- "V022"	72	29.14
-- "V044"	73	29.08
-- "V019"	67	29.06
-- "V047"	68	29.01
-- "V081"	68	28.90
-- "V087"	70	28.89
-- "V089"	61	28.87
-- "V007"	62	28.76
-- "V002"	61	28.75
-- "V003"	67	28.60
-- "V012"	69	28.58
-- "V061"	68	28.49
-- "V065"	55	28.47
-- "V067"	60	28.42
-- "V086"	65	28.25
-- "V031"	58	28.24
-- "V072"	63	28.24
-- "V024"	66	28.14
-- "V029"	66	28.08
-- "V075"	59	27.93
-- "V063"	55	27.87
-- "V079"	57	27.84
-- "V006"	54	27.83
-- "V069"	78	27.71
-- "V052"	71	27.69
-- "V068"	68	27.51
-- "V043"	59	27.42
-- "V013"	49	27.35
-- "V008"	63	27.27
-- "V039"	57	27.26
-- "V048"	59	27.22
-- "V042"	60	27.15
-- "V057"	75	27.07
-- "V076"	65	26.91
-- "V058"	66	26.88
-- "V004"	60	26.85
-- "V055"	65	26.83
-- "V053"	69	26.77
-- "V010"	53	26.75
-- "V085"	75	26.72
-- "V060"	79	26.70
-- "V082"	69	26.64
-- "V054"	67	26.64
-- "V051"	40	26.60
-- "V021"	61	26.51
-- "V064"	49	26.49
-- "V018"	78	26.46
-- "V005"	64	26.44
-- "V014"	70	26.29
-- "V028"	54	26.28
-- "V071"	63	26.27
-- "V025"	73	26.01
-- "V033"	69	25.96
-- "V035"	66	25.91
-- "V001"	73	25.89
-- "V049"	64	25.84
-- "V016"	71	25.79
-- "V040"	55	25.67
-- "V084"	68	25.63
-- "V088"	61	25.36
-- "V073"	70	25.34
-- "V066"	75	25.20
-- "V077"	71	24.86
-- "V009"	69	24.01
-- "V059"	72	23.71
-- "V074"	68	23.41
-- "V041"	57	23.33
-- "V090"	57	23.12
-- "V026"	69	22.61

-- Q4. Which vehicles cover longer distances with shorter transit durations?
SELECT
    vehicle_id,
    COUNT(*) AS total_shipments,
    ROUND(AVG(distance_km), 2) AS avg_distance_km,
    ROUND(AVG(transit_duration_hrs), 2) AS avg_transit_hours,
    ROUND(
        AVG(distance_km) / NULLIF(AVG(transit_duration_hrs), 0),
        2
    ) AS avg_speed_kmph
FROM shipments
GROUP BY vehicle_id
HAVING COUNT(*) >= 10
ORDER BY avg_speed_kmph DESC;
-- "vehicle_id"	"total_shipments"	"avg_distance_km"	"avg_transit_hours"	"avg_speed_kmph"
-- "V077"	71	925.77	24.86	37.24
-- "V046"	64	1083.64	29.25	37.05
-- "V006"	54	1025.71	27.83	36.85
-- "V020"	69	1086.47	29.62	36.68
-- "V026"	69	817.19	22.61	36.14
-- "V084"	68	924.91	25.63	36.08
-- "V090"	57	831.14	23.12	35.94
-- "V005"	64	949.23	26.44	35.90
-- "V059"	72	848.15	23.71	35.77
-- "V009"	69	858.54	24.01	35.75
-- "V088"	61	905.64	25.36	35.71
-- "V010"	53	954.61	26.75	35.68
-- "V074"	68	828.13	23.41	35.37
-- "V075"	59	983.11	27.93	35.20
-- "V044"	73	1018.06	29.08	35.01
-- "V035"	66	903.68	25.91	34.88
-- "V058"	66	936.83	26.88	34.85
-- "V054"	67	928.02	26.64	34.83
-- "V016"	71	896.28	25.79	34.75
-- "V079"	57	964.73	27.84	34.65
-- "V041"	57	806.92	23.33	34.58
-- "V018"	78	911.90	26.46	34.46
-- "V017"	64	1013.10	29.53	34.31
-- "V012"	69	976.18	28.58	34.16
-- "V024"	66	960.96	28.14	34.15
-- "V033"	69	885.75	25.96	34.12
-- "V076"	65	917.59	26.91	34.10
-- "V056"	61	1012.87	29.70	34.10
-- "V087"	70	984.04	28.89	34.07
-- "V070"	57	1030.31	30.30	34.01
-- "V001"	73	875.61	25.89	33.82
-- "V064"	49	895.79	26.49	33.82
-- "V039"	57	921.42	27.26	33.80
-- "V028"	54	885.43	26.28	33.70
-- "V029"	66	945.58	28.08	33.68
-- "V004"	60	902.49	26.85	33.61
-- "V034"	69	1025.22	30.68	33.42
-- "V048"	59	907.89	27.22	33.35
-- "V089"	61	962.44	28.87	33.34
-- "V063"	55	929.08	27.87	33.33
-- "V003"	67	951.12	28.60	33.26
-- "V073"	70	840.71	25.34	33.17
-- "V057"	75	897.50	27.07	33.16
-- "V013"	49	905.60	27.35	33.12
-- "V055"	65	888.36	26.83	33.11
-- "V037"	67	966.81	29.21	33.10
-- "V086"	65	930.28	28.25	32.93
-- "V042"	60	889.97	27.15	32.78
-- "V049"	64	847.04	25.84	32.78
-- "V002"	61	939.26	28.75	32.67
-- "V067"	60	927.16	28.42	32.63
-- "V062"	72	1060.40	32.56	32.57
-- "V031"	58	919.50	28.24	32.56
-- "V008"	63	887.86	27.27	32.56
-- "V080"	60	978.84	30.10	32.52
-- "V081"	68	938.66	28.90	32.48
-- "V022"	72	943.93	29.14	32.39
-- "V038"	70	968.06	29.94	32.33
-- "V036"	67	973.08	30.13	32.29
-- "V047"	68	936.18	29.01	32.27
-- "V069"	78	893.86	27.71	32.26
-- "V071"	63	846.60	26.27	32.23
-- "V032"	51	965.82	30.00	32.19
-- "V043"	59	882.09	27.42	32.17
-- "V045"	64	980.01	30.56	32.07
-- "V011"	71	945.12	29.49	32.05
-- "V014"	70	842.46	26.29	32.05
-- "V007"	62	921.28	28.76	32.04
-- "V021"	61	848.58	26.51	32.01
-- "V060"	79	854.09	26.70	31.99
-- "V068"	68	878.23	27.51	31.92
-- "V015"	62	1029.69	32.37	31.81
-- "V085"	75	846.11	26.72	31.67
-- "V052"	71	876.28	27.69	31.65
-- "V066"	75	797.31	25.20	31.64
-- "V065"	55	896.79	28.47	31.50
-- "V082"	69	837.44	26.64	31.44
-- "V025"	73	817.30	26.01	31.42
-- "V023"	57	950.55	30.28	31.39
-- "V050"	56	959.48	30.71	31.24
-- "V053"	69	834.19	26.77	31.16
-- "V061"	68	885.93	28.49	31.10
-- "V072"	63	870.42	28.24	30.82
-- "V019"	67	895.29	29.06	30.81
-- "V078"	68	907.06	29.72	30.52
-- "V083"	55	933.57	30.89	30.22
-- "V051"	40	799.28	26.60	30.05
-- "V040"	55	770.88	25.67	30.03
-- "V030"	61	893.95	30.28	29.52
-- "V027"	77	969.87	33.23	29.18



-- Q1. Which staff members and vehicles handle the most shipments together?
SELECT
    staff_id,
    vehicle_id,
    COUNT(*) AS total_shipments,
    COUNT(*) FILTER (
        WHERE status = 'Delivered'
    ) AS delivered_shipments,
    COUNT(*) FILTER (
        WHERE status <> 'Delivered'
    ) AS unsuccessful_shipments
FROM shipments
GROUP BY staff_id, vehicle_id
ORDER BY total_shipments DESC
LIMIT 10;
-- "staff_id"	"vehicle_id"	"total_shipments"	"delivered_shipments"	"unsuccessful_shipments"
-- "E081"	"V036"	4	2	2
-- "E102"	"V049"	4	1	3
-- "E062"	"V069"	4	4	0
-- "E005"	"V060"	4	1	3
-- "E046"	"V038"	4	4	0
-- "E039"	"V078"	4	1	3
-- "E020"	"V057"	4	3	1
-- "E060"	"V033"	4	3	1
-- "E090"	"V052"	4	4	0
-- "E043"	"V057"	4	3	1

-- Q2. Which staff–vehicle combinations have the highest shipment success rate?
SELECT
    staff_id,
    vehicle_id,
    COUNT(*) AS total_shipments,
    COUNT(*) FILTER (
        WHERE status = 'Delivered'
    ) AS delivered_shipments,
    ROUND(
        COUNT(*) FILTER (WHERE status = 'Delivered') * 100.0
        / COUNT(*), 2
    ) AS success_rate
FROM shipments
GROUP BY staff_id, vehicle_id
ORDER BY success_rate DESC
LIMIT 10;
-- "staff_id"	"vehicle_id"	"total_shipments"	"delivered_shipments"	"success_rate"
-- "E019"	"V046"	2	2	100.00
-- "E033"	"V049"	1	1	100.00
-- "E018"	"V038"	1	1	100.00
-- "E016"	"V052"	1	1	100.00
-- "E080"	"V055"	1	1	100.00
-- "E088"	"V009"	1	1	100.00
-- "E120"	"V069"	2	2	100.00
-- "E119"	"V074"	1	1	100.00
-- "E095"	"V012"	2	2	100.00
-- "E074"	"V072"	1	1	100.00
-- Q3. Which vehicles and staff members contribute most to overall logistics operations?
SELECT
    staff_id,
    vehicle_id,
    COUNT(*) AS total_shipments,
    ROUND(SUM(distance_km), 2) AS total_distance_km,
    ROUND(SUM(transit_duration_hrs), 2) AS total_transit_hours,
    ROUND(
        COUNT(*) FILTER (WHERE status = 'Delivered') * 100.0
        / COUNT(*), 2
    ) AS success_rate
FROM shipments
GROUP BY staff_id, vehicle_id
ORDER BY total_shipments DESC, total_distance_km DESC
LIMIT 10;

-- "staff_id"	"vehicle_id"	"total_shipments"	"total_distance_km"	"total_transit_hours"	"success_rate"
-- "E039"	"V078"	4	5715.37	213.00	25.00
-- "E031"	"V077"	4	5664.85	151.00	75.00
-- "E008"	"V087"	4	5613.50	166.00	25.00
-- "E054"	"V070"	4	5575.27	113.00	75.00
-- "E042"	"V003"	4	5425.59	130.00	75.00
-- "E072"	"V008"	4	5264.38	216.00	50.00
-- "E081"	"V036"	4	5090.71	167.00	50.00
-- "E046"	"V038"	4	4848.55	118.00	100.00
-- "E062"	"V069"	4	4224.28	118.00	100.00
-- "E057"	"V087"	4	4202.22	129.00	25.00