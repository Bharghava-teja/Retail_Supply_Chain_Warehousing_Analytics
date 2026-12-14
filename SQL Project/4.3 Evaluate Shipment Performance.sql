-- A. Shipment Fulfillment Analysis

--1.What percentage of purchase orders have been shipped, and how many are still awaiting shipment?
select count(shipment_id) as total_orders,
	   round(sum((status='Delivered')::int) *100/count(shipment_id),2) as shipped_orders_percentage,
	   sum((status='Delayed' or status='Damaged' or status='In-Transit')::int) as awaiting_shipments
from shipments;
-- "total_orders"	"shipped_orders_percentage"	"awaiting_shipments"
-- 5800	63.00	2114

--What is the distribution of shipments by status?
select status,
       count(*) as total_orders
from shipments
group by status;
-- "status"	"total_orders"
-- "Delayed"	953
-- "Delivered"	3686
-- "In-Transit"	197
-- "Damaged"	964

--How many purchase orders have multiple shipment attempts?
select count(*) as total_orders
from shipments
where shipment_attempt>1;
-- "total_orders"
-- 1050


-- B. Delivery & Transit Performance

--What is the average shipment transit duration?
select round(avg(transit_duration_hrs),2) as avg_shipment_transit_duration
from shipments;
-- "avg_shipment_transit_duration"
-- 27.71

--	Which shipments have the longest transit durations?
select * from shipments;
select shipment_id,transit_duration_hrs 
from shipments
where transit_duration_hrs>100;
-- "shipment_id"	"transit_duration_hrs"
-- "SH000073"	102
-- "SH000418"	101
-- "SH001306"	117
-- "SH001465"	106
-- "SH003857"	107
-- "SH003859"	101
-- "SH003875"	103
-- "SH004075"	125
-- "SH004341"	121
-- "SH004390"	102
-- "SH004401"	101
-- "SH004555"	102
-- "SH004807"	112
-- "SH005075"	109
-- "SH005283"	109
-- "SH005589"	121

--How does shipment performance change month by month?
select 
		to_char(dispatch_date,'yyyy-mm') as months,
		count(*) as total_orders
from shipments
group by months
order by months;
-- "months"	"total_orders"
-- "2024-01"	96
-- "2024-02"	150
-- "2024-03"	171
-- "2024-04"	196
-- "2024-05"	176
-- "2024-06"	208
-- "2024-07"	180
-- "2024-08"	201
-- "2024-09"	163
-- "2024-10"	169
-- "2024-11"	182
-- "2024-12"	168
-- "2025-01"	202
-- "2025-02"	151
-- "2025-03"	180
-- "2025-04"	190
-- "2025-05"	187
-- "2025-06"	192
-- "2025-07"	189
-- "2025-08"	216
-- "2025-09"	188
-- "2025-10"	201
-- "2025-11"	181
-- "2025-12"	235
-- "2026-01"	222
-- "2026-02"	158
-- "2026-03"	174
-- "2026-04"	167
-- "2026-05"	180
-- "2026-06"	191
-- "2026-07"	205
-- "2026-08"	131


-- C. Staff & Vehicle Performance

--Which staff members handle the highest number of shipments, and how many are successfully completed?
select staff_id,
       count(*) as total_order,
	   count(*) filter(
       where status='Delivered'
	   ) as total_successful_orders
from shipments
group by staff_id
order by total_order desc;

