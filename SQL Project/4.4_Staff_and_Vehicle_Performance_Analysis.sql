/*
4.4 – Staff and Vehicle Performance Analysis
Database: PostgreSQL
Purpose: Evaluate staff performance, workload, vehicle utilization and
overall logistics resource efficiency using shipment records.

Main analyses:
SET 1 – Staff Performance
1. Staff shipment volume and delivery success
2. Staff delivery success rate ranking
3. Staff failed shipment analysis
4. Staff transit duration comparison
5. Staff shipment distance contribution

SET 2 – Staff Workload
6. Staff workload distribution
7. Staff shipment attempts
8. Staff workload and success comparison
9. Staff with high workload and low success rate

SET 3 – Vehicle Utilization
10. Vehicle shipment volume
11. Vehicle distance coverage
12. Vehicle utilization by shipment volume
13. Vehicle type utilization
14. Vehicle workload and transit duration

SET 4 – Vehicle Performance
15. Vehicle delivery success rate
16. Vehicles with the most unsuccessful shipments
17. Vehicle transit duration comparison
18. Vehicle distance and transit efficiency

SET 5 – Overall Logistics Resource Efficiency
19. Staff–vehicle shipment allocation
20. Staff–vehicle delivery success
21. Overall logistics contribution by staff and vehicle
*/

-- SET 1: STAFF PERFORMANCE

-- 1. STAFF SHIPMENT VOLUME AND DELIVERY SUCCESS
-- Which staff members handle the highest number of shipments,
-- and how many of those shipments are delivered?
SELECT
    st.staff_id,
    st.staff_name,
    st.rating,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status = 'Delivered'
    ) AS delivered_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status IN ('Delayed', 'Damaged')
    ) AS unsuccessful_shipments
FROM staff st
LEFT JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name, st.rating
ORDER BY total_shipments DESC;


-- 2. STAFF DELIVERY SUCCESS RATE
-- Which staff members have the highest delivery success percentage?
SELECT
    st.staff_id,
    st.staff_name,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status = 'Delivered'
    ) AS delivered_shipments,
    ROUND(
        100.0 * COUNT(s.shipment_id) FILTER (
            WHERE s.status = 'Delivered'
        ) / NULLIF(COUNT(s.shipment_id), 0),
        2
    ) AS delivery_success_percentage
FROM staff st
LEFT JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name
HAVING COUNT(s.shipment_id) > 0
ORDER BY delivery_success_percentage DESC, total_shipments DESC;


-- 3. STAFF FAILED SHIPMENT ANALYSIS
-- Which staff members handle the highest number of delayed
-- and damaged shipments?
SELECT
    st.staff_id,
    st.staff_name,
    st.rating,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status IN ('Delayed', 'Damaged')
    ) AS failed_shipments,
    ROUND(
        100.0 * COUNT(s.shipment_id) FILTER (
            WHERE s.status IN ('Delayed', 'Damaged')
        ) / NULLIF(COUNT(s.shipment_id), 0),
        2
    ) AS failure_rate_percentage
FROM staff st
LEFT JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name, st.rating
ORDER BY failed_shipments DESC, failure_rate_percentage DESC;


-- 4. STAFF TRANSIT DURATION COMPARISON
-- Which staff members are associated with the longest average
-- shipment transit duration?
SELECT
    st.staff_id,
    st.staff_name,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(AVG(s.transit_duration_hrs::numeric), 2) AS avg_transit_hours,
    ROUND(AVG(s.distance_km::numeric), 2) AS avg_distance_km
FROM staff st
JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name
ORDER BY avg_transit_hours DESC;


-- 5. STAFF SHIPMENT DISTANCE CONTRIBUTION
-- Which staff members cover the greatest total shipment distance?
SELECT
    st.staff_id,
    st.staff_name,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(SUM(s.distance_km)::numeric, 2) AS total_distance_km,
    ROUND(AVG(s.distance_km)::numeric, 2) AS avg_distance_km
FROM staff st
JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name
ORDER BY total_distance_km DESC;


-- SET 2: STAFF WORKLOAD

-- 6. STAFF WORKLOAD DISTRIBUTION
-- How many shipments are assigned to each staff member?
SELECT
    st.staff_id,
    st.staff_name,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status = 'Delivered'
    ) AS delivered_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status IN ('Delayed', 'Damaged')
    ) AS unsuccessful_shipments
FROM staff st
LEFT JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name
ORDER BY total_shipments DESC;