-- --"staff_id"	"total_order"	"total_successful_orders"
-- "E042"	66	41
-- "E081"	65	43
-- "E039"	64	42
-- "E043"	64	41
-- "E052"	61	41
-- "E034"	59	31
-- "E048"	58	36
-- "E087"	58	30
-- "E026"	57	37
-- "E004"	57	32
-- "E075"	56	36
-- "E066"	56	34
-- "E120"	56	39
-- "E100"	56	32
-- "E036"	55	30
-- "E077"	55	36
-- "E085"	55	34
-- "E005"	55	34
-- "E006"	55	38
-- "E054"	55	35
-- "E105"	54	36
-- "E088"	54	36
-- "E114"	54	39
-- "E091"	54	34
-- "E016"	54	31
-- "E024"	53	41
-- "E002"	53	36
-- "E030"	53	30
-- "E083"	53	33
-- "E059"	53	36
-- "E050"	53	36
-- "E028"	53	33
-- "E031"	53	33
-- "E107"	53	34
-- "E089"	53	39
-- "E010"	52	30
-- "E011"	52	32
-- "E074"	52	33
-- "E071"	51	37
-- "E118"	51	34
-- "E099"	51	35
-- "E101"	51	32
-- "E033"	51	33
-- "E029"	51	33
-- "E037"	51	37
-- "E044"	51	26
-- "E102"	50	34
-- "E079"	50	30
-- "E084"	50	35
-- "E057"	50	38
-- "E013"	50	28
-- "E021"	49	22
-- "E009"	49	30
-- "E019"	49	38
-- "E106"	49	27
-- "E068"	49	31
-- "E111"	49	25
-- "E067"	48	32
-- "E082"	48	30
-- "E032"	48	24
-- "E051"	48	32
-- "E001"	48	29
-- "E007"	47	33
-- "E063"	47	27
-- "E103"	47	32
-- "E027"	47	32
-- "E065"	47	30
-- "E086"	47	27
-- "E049"	47	24
-- "E119"	47	33
-- "E003"	47	31
-- "E090"	47	37
-- "E060"	46	31
-- "E025"	46	33
-- "E020"	46	26
-- "E095"	46	32
-- "E109"	46	32
-- "E041"	46	30
-- "E113"	46	30
-- "E108"	45	35
-- "E115"	45	33
-- "E104"	45	20
-- "E058"	45	29
-- "E015"	45	30
-- "E073"	45	24
-- "E064"	45	29
-- "E008"	45	19
-- "E072"	44	28
-- "E023"	44	25
-- "E117"	44	33
-- "E070"	44	30
-- "E062"	44	34
-- "E076"	44	30
-- "E098"	43	25
-- "E116"	43	26
-- "E012"	43	34
-- "E110"	43	26
-- "E056"	43	29
-- "E035"	43	26
-- "E017"	42	28
-- "E093"	42	26
-- "E092"	42	27
-- "E078"	42	25
-- "E094"	41	29
-- "E022"	41	24
-- "E040"	41	30
-- "E018"	41	22
-- "E096"	40	28
-- "E061"	40	28
-- "E014"	40	22
-- "E080"	38	22
-- "E045"	38	21
-- "E112"	38	25
-- "E047"	37	28
-- "E055"	37	21
-- "E046"	37	23
-- "E053"	37	23
-- "E038"	36	18
-- "E069"	33	16
-- "E097"	32	19

--Which vehicles handle the most shipments, and what is their delivery performance?
select 
    vehicle_id,
    count(*) as shipments,
    count(*) filter (where status = 'Delivered') as delivered,
    round(count(*) filter (where status = 'Delivered') * 100.0 / count(*), 1) as on_time_pct,
    round(avg(transit_duration_hrs)::numeric, 1) as avg_hrs
from shipments
group by vehicle_id
order by shipments desc, on_time_pct desc;
-- "vehicle_id"	"shipments"	"delivered"	"on_time_pct"	"avg_hrs"
-- "V060"	79	50	63.3	26.7
-- "V018"	78	53	67.9	26.5
-- "V069"	78	51	65.4	27.7
-- "V027"	77	39	50.6	33.2
-- "V057"	75	50	66.7	27.1
-- "V085"	75	47	62.7	26.7
-- "V066"	75	42	56.0	25.2
-- "V001"	73	54	74.0	25.9
-- "V044"	73	46	63.0	29.1
-- "V025"	73	45	61.6	26.0
-- "V059"	72	44	61.1	23.7
-- "V022"	72	43	59.7	29.1
-- "V062"	72	42	58.3	32.6
-- "V011"	71	49	69.0	29.5
-- "V077"	71	48	67.6	24.9
-- "V016"	71	44	62.0	25.8
-- "V052"	71	44	62.0	27.7
-- "V073"	70	47	67.1	25.3
-- "V038"	70	45	64.3	29.9
-- "V087"	70	43	61.4	28.9
-- "V014"	70	42	60.0	26.3
-- "V034"	69	48	69.6	30.7
-- "V009"	69	48	69.6	24.0
-- "V026"	69	47	68.1	22.6
-- "V020"	69	44	63.8	29.6
-- "V033"	69	43	62.3	26.0
-- "V082"	69	42	60.9	26.6
-- "V012"	69	41	59.4	28.6
-- "V053"	69	41	59.4	26.8
-- "V074"	68	48	70.6	23.4
-- "V061"	68	47	69.1	28.5
-- "V084"	68	46	67.6	25.6
-- "V047"	68	45	66.2	29.0
-- "V081"	68	42	61.8	28.9
-- "V068"	68	39	57.4	27.5
-- "V078"	68	37	54.4	29.7
-- "V003"	67	43	64.2	28.6
-- "V054"	67	42	62.7	26.6
-- "V036"	67	42	62.7	30.1
-- "V037"	67	38	56.7	29.2
-- "V019"	67	36	53.7	29.1
-- "V024"	66	46	69.7	28.1
-- "V058"	66	46	69.7	26.9
-- "V035"	66	42	63.6	25.9
-- "V029"	66	41	62.1	28.1
-- "V076"	65	44	67.7	26.9
-- "V086"	65	43	66.2	28.2
-- "V055"	65	42	64.6	26.8
-- "V017"	64	49	76.6	29.5
-- "V005"	64	48	75.0	26.4
-- "V046"	64	47	73.4	29.3
-- "V049"	64	37	57.8	25.8
-- "V045"	64	34	53.1	30.6
-- "V008"	63	43	68.3	27.3
-- "V071"	63	36	57.1	26.3
-- "V072"	63	35	55.6	28.2
-- "V015"	62	39	62.9	32.4
-- "V007"	62	30	48.4	28.8
-- "V088"	61	44	72.1	25.4
-- "V056"	61	43	70.5	29.7
-- "V002"	61	42	68.9	28.8
-- "V021"	61	41	67.2	26.5
-- "V089"	61	41	67.2	28.9
-- "V030"	61	38	62.3	30.3
-- "V042"	60	45	75.0	27.2
-- "V004"	60	43	71.7	26.9
-- "V067"	60	40	66.7	28.4
-- "V080"	60	38	63.3	30.1
-- "V048"	59	38	64.4	27.2
-- "V043"	59	36	61.0	27.4
-- "V075"	59	33	55.9	27.9
-- "V031"	58	42	72.4	28.2
-- "V090"	57	42	73.7	23.1
-- "V079"	57	36	63.2	27.8
-- "V039"	57	35	61.4	27.3
-- "V070"	57	35	61.4	30.3
-- "V023"	57	34	59.6	30.3
-- "V041"	57	34	59.6	23.3
-- "V050"	56	35	62.5	30.7
-- "V083"	55	36	65.5	30.9
-- "V065"	55	32	58.2	28.5
-- "V063"	55	28	50.9	27.9
-- "V040"	55	27	49.1	25.7
-- "V006"	54	40	74.1	27.8
-- "V028"	54	36	66.7	26.3
-- "V010"	53	32	60.4	26.8
-- "V032"	51	30	58.8	30.0
-- "V013"	49	31	63.3	27.3
-- "V064"	49	29	59.2	26.5
-- "V051"	40	21	52.5	26.6

--Which vehicle types provide better transportation efficiency?
select 
    v.vehicle_type,
    count(*) as shipments,
    round(count(*) filter (where s.status = 'Delivered') * 100.0 / count(*), 1) as on_time_pct,
    round((sum(s.distance_km) / sum(s.transit_duration_hrs))::numeric, 1) as avg_speed_kmh
from shipments s
join vehicles v using (vehicle_id)
group by v.vehicle_type
order by on_time_pct desc, avg_speed_kmh desc;

-- "vehicle_type"	"shipments"	"on_time_pct"	"avg_speed_kmh"
-- "Refrigerated Truck"	948	64.7	33.2
-- "Trailer"	1608	63.7	33.1
-- "Mini Truck"	1739	63.5	33.2
-- "Container Truck"	1505	62.7	33.0


-- D. Operational Bottleneck Analysis

--How many shipments are currently in transit, and how long have they been pending?
select 
    count(*) as in_transit_count,
    round(avg(current_date - dispatch_date), 1) as avg_days_pending,
    round(avg(transit_duration_hrs)::numeric, 1) as avg_logged_hrs
from shipments
where status = 'In-Transit';

-- "in_transit_count"	"avg_days_pending"	"avg_logged_hrs"
-- 197	559.5	23.7

--Which warehouses generate the highest shipment volume?
SELECT 
    po.warehouse_id,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(COUNT(*) FILTER (WHERE s.status = 'Delivered') * 100.0 / COUNT(*), 1) AS on_time_pct
FROM shipments s
JOIN purchase_orders po USING (po_id)
GROUP BY po.warehouse_id
ORDER BY total_shipments DESC;
-- "warehouse_id"	"total_shipments"	"on_time_pct"
-- "W001"	477	60.8
-- "W027"	446	60.5
-- "W030"	427	61.4
-- "W006"	359	64.1
-- "W005"	275	65.8
-- "W015"	239	65.3
-- "W009"	220	61.4
-- "W004"	214	64.0
-- "W002"	211	63.0
-- "W008"	199	65.3
-- "W012"	194	61.9
-- "W023"	184	59.2
-- "W018"	175	69.7
-- "W029"	172	63.4
-- "W022"	171	67.8
-- "W025"	166	65.7
-- "W026"	164	64.0
-- "W010"	149	69.1
-- "W019"	148	65.5
-- "W020"	141	64.5
-- "W028"	128	64.1
-- "W024"	126	62.7
-- "W017"	111	61.3
-- "W007"	109	68.8
-- "W013"	108	65.7
-- "W016"	103	66.0
-- "W003"	102	59.8
-- "W014"	98	58.2
-- "W011"	93	63.4
-- "W021"	91	67.0

--Which warehouse regions experience longer transit durations?
SELECT 
    w.region,
    COUNT(s.shipment_id) AS shipments,
    ROUND(AVG(s.transit_duration_hrs)::numeric, 1) AS avg_transit_hrs,
    ROUND(AVG(s.distance_km)::numeric, 1) AS avg_distance_km
FROM shipments s
JOIN purchase_orders po USING (po_id)
JOIN warehouses w USING (warehouse_id)
GROUP BY w.region
ORDER BY avg_transit_hrs DESC;

-- "region"	"shipments"	"avg_transit_hrs"	"avg_distance_km"
-- "Central"	1130	27.9	922.1
-- "East"	189	27.8	883.6
-- "South"	2163	27.8	920.3
-- "West"	847	27.7	917.6
-- "North"	1471	27.4	916.2