-- 7. STAFF SHIPMENT ATTEMPT ANALYSIS
-- Which staff members handle the most shipments requiring
-- more than one shipment attempt?
SELECT
    st.staff_id,
    st.staff_name,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.shipment_attempt > 1
    ) AS multiple_attempt_shipments,
    ROUND(AVG(s.shipment_attempt::numeric), 2) AS avg_shipment_attempts,
    ROUND(
        100.0 * COUNT(s.shipment_id) FILTER (
            WHERE s.shipment_attempt > 1
        ) / NULLIF(COUNT(s.shipment_id), 0),
        2
    ) AS multiple_attempt_percentage
FROM staff st
JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name
ORDER BY multiple_attempt_shipments DESC;


-- 8. STAFF WORKLOAD AND SUCCESS COMPARISON
-- Do staff members with higher shipment workloads also maintain
-- good delivery success rates?
SELECT
    st.staff_id,
    st.staff_name,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status = 'Delivered'
    ) AS delivered_shipments,
    ROUND(
        100.0 * COUNT(s.shipment_id) FILTER (
            WHERE s.status = 'Delivered'
        ) / NULLIF(COUNT(s.shipment_id), 0),
        2
    ) AS delivery_success_percentage
FROM staff st
JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name
ORDER BY total_shipments DESC, delivery_success_percentage DESC;


-- 9. HIGH WORKLOAD AND LOW SUCCESS RATE
-- Which staff members have above-average workload but a
-- below-average delivery success rate?
WITH staff_metrics AS (
    SELECT
        st.staff_id,
        st.staff_name,
        COUNT(s.shipment_id) AS total_shipments,
        ROUND(
            100.0 * COUNT(s.shipment_id) FILTER (
                WHERE s.status = 'Delivered'
            ) / NULLIF(COUNT(s.shipment_id), 0),
            2
        ) AS success_rate
    FROM staff st
    JOIN shipments s
        ON s.staff_id = st.staff_id
    GROUP BY st.staff_id, st.staff_name
)
SELECT *
FROM staff_metrics
WHERE total_shipments > (
    SELECT AVG(total_shipments) FROM staff_metrics
)
AND success_rate < (
    SELECT AVG(success_rate) FROM staff_metrics
)
ORDER BY total_shipments DESC, success_rate ASC;


-- SET 3: VEHICLE UTILIZATION

-- 10. VEHICLE SHIPMENT VOLUME
-- Which vehicles handle the highest number of shipments?
SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status = 'Delivered'
    ) AS delivered_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status IN ('Delayed', 'Damaged')
    ) AS unsuccessful_shipments
FROM vehicles v
LEFT JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY total_shipments DESC;


-- 11. VEHICLE DISTANCE COVERAGE
-- Which vehicles cover the greatest total distance?
SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(SUM(s.distance_km)::numeric, 2) AS total_distance_km,
    ROUND(AVG(s.distance_km)::numeric, 2) AS avg_distance_km
FROM vehicles v
JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY total_distance_km DESC;


-- 12. VEHICLE UTILIZATION RANKING
-- How does shipment workload vary across the vehicle fleet?
SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(SUM(s.distance_km)::numeric, 2) AS total_distance_km,
    ROUND(AVG(s.transit_duration_hrs::numeric), 2) AS avg_transit_hours
FROM vehicles v
LEFT JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY total_shipments DESC;


-- 13. VEHICLE TYPE UTILIZATION
-- Which vehicle types handle the highest shipment volume?
SELECT
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(DISTINCT v.vehicle_id) AS number_of_vehicles,
    ROUND(AVG(s.distance_km::numeric), 2) AS avg_distance_km,
    ROUND(AVG(s.transit_duration_hrs::numeric), 2) AS avg_transit_hours
FROM vehicles v
JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_type
ORDER BY total_shipments DESC;


-- 14. VEHICLE WORKLOAD AND TRANSIT DURATION
-- Which vehicles combine high shipment workload with longer
-- average transit duration?
SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(AVG(s.transit_duration_hrs::numeric), 2) AS avg_transit_hours,
    ROUND(SUM(s.distance_km)::numeric, 2) AS total_distance_km
FROM vehicles v
JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY total_shipments DESC, avg_transit_hours DESC;


-- SET 4: VEHICLE PERFORMANCE

-- 15. VEHICLE DELIVERY SUCCESS RATE
-- Which vehicles achieve the highest delivery success percentage?
SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status = 'Delivered'
    ) AS delivered_shipments,
    ROUND(
        100.0 * COUNT(s.shipment_id) FILTER (
            WHERE s.status = 'Delivered'
        ) / NULLIF(COUNT(s.shipment_id), 0),
        2
    ) AS delivery_success_percentage
FROM vehicles v
JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY delivery_success_percentage DESC, total_shipments DESC;


-- 16. VEHICLES WITH THE MOST UNSUCCESSFUL SHIPMENTS
-- Which vehicles have the highest number of delayed and damaged shipments?
SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status IN ('Delayed', 'Damaged')
    ) AS unsuccessful_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.shipment_attempt > 1
    ) AS multiple_attempt_shipments,
    ROUND(
        100.0 * COUNT(s.shipment_id) FILTER (
            WHERE s.status IN ('Delayed', 'Damaged')
        ) / NULLIF(COUNT(s.shipment_id), 0),
        2
    ) AS failure_rate_percentage
FROM vehicles v
JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY unsuccessful_shipments DESC, failure_rate_percentage DESC;


-- 17. VEHICLE TRANSIT DURATION COMPARISON
-- Which vehicles have the longest average transit duration?
SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(AVG(s.transit_duration_hrs::numeric), 2) AS avg_transit_hours,
    MAX(s.transit_duration_hrs) AS max_transit_hours
FROM vehicles v
JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY avg_transit_hours DESC;


-- 18. VEHICLE DISTANCE AND TRANSIT EFFICIENCY
-- Which vehicles cover longer distances with comparatively shorter
-- transit duration? The calculated value is distance divided by hours.
SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(SUM(s.distance_km)::numeric, 2) AS total_distance_km,
    ROUND(SUM(s.transit_duration_hrs)::numeric, 2) AS total_transit_hours,
    ROUND(
        SUM(s.distance_km)::numeric /
        NULLIF(SUM(s.transit_duration_hrs), 0),
        2
    ) AS avg_speed_kmh
FROM vehicles v
JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY avg_speed_kmh DESC;


-- SET 5: OVERALL LOGISTICS RESOURCE EFFICIENCY

-- 19. STAFF–VEHICLE SHIPMENT ALLOCATION
-- Which staff–vehicle combinations handle the highest number
-- of shipments?
SELECT
    st.staff_id,
    st.staff_name,
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    ROUND(SUM(s.distance_km)::numeric, 2) AS total_distance_km
FROM shipments s
JOIN staff st
    ON st.staff_id = s.staff_id
JOIN vehicles v
    ON v.vehicle_id = s.vehicle_id
GROUP BY
    st.staff_id, st.staff_name,
    v.vehicle_id, v.vehicle_type
ORDER BY total_shipments DESC;


-- 20. STAFF–VEHICLE DELIVERY SUCCESS
-- Which staff–vehicle combinations achieve the highest delivery
-- success rate? Shipment count is included to provide context.
SELECT
    st.staff_id,
    st.staff_name,
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status = 'Delivered'
    ) AS delivered_shipments,
    ROUND(
        100.0 * COUNT(s.shipment_id) FILTER (
            WHERE s.status = 'Delivered'
        ) / NULLIF(COUNT(s.shipment_id), 0),
        2
    ) AS delivery_success_percentage
FROM shipments s
JOIN staff st
    ON st.staff_id = s.staff_id
JOIN vehicles v
    ON v.vehicle_id = s.vehicle_id
GROUP BY
    st.staff_id, st.staff_name,
    v.vehicle_id, v.vehicle_type
ORDER BY delivery_success_percentage DESC, total_shipments DESC;


-- 21. OVERALL LOGISTICS CONTRIBUTION
-- Which staff members and vehicles contribute the most to total
-- shipment volume, delivered shipments and distance covered?
SELECT
    st.staff_id,
    st.staff_name,
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status = 'Delivered'
    ) AS delivered_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status IN ('Delayed', 'Damaged')
    ) AS unsuccessful_shipments,
    ROUND(SUM(s.distance_km)::numeric, 2) AS total_distance_km,
    ROUND(AVG(s.transit_duration_hrs::numeric), 2) AS avg_transit_hours
FROM shipments s
JOIN staff st
    ON st.staff_id = s.staff_id
JOIN vehicles v
    ON v.vehicle_id = s.vehicle_id
GROUP BY
    st.staff_id, st.staff_name,
    v.vehicle_id, v.vehicle_type
ORDER BY total_shipments DESC, delivered_shipments DESC;
