-- 1. SHIPMENT FAILURE ANALYSIS
-- Business question: What is the total number and percentage of failed shipments?

SELECT
    COUNT(*) AS total_shipments,
    COUNT(*) FILTER (WHERE status ='Damaged' or status = 'Delayed') AS failed_shipments,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE status ='Damaged' or status = 'Delayed')
        / NULLIF(COUNT(*), 0),
        2
    ) AS failure_rate_percentage
FROM shipments;
-- "total_shipments"	"failed_shipments"	"failure_rate_percentage"
-- 5800	1917	33.05

-- 2. MULTIPLE SHIPMENT ATTEMPT ANALYSIS
-- Business question: How many shipments require more than one attempt?

SELECT
    COUNT(*) AS total_shipments,
    COUNT(*) FILTER (WHERE shipment_attempt > 1) AS multiple_attempt_shipments,
    COUNT(*) FILTER (WHERE shipment_attempt = 1) AS single_attempt_shipments,
    ROUND(AVG(shipment_attempt::numeric), 2) AS average_attempts,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE shipment_attempt > 1)
        / NULLIF(COUNT(*), 0),
        2
    ) AS multiple_attempt_rate_percentage
FROM shipments;
-- "total_shipments"	"multiple_attempt_shipments"	"single_attempt_shipments"	"average_attempts"	"multiple_attempt_rate_percentage"
-- 5800	1050	4750	1.18	18.10

-- 3. VEHICLE-WISE SHIPMENT PROBLEM ANALYSIS
-- Business question: Which vehicles have the most failed and repeated-attempt shipments?

SELECT
    v.vehicle_id,
    v.vehicle_type,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status ILIKE '%fail%'
    ) AS failed_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.shipment_attempt > 1
    ) AS multiple_attempt_shipments,
    ROUND(AVG(s.transit_duration_hrs::numeric), 2) AS avg_transit_hours,
    ROUND(
        100.0 * COUNT(s.shipment_id) FILTER (
            WHERE s.status ILIKE '%fail%'
        ) / NULLIF(COUNT(s.shipment_id), 0),
        2
    ) AS failure_rate_percentage
FROM vehicles v
LEFT JOIN shipments s
    ON s.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_type
ORDER BY failed_shipments DESC, multiple_attempt_shipments DESC;

-- "staff_id"	"staff_name"	"rating"	"total_shipments"	"failed_shipments"	"multiple_attempt_shipments"	"avg_transit_hours"
-- "E087"	"Kyle Smith"	4.62	58	25	10	28.64
-- "E034"	"Jimmy Wilkins"	4.65	59	25	9	27.66
-- "E042"	"Eric Taylor"	3.76	66	25	7	31.50
-- "E104"	"Sophia Oconnor"	4.30	45	25	4	34.96
-- "E004"	"Abigail Baker"	4.41	57	24	11	30.53
-- "E036"	"Tony Clark"	3.27	55	24	9	30.82
-- "E044"	"Paul Combs"	3.74	51	24	9	30.96
-- "E111"	"Samantha Reynolds"	4.66	49	23	10	28.22
-- "E008"	"Michelle Koch"	4.44	45	23	5	30.91
-- "E021"	"Kimberly Hopkins"	3.73	49	23	2	28.37
-- "E032"	"Bryan English"	4.27	48	22	11	26.58
-- "E081"	"Judith Arnold"	4.04	65	22	9	27.83
-- "E030"	"Melissa Lowe"	4.40	53	22	7	30.28
-- "E100"	"Jason Ortega"	3.47	56	21	16	26.96
-- "E043"	"Eugene Larsen"	4.59	64	21	11	24.75
-- "E011"	"Russell Mcclain"	3.68	52	20	15	29.90
-- "E085"	"Ashley Jones"	4.28	55	20	14	31.04
-- "E048"	"Jeffrey Hill"	4.39	58	20	13	28.66
-- "E020"	"Robert Goodman"	3.73	46	20	11	33.09
-- "E066"	"David Hudson"	3.84	56	20	11	31.98
-- "E049"	"Brian Davenport"	4.52	47	20	5	32.83
-- "E079"	"Joseph Fleming"	4.08	50	20	4	28.52
-- "E075"	"Stephanie Kennedy"	3.63	56	19	15	30.66
-- "E013"	"Joseph Gordon"	4.94	50	19	12	28.82
-- "E101"	"Brianna Long"	4.02	51	19	10	34.84
-- "E106"	"Amanda Beck"	4.54	49	19	9	24.86
-- "E010"	"Nathaniel Day"	4.54	52	19	8	28.96
-- "E091"	"Elizabeth Johnson"	4.04	54	19	7	28.94
-- "E073"	"Troy Allison"	4.00	45	19	4	29.98
-- "E107"	"James Rivera"	3.89	53	18	16	25.53
-- "E039"	"Stacie Warner"	3.98	64	18	13	27.81
-- "E016"	"Crystal Johnson"	4.60	54	18	13	24.74
-- "E005"	"James Williams"	4.59	55	18	12	25.24
-- "E068"	"Joseph Bennett"	4.12	49	18	9	24.14
-- "E083"	"Maria Torres"	4.54	53	18	8	24.91
-- "E009"	"Gabriel Rollins"	4.64	49	18	8	26.45
-- "E063"	"Terrance Davies"	4.37	47	18	4	34.06
-- "E023"	"Derek Daniel"	4.06	44	18	4	29.91
-- "E052"	"Tyler Henson"	4.56	61	17	18	26.38
-- "E105"	"Dr. Erin Lopez DVM"	4.13	54	17	12	24.37
-- "E059"	"Vanessa Green"	3.90	53	17	11	28.83
-- "E045"	"Timothy Marquez"	3.18	38	17	11	25.29
-- "E014"	"Regina Mckenzie"	3.43	40	17	10	26.43
-- "E120"	"Donald Smith"	4.39	56	17	10	28.91
-- "E001"	"Vincent Collins"	4.11	48	17	9	28.83
-- "E029"	"Antonio Adams"	3.50	51	17	9	30.76
-- "E026"	"Lisa Day"	4.04	57	17	9	28.30
-- "E031"	"Jose Marshall"	3.88	53	17	9	27.81
-- "E086"	"Lauren Hughes"	4.63	47	17	8	31.30
-- "E033"	"William Mayer"	4.24	51	17	8	28.51
-- "E054"	"Kirsten Ball"	3.50	55	17	7	23.45
-- "E088"	"Joe Haley"	3.94	54	17	7	27.94
-- "E018"	"Kristin Burton"	4.36	41	17	7	29.07
-- "E050"	"Timothy Wright"	4.17	53	16	10	22.89
-- "E082"	"Richard Hall"	3.87	48	16	10	24.19
-- "E098"	"Philip Phillips"	3.84	43	16	10	26.33
-- "E110"	"Christine Kelly"	4.38	43	16	9	24.47
-- "E074"	"Alison Johnson"	4.00	52	16	8	26.54
-- "E055"	"Nicholas Hayes"	3.94	37	16	8	29.68
-- "E118"	"Dominic Rosario"	4.24	51	16	6	27.37
-- "E072"	"David Ross"	4.88	44	16	6	30.23
-- "E028"	"Elizabeth Bradley"	4.35	53	16	5	24.40
-- "E077"	"Samantha Foley"	4.41	55	15	12	23.62
-- "E099"	"Kathleen Lopez"	4.05	51	15	12	28.59
-- "E093"	"Cristina Johnson"	4.67	42	15	11	28.36
-- "E003"	"Jonathan Harris"	4.01	47	15	10	23.38
-- "E065"	"Glenn Davis"	4.31	47	15	10	29.43
-- "E064"	"Charles Lee"	3.97	45	15	9	25.51
-- "E067"	"Nicole Gutierrez"	3.83	48	15	8	27.21
-- "E113"	"Cheryl Diaz"	3.31	46	15	7	27.13
-- "E041"	"Aaron Vasquez"	4.22	46	15	6	30.63
-- "E038"	"Brandi Wilkins"	4.43	36	15	5	32.00
-- "E058"	"Greg Evans"	4.46	45	15	4	26.31
-- "E006"	"Eric Hall"	4.87	55	14	14	34.09
-- "E071"	"Shari Robinson"	4.18	51	14	13	25.98
-- "E051"	"Jorge Lee"	3.34	48	14	13	27.25
-- "E102"	"William Thomas"	4.00	50	14	12	30.56
-- "E114"	"Amanda Jenkins"	4.27	54	14	10	28.61
-- "E035"	"Joanna Adams"	4.15	43	14	10	26.47
-- "E069"	"Antonio Ramirez"	4.01	33	14	10	32.42
-- "E095"	"Robert Stevenson"	4.43	46	14	10	25.61
-- "E116"	"Arthur Mora"	4.13	43	14	9	23.47
-- "E017"	"Isaac Garcia"	3.79	42	14	8	29.90
-- "E002"	"Aaron James"	3.29	53	14	6	27.60
-- "E092"	"Mr. Jason Scott DDS"	3.25	42	14	5	27.52
-- "E022"	"Norman King"	4.19	41	14	4	25.32
-- "E084"	"David Fields"	4.14	50	13	14	23.70
-- "E089"	"Stacey Alvarez"	3.86	53	13	11	26.00
-- "E103"	"Antonio Long"	4.02	47	13	10	28.32
-- "E046"	"Donna Watson"	5.00	37	13	10	27.73
-- "E070"	"Beth Gordon"	4.37	44	13	9	25.39
-- "E078"	"Danielle Rodriguez"	3.77	42	13	7	28.71
-- "E007"	"Kendra Christensen"	3.40	47	13	6	27.30
-- "E080"	"Mindy Holland"	4.42	38	13	4	22.97
-- "E015"	"Stephanie Vega"	4.31	45	12	11	24.04
-- "E119"	"Deborah Moran"	3.87	47	12	9	24.53
-- "E025"	"James Mendoza DDS"	3.68	46	12	8	30.76
-- "E115"	"Pamela Williams"	4.76	45	12	8	26.09
-- "E056"	"Maria Mitchell"	4.45	43	12	8	23.93
-- "E109"	"Tyler Martinez"	4.09	46	12	7	27.30
-- "E024"	"Patrick Daugherty"	4.53	53	12	7	29.06
-- "E027"	"Charles King"	4.53	47	12	6	26.81
-- "E076"	"April Myers"	4.11	44	12	6	25.93
-- "E060"	"Elizabeth Grant"	4.02	46	12	6	25.02
-- "E061"	"Christopher Martin"	3.59	40	12	6	24.30
-- "E097"	"Robert Hall"	4.68	32	12	4	29.38
-- "E037"	"Brenda Warren"	3.48	51	12	4	28.63
-- "E053"	"Lynn Gentry"	3.45	37	12	4	32.03
-- "E040"	"Steven Tucker"	4.61	41	11	12	25.24
-- "E096"	"Christine Booker"	3.57	40	11	7	25.48
-- "E094"	"Jason Fleming"	4.11	41	11	6	22.71
-- "E112"	"John Watson"	4.47	38	11	3	24.00
-- "E117"	"Paul Roach"	3.87	44	10	9	24.68
-- "E108"	"Aaron Ramirez"	3.65	45	10	9	27.00
-- "E057"	"Timothy Anderson"	4.24	50	10	7	28.08
-- "E047"	"Zachary Lawrence"	3.24	37	9	9	25.70
-- "E012"	"Morgan Burnett"	4.29	43	9	8	26.42
-- "E019"	"Melanie Burns"	3.62	49	9	8	28.12
-- "E062"	"Taylor Crawford"	3.96	44	8	11	28.30
-- "E090"	"David Yu"	4.23	47	6	6	23.34

-- 4. STAFF-WISE SHIPMENT PROBLEM ANALYSIS
-- Business question: Which staff members handle the most failed and repeated-attempt shipments?

SELECT
    st.staff_id,
    st.staff_name,
    st.rating,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.status ='Damaged' or s.status = 'Delayed'
    ) AS failed_shipments,
    COUNT(s.shipment_id) FILTER (
        WHERE s.shipment_attempt > 1
    ) AS multiple_attempt_shipments,
    ROUND(AVG(s.transit_duration_hrs::numeric), 2) AS avg_transit_hours
FROM staff st
LEFT JOIN shipments s
    ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name, st.rating
ORDER BY failed_shipments DESC, multiple_attempt_shipments DESC;
-- "staff_id"	"staff_name"	"rating"	"total_shipments"	"failed_shipments"	"multiple_attempt_shipments"	"avg_transit_hours"
-- "E087"	"Kyle Smith"	4.62	58	25	10	28.64
-- "E034"	"Jimmy Wilkins"	4.65	59	25	9	27.66
-- "E042"	"Eric Taylor"	3.76	66	25	7	31.50
-- "E104"	"Sophia Oconnor"	4.30	45	25	4	34.96
-- "E004"	"Abigail Baker"	4.41	57	24	11	30.53
-- "E036"	"Tony Clark"	3.27	55	24	9	30.82
-- "E044"	"Paul Combs"	3.74	51	24	9	30.96
-- "E111"	"Samantha Reynolds"	4.66	49	23	10	28.22
-- "E008"	"Michelle Koch"	4.44	45	23	5	30.91
-- "E021"	"Kimberly Hopkins"	3.73	49	23	2	28.37
-- "E032"	"Bryan English"	4.27	48	22	11	26.58
-- "E081"	"Judith Arnold"	4.04	65	22	9	27.83
-- "E030"	"Melissa Lowe"	4.40	53	22	7	30.28
-- "E100"	"Jason Ortega"	3.47	56	21	16	26.96
-- "E043"	"Eugene Larsen"	4.59	64	21	11	24.75
-- "E011"	"Russell Mcclain"	3.68	52	20	15	29.90
-- "E085"	"Ashley Jones"	4.28	55	20	14	31.04
-- "E048"	"Jeffrey Hill"	4.39	58	20	13	28.66
-- "E020"	"Robert Goodman"	3.73	46	20	11	33.09
-- "E066"	"David Hudson"	3.84	56	20	11	31.98
-- "E049"	"Brian Davenport"	4.52	47	20	5	32.83
-- "E079"	"Joseph Fleming"	4.08	50	20	4	28.52
-- "E075"	"Stephanie Kennedy"	3.63	56	19	15	30.66
-- "E013"	"Joseph Gordon"	4.94	50	19	12	28.82
-- "E101"	"Brianna Long"	4.02	51	19	10	34.84
-- "E106"	"Amanda Beck"	4.54	49	19	9	24.86
-- "E010"	"Nathaniel Day"	4.54	52	19	8	28.96
-- "E091"	"Elizabeth Johnson"	4.04	54	19	7	28.94
-- "E073"	"Troy Allison"	4.00	45	19	4	29.98
-- "E107"	"James Rivera"	3.89	53	18	16	25.53
-- "E039"	"Stacie Warner"	3.98	64	18	13	27.81
-- "E016"	"Crystal Johnson"	4.60	54	18	13	24.74
-- "E005"	"James Williams"	4.59	55	18	12	25.24
-- "E068"	"Joseph Bennett"	4.12	49	18	9	24.14
-- "E083"	"Maria Torres"	4.54	53	18	8	24.91
-- "E009"	"Gabriel Rollins"	4.64	49	18	8	26.45
-- "E063"	"Terrance Davies"	4.37	47	18	4	34.06
-- "E023"	"Derek Daniel"	4.06	44	18	4	29.91
-- "E052"	"Tyler Henson"	4.56	61	17	18	26.38
-- "E105"	"Dr. Erin Lopez DVM"	4.13	54	17	12	24.37
-- "E059"	"Vanessa Green"	3.90	53	17	11	28.83
-- "E045"	"Timothy Marquez"	3.18	38	17	11	25.29
-- "E014"	"Regina Mckenzie"	3.43	40	17	10	26.43
-- "E120"	"Donald Smith"	4.39	56	17	10	28.91
-- "E001"	"Vincent Collins"	4.11	48	17	9	28.83
-- "E029"	"Antonio Adams"	3.50	51	17	9	30.76
-- "E026"	"Lisa Day"	4.04	57	17	9	28.30
-- "E031"	"Jose Marshall"	3.88	53	17	9	27.81
-- "E086"	"Lauren Hughes"	4.63	47	17	8	31.30
-- "E033"	"William Mayer"	4.24	51	17	8	28.51
-- "E054"	"Kirsten Ball"	3.50	55	17	7	23.45
-- "E088"	"Joe Haley"	3.94	54	17	7	27.94
-- "E018"	"Kristin Burton"	4.36	41	17	7	29.07
-- "E050"	"Timothy Wright"	4.17	53	16	10	22.89
-- "E082"	"Richard Hall"	3.87	48	16	10	24.19
-- "E098"	"Philip Phillips"	3.84	43	16	10	26.33
-- "E110"	"Christine Kelly"	4.38	43	16	9	24.47
-- "E074"	"Alison Johnson"	4.00	52	16	8	26.54
-- "E055"	"Nicholas Hayes"	3.94	37	16	8	29.68
-- "E118"	"Dominic Rosario"	4.24	51	16	6	27.37
-- "E072"	"David Ross"	4.88	44	16	6	30.23
-- "E028"	"Elizabeth Bradley"	4.35	53	16	5	24.40
-- "E077"	"Samantha Foley"	4.41	55	15	12	23.62
-- "E099"	"Kathleen Lopez"	4.05	51	15	12	28.59
-- "E093"	"Cristina Johnson"	4.67	42	15	11	28.36
-- "E003"	"Jonathan Harris"	4.01	47	15	10	23.38
-- "E065"	"Glenn Davis"	4.31	47	15	10	29.43
-- "E064"	"Charles Lee"	3.97	45	15	9	25.51
-- "E067"	"Nicole Gutierrez"	3.83	48	15	8	27.21
-- "E113"	"Cheryl Diaz"	3.31	46	15	7	27.13
-- "E041"	"Aaron Vasquez"	4.22	46	15	6	30.63
-- "E038"	"Brandi Wilkins"	4.43	36	15	5	32.00
-- "E058"	"Greg Evans"	4.46	45	15	4	26.31
-- "E006"	"Eric Hall"	4.87	55	14	14	34.09
-- "E071"	"Shari Robinson"	4.18	51	14	13	25.98
-- "E051"	"Jorge Lee"	3.34	48	14	13	27.25
-- "E102"	"William Thomas"	4.00	50	14	12	30.56
-- "E114"	"Amanda Jenkins"	4.27	54	14	10	28.61
-- "E035"	"Joanna Adams"	4.15	43	14	10	26.47
-- "E069"	"Antonio Ramirez"	4.01	33	14	10	32.42
-- "E095"	"Robert Stevenson"	4.43	46	14	10	25.61
-- "E116"	"Arthur Mora"	4.13	43	14	9	23.47
-- "E017"	"Isaac Garcia"	3.79	42	14	8	29.90
-- "E002"	"Aaron James"	3.29	53	14	6	27.60
-- "E092"	"Mr. Jason Scott DDS"	3.25	42	14	5	27.52
-- "E022"	"Norman King"	4.19	41	14	4	25.32
-- "E084"	"David Fields"	4.14	50	13	14	23.70
-- "E089"	"Stacey Alvarez"	3.86	53	13	11	26.00
-- "E103"	"Antonio Long"	4.02	47	13	10	28.32
-- "E046"	"Donna Watson"	5.00	37	13	10	27.73
-- "E070"	"Beth Gordon"	4.37	44	13	9	25.39
-- "E078"	"Danielle Rodriguez"	3.77	42	13	7	28.71
-- "E007"	"Kendra Christensen"	3.40	47	13	6	27.30
-- "E080"	"Mindy Holland"	4.42	38	13	4	22.97
-- "E015"	"Stephanie Vega"	4.31	45	12	11	24.04
-- "E119"	"Deborah Moran"	3.87	47	12	9	24.53
-- "E025"	"James Mendoza DDS"	3.68	46	12	8	30.76
-- "E115"	"Pamela Williams"	4.76	45	12	8	26.09
-- "E056"	"Maria Mitchell"	4.45	43	12	8	23.93
-- "E109"	"Tyler Martinez"	4.09	46	12	7	27.30
-- "E024"	"Patrick Daugherty"	4.53	53	12	7	29.06
-- "E027"	"Charles King"	4.53	47	12	6	26.81
-- "E076"	"April Myers"	4.11	44	12	6	25.93
-- "E060"	"Elizabeth Grant"	4.02	46	12	6	25.02
-- "E061"	"Christopher Martin"	3.59	40	12	6	24.30
-- "E097"	"Robert Hall"	4.68	32	12	4	29.38
-- "E037"	"Brenda Warren"	3.48	51	12	4	28.63
-- "E053"	"Lynn Gentry"	3.45	37	12	4	32.03
-- "E040"	"Steven Tucker"	4.61	41	11	12	25.24
-- "E096"	"Christine Booker"	3.57	40	11	7	25.48
-- "E094"	"Jason Fleming"	4.11	41	11	6	22.71
-- "E112"	"John Watson"	4.47	38	11	3	24.00
-- "E117"	"Paul Roach"	3.87	44	10	9	24.68
-- "E108"	"Aaron Ramirez"	3.65	45	10	9	27.00
-- "E057"	"Timothy Anderson"	4.24	50	10	7	28.08
-- "E047"	"Zachary Lawrence"	3.24	37	9	9	25.70
-- "E012"	"Morgan Burnett"	4.29	43	9	8	26.42
-- "E019"	"Melanie Burns"	3.62	49	9	8	28.12
-- "E062"	"Taylor Crawford"	3.96	44	8	11	28.30
-- "E090"	"David Yu"	4.23	47	6	6	23.34

-- 5. LONG TRANSIT DURATION ANALYSIS
-- Business question: Which shipments have unusually long transit durations?
-- Uses the 90th percentile of the dataset as the threshold.

WITH transit_limit AS (
    SELECT
        PERCENTILE_CONT(0.90)
        WITHIN GROUP (ORDER BY transit_duration_hrs) AS p90_transit_hours
    FROM shipments
    WHERE transit_duration_hrs IS NOT NULL
)
SELECT
    s.shipment_id,
    s.po_id,
    s.status,
    s.distance_km,
    s.transit_duration_hrs,
    s.shipment_attempt,
    t.p90_transit_hours
FROM shipments s
CROSS JOIN transit_limit t
WHERE s.transit_duration_hrs > t.p90_transit_hours
ORDER BY s.transit_duration_hrs DESC;
-- "shipment_id"	"po_id"	"status"	"distance_km"	"transit_duration_hrs"	"shipment_attempt"	"p90_transit_hours"
-- "SH004075"	"PO004634"	"Delayed"	1672.84	125	1	53
-- "SH005589"	"PO004894"	"Damaged"	1445.03	121	1	53
-- "SH004341"	"PO001198"	"Damaged"	1675.25	121	1	53
-- "SH001306"	"PO002981"	"Delayed"	1655.76	117	1	53
-- "SH004807"	"PO000527"	"Damaged"	1453.17	112	1	53
-- "SH005075"	"PO001497"	"Delayed"	1668.11	109	1	53
-- "SH005283"	"PO000080"	"Damaged"	1506.88	109	1	53
-- "SH003857"	"PO000707"	"Damaged"	1534.66	107	1	53
-- "SH001465"	"PO001799"	"Damaged"	1548.10	106	1	53
-- "SH003875"	"PO001798"	"Damaged"	1794.88	103	1	53
-- "SH004555"	"PO001096"	"Damaged"	1758.21	102	1	53
-- "SH004390"	"PO000094"	"Damaged"	1489.20	102	2	53
-- "SH000073"	"PO002048"	"Delayed"	1240.75	102	1	53
-- "SH003859"	"PO000158"	"Delayed"	1453.11	101	1	53
-- "SH004401"	"PO003822"	"Damaged"	1705.02	101	1	53
-- "SH000418"	"PO001031"	"Delayed"	1598.45	101	1	53
-- "SH000091"	"PO001084"	"Damaged"	1609.47	100	1	53
-- "SH005079"	"PO002156"	"Delayed"	1669.13	99	1	53
-- "SH001851"	"PO002237"	"Delayed"	1772.10	99	1	53
-- "SH004125"	"PO002733"	"Delayed"	1625.37	99	1	53
-- "SH000853"	"PO004514"	"Delayed"	1681.23	98	1	53
-- "SH001885"	"PO003199"	"Damaged"	1487.87	97	1	53
-- "SH005219"	"PO001472"	"Damaged"	1293.08	97	1	53
-- "SH000164"	"PO002759"	"Delayed"	1545.75	97	1	53
-- "SH000374"	"PO003335"	"Delayed"	1746.41	97	1	53
-- "SH004999"	"PO003075"	"Delayed"	1529.52	97	1	53
-- "SH002270"	"PO004809"	"Delayed"	1694.83	95	1	53
-- "SH005245"	"PO004500"	"Delayed"	1663.27	95	1	53
-- "SH001545"	"PO000292"	"Delayed"	1558.16	94	1	53
-- "SH005375"	"PO002678"	"Delayed"	1685.69	94	1	53
-- "SH004897"	"PO003136"	"Delayed"	1678.86	94	1	53
-- "SH005685"	"PO000610"	"Delayed"	1505.45	94	1	53
-- "SH005213"	"PO003941"	"Delayed"	1469.03	94	1	53
-- "SH003801"	"PO002526"	"Delayed"	1447.24	93	1	53
-- "SH005371"	"PO003140"	"Damaged"	1682.41	93	1	53
-- "SH003761"	"PO004908"	"Delayed"	1491.88	93	1	53
-- "SH003120"	"PO001568"	"Damaged"	1745.42	92	1	53
-- "SH005237"	"PO003897"	"Damaged"	1347.02	91	1	53
-- "SH004439"	"PO002334"	"Damaged"	1637.45	91	1	53
-- "SH003029"	"PO002351"	"Delayed"	1735.23	91	1	53
-- "SH004697"	"PO000559"	"Delayed"	1412.92	91	1	53
-- "SH004961"	"PO004432"	"Damaged"	1516.13	90	1	53
-- "SH005206"	"PO003410"	"Damaged"	1753.58	90	2	53
-- "SH001923"	"PO003083"	"Delayed"	1741.26	90	1	53
-- "SH005767"	"PO001949"	"Damaged"	1747.94	90	1	53
-- "SH004427"	"PO000711"	"Delayed"	1558.93	89	1	53
-- "SH003727"	"PO004327"	"Delayed"	1367.73	89	1	53
-- "SH004892"	"PO002613"	"Damaged"	1593.42	89	2	53
-- "SH004441"	"PO003316"	"Damaged"	1657.20	89	1	53
-- "SH000570"	"PO000465"	"Damaged"	1679.63	89	1	53
-- "SH005129"	"PO000216"	"Delayed"	1603.13	89	1	53
-- "SH001848"	"PO003027"	"Delayed"	1776.52	89	1	53
-- "SH004709"	"PO003117"	"Damaged"	1063.06	89	1	53
-- "SH003883"	"PO004135"	"Damaged"	1778.00	89	1	53
-- "SH004313"	"PO004478"	"Delayed"	1541.59	89	1	53
-- "SH002202"	"PO003223"	"Damaged"	1437.34	89	1	53
-- "SH000495"	"PO000192"	"Delayed"	1702.27	88	1	53
-- "SH002116"	"PO003567"	"Damaged"	1709.29	88	1	53
-- "SH004377"	"PO004573"	"Delayed"	1792.18	88	1	53
-- "SH001212"	"PO000830"	"Delayed"	1448.68	88	1	53
-- "SH004809"	"PO004131"	"Delayed"	1715.91	88	1	53
-- "SH004787"	"PO000718"	"Delayed"	1539.27	88	1	53
-- "SH000810"	"PO002852"	"Delayed"	1602.10	88	1	53
-- "SH004395"	"PO002842"	"Damaged"	1783.24	87	1	53
-- "SH000025"	"PO003829"	"Delayed"	1728.67	87	1	53
-- "SH005771"	"PO002838"	"Damaged"	1444.04	87	1	53
-- "SH004363"	"PO004236"	"Damaged"	1633.32	87	1	53
-- "SH005413"	"PO003332"	"Delayed"	1760.97	87	1	53
-- "SH004451"	"PO001411"	"Delayed"	1219.02	86	1	53
-- "SH001814"	"PO000342"	"Delayed"	1555.35	86	1	53
-- "SH005525"	"PO000212"	"Damaged"	1471.13	86	1	53
-- "SH002707"	"PO000334"	"Delayed"	1563.38	85	1	53
-- "SH003865"	"PO002241"	"Damaged"	1555.16	85	1	53
-- "SH005108"	"PO003000"	"Damaged"	1481.03	84	2	53
-- "SH004831"	"PO001671"	"Delayed"	1657.73	84	1	53
-- "SH004637"	"PO001249"	"Damaged"	1759.99	84	1	53
-- "SH004337"	"PO004617"	"Damaged"	1764.90	84	1	53
-- "SH004823"	"PO002225"	"Delayed"	1404.36	84	1	53
-- "SH004415"	"PO004057"	"Delayed"	1553.03	83	1	53
-- "SH003809"	"PO002111"	"Delayed"	1431.81	83	1	53
-- "SH004175"	"PO002688"	"Delayed"	1593.98	83	1	53
-- "SH002891"	"PO002339"	"Delayed"	1607.31	82	1	53
-- "SH001120"	"PO000823"	"Damaged"	1433.43	82	1	53
-- "SH000764"	"PO004860"	"Damaged"	1637.34	82	1	53
-- "SH002470"	"PO002001"	"Damaged"	1774.70	81	1	53
-- "SH005019"	"PO001102"	"Damaged"	1794.07	81	1	53
-- "SH003853"	"PO002964"	"Delayed"	1434.97	81	1	53
-- "SH001912"	"PO000575"	"Delayed"	1614.39	81	1	53
-- "SH005689"	"PO004140"	"Damaged"	1465.65	80	1	53
-- "SH005335"	"PO003161"	"Damaged"	1395.34	80	1	53
-- "SH003551"	"PO003387"	"Delayed"	1344.72	79	1	53
-- "SH002413"	"PO004522"	"Damaged"	1735.57	79	1	53
-- "SH000406"	"PO004273"	"Damaged"	1782.94	79	1	53
-- "SH004900"	"PO001779"	"Damaged"	1788.49	79	2	53
-- "SH004161"	"PO004453"	"Delayed"	1654.60	79	1	53
-- "SH001348"	"PO003593"	"Delayed"	1127.66	79	1	53
-- "SH002670"	"PO003774"	"Delayed"	1502.68	79	1	53
-- "SH004652"	"PO000849"	"Damaged"	1678.62	79	2	53
-- "SH005357"	"PO001895"	"Delayed"	1573.50	79	1	53
-- "SH000116"	"PO004182"	"Delayed"	1325.92	79	1	53
-- "SH004473"	"PO002706"	"Delayed"	1595.72	79	1	53
-- "SH000648"	"PO001000"	"Delayed"	1335.13	78	1	53
-- "SH005561"	"PO002872"	"Delayed"	1749.05	78	1	53
-- "SH003949"	"PO003439"	"Damaged"	1662.72	78	1	53
-- "SH003379"	"PO004697"	"Delayed"	1265.74	78	1	53
-- "SH003887"	"PO003982"	"Damaged"	1315.94	78	1	53
-- "SH005599"	"PO004330"	"Damaged"	1430.44	78	1	53
-- "SH005665"	"PO003938"	"Damaged"	1711.30	78	1	53
-- "SH004867"	"PO004420"	"Delayed"	1638.56	78	1	53
-- "SH003565"	"PO003105"	"Damaged"	1542.06	77	1	53
-- "SH004589"	"PO000551"	"Damaged"	1725.99	77	1	53
-- "SH004743"	"PO001506"	"Damaged"	1248.17	77	1	53
-- "SH000691"	"PO000520"	"Delayed"	1423.63	77	1	53
-- "SH004877"	"PO004607"	"Damaged"	1737.85	77	1	53
-- "SH003525"	"PO002501"	"Damaged"	1114.48	76	1	53
-- "SH003957"	"PO004085"	"Delayed"	1792.77	76	1	53
-- "SH002760"	"PO004644"	"Damaged"	1252.50	76	1	53
-- "SH000565"	"PO001630"	"Delayed"	1746.43	76	1	53
-- "SH004615"	"PO003566"	"Damaged"	1506.08	76	1	53
-- "SH001527"	"PO004053"	"Damaged"	1664.63	76	1	53
-- "SH004837"	"PO001456"	"Damaged"	1695.01	75	1	53
-- "SH004785"	"PO004921"	"Damaged"	1349.74	75	1	53
-- "SH004425"	"PO002874"	"Delayed"	1447.30	75	1	53
-- "SH004793"	"PO004696"	"Damaged"	1584.34	75	1	53
-- "SH001274"	"PO001088"	"Delivered"	1680.81	75	1	53
-- "SH001350"	"PO000062"	"Delayed"	1696.16	75	1	53
-- "SH003967"	"PO004118"	"Delayed"	1600.00	75	1	53
-- "SH003324"	"PO002562"	"Delayed"	1317.85	74	1	53
-- "SH005287"	"PO000855"	"Damaged"	1687.06	74	1	53
-- "SH005025"	"PO000655"	"Damaged"	1673.39	74	1	53
-- "SH002871"	"PO001274"	"Delivered"	1672.03	74	1	53
-- "SH004606"	"PO003715"	"Delivered"	1748.25	74	2	53
-- "SH000656"	"PO003100"	"Delayed"	1421.50	74	1	53
-- "SH005629"	"PO002480"	"Delayed"	1661.49	74	1	53
-- "SH004997"	"PO004944"	"Damaged"	1488.99	74	1	53
-- "SH004189"	"PO001751"	"Damaged"	1605.91	74	1	53
-- "SH004433"	"PO004389"	"Delayed"	1135.89	73	1	53
-- "SH002522"	"PO002380"	"Damaged"	1742.03	73	1	53
-- "SH000603"	"PO002369"	"Damaged"	1657.01	73	1	53
-- "SH000039"	"PO004658"	"Delayed"	1555.41	73	1	53
-- "SH003817"	"PO000994"	"Damaged"	1610.65	73	1	53
-- "SH005613"	"PO004276"	"Damaged"	1690.70	73	1	53
-- "SH004069"	"PO003187"	"Damaged"	1248.43	73	1	53
-- "SH003841"	"PO003250"	"Delayed"	1139.06	72	1	53
-- "SH004673"	"PO003648"	"Damaged"	1676.60	72	1	53
-- "SH001573"	"PO004935"	"Damaged"	1648.73	72	1	53
-- "SH003233"	"PO001384"	"Delayed"	1291.41	72	1	53
-- "SH005369"	"PO001746"	"Delayed"	1473.77	72	1	53
-- "SH003395"	"PO000973"	"Delayed"	1251.73	72	1	53
-- "SH004159"	"PO002108"	"Damaged"	1047.59	72	1	53
-- "SH004735"	"PO003034"	"Delayed"	1377.53	72	1	53
-- "SH003829"	"PO001164"	"Damaged"	1291.10	72	1	53
-- "SH000898"	"PO000749"	"Delayed"	1452.67	72	1	53
-- "SH005291"	"PO003758"	"Delayed"	1579.67	72	1	53
-- "SH005717"	"PO004189"	"Damaged"	1513.34	72	1	53
-- "SH000813"	"PO001395"	"Delayed"	1295.24	72	1	53
-- "SH005395"	"PO002598"	"Damaged"	1493.55	71	1	53
-- "SH004057"	"PO000328"	"Damaged"	968.89	71	1	53
-- "SH005093"	"PO001125"	"Delayed"	1179.44	71	1	53
-- "SH003869"	"PO003270"	"Damaged"	1444.23	71	1	53
-- "SH001487"	"PO002768"	"Damaged"	1297.72	71	1	53
-- "SH003154"	"PO001515"	"Damaged"	1672.90	71	1	53
-- "SH005161"	"PO004200"	"Damaged"	1130.53	71	1	53
-- "SH002989"	"PO003574"	"Damaged"	1589.64	71	1	53
-- "SH004180"	"PO002922"	"Damaged"	1081.28	71	2	53
-- "SH001970"	"PO001834"	"Delivered"	1729.42	71	1	53
-- "SH004575"	"PO000022"	"Damaged"	1599.49	71	1	53
-- "SH002795"	"PO002950"	"Delayed"	1288.44	71	1	53
-- "SH005309"	"PO002808"	"Damaged"	1667.86	71	1	53
-- "SH002049"	"PO001477"	"Delayed"	1416.74	71	1	53
-- "SH003634"	"PO002700"	"Delayed"	1770.27	70	1	53
-- "SH004248"	"PO004877"	"Damaged"	1415.34	70	2	53
-- "SH004839"	"PO003257"	"Delayed"	1232.24	70	1	53
-- "SH003729"	"PO000497"	"Delayed"	1623.20	70	1	53
-- "SH000177"	"PO002398"	"Damaged"	1733.15	70	1	53
-- "SH003227"	"PO001107"	"In-Transit"	1738.10	69	1	53
-- "SH003903"	"PO001824"	"Delayed"	1734.38	69	1	53
-- "SH001661"	"PO002417"	"Delayed"	1436.10	69	1	53
-- "SH003861"	"PO001865"	"Delayed"	810.62	69	1	53
-- "SH002121"	"PO001963"	"Delayed"	1377.92	69	1	53
-- "SH005505"	"PO000629"	"Delayed"	1013.94	69	1	53
-- "SH001219"	"PO002923"	"Damaged"	1186.40	69	1	53
-- "SH004238"	"PO001076"	"Delivered"	1622.99	69	2	53
-- "SH005567"	"PO004612"	"Damaged"	1179.60	69	1	53
-- "SH004626"	"PO002596"	"Damaged"	1708.49	69	2	53
-- "SH004610"	"PO000431"	"Delivered"	1763.30	69	2	53
-- "SH005082"	"PO001725"	"Damaged"	1063.45	69	2	53
-- "SH003334"	"PO002235"	"Damaged"	1792.39	69	1	53
-- "SH004355"	"PO004746"	"Delayed"	1300.78	68	1	53
-- "SH005373"	"PO004146"	"Damaged"	1516.67	68	1	53
-- "SH002344"	"PO000526"	"Damaged"	1077.65	68	1	53
-- "SH004065"	"PO003616"	"Damaged"	1661.27	68	1	53
-- "SH005356"	"PO001473"	"Delivered"	1725.43	68	2	53
-- "SH001479"	"PO000786"	"Delivered"	1634.32	68	1	53
-- "SH003306"	"PO000359"	"Delivered"	1752.06	67	1	53
-- "SH004237"	"PO001076"	"Damaged"	1526.18	67	1	53
-- "SH003529"	"PO003230"	"Damaged"	1532.65	67	1	53
-- "SH005513"	"PO003287"	"Damaged"	1778.77	67	1	53
-- "SH004077"	"PO000406"	"Damaged"	1356.46	67	1	53
-- "SH004803"	"PO001073"	"Damaged"	1344.69	67	1	53
-- "SH004391"	"PO000903"	"Damaged"	1188.75	67	1	53
-- "SH002086"	"PO001879"	"Damaged"	1661.86	67	1	53
-- "SH004064"	"PO003737"	"Damaged"	1533.44	67	2	53
-- "SH004361"	"PO004438"	"Delayed"	1266.93	67	1	53
-- "SH003252"	"PO001509"	"Damaged"	1220.88	67	1	53
-- "SH004868"	"PO004420"	"Damaged"	1447.22	67	2	53
-- "SH001637"	"PO003650"	"Damaged"	1611.27	67	1	53
-- "SH004613"	"PO003984"	"Damaged"	1314.05	67	1	53
-- "SH003899"	"PO004319"	"Delayed"	1651.70	67	1	53
-- "SH002566"	"PO001109"	"Damaged"	1589.55	67	1	53
-- "SH005183"	"PO002648"	"Damaged"	1644.74	67	1	53
-- "SH000195"	"PO003723"	"Delivered"	1679.85	66	1	53
-- "SH004477"	"PO001598"	"Damaged"	1289.67	66	1	53
-- "SH000444"	"PO002146"	"Delayed"	1692.59	66	1	53
-- "SH005556"	"PO003559"	"Damaged"	1576.19	66	2	53
-- "SH001310"	"PO003997"	"Damaged"	1410.31	66	1	53
-- "SH002130"	"PO000155"	"Delayed"	1541.47	66	1	53
-- "SH000167"	"PO004291"	"Damaged"	1710.44	66	1	53
-- "SH000228"	"PO000428"	"Damaged"	1384.44	66	1	53
-- "SH005033"	"PO000874"	"Delayed"	1335.82	66	1	53
-- "SH003747"	"PO004731"	"Damaged"	1211.55	66	1	53
-- "SH004881"	"PO001887"	"Damaged"	1442.08	66	1	53
-- "SH004083"	"PO001654"	"Damaged"	1735.72	66	1	53
-- "SH004176"	"PO002688"	"Delivered"	1430.27	66	2	53
-- "SH004383"	"PO002855"	"Delayed"	1340.46	66	1	53
-- "SH000780"	"PO003494"	"Delayed"	1274.02	65	1	53
-- "SH000710"	"PO001621"	"Damaged"	1640.77	65	1	53
-- "SH000028"	"PO004925"	"Damaged"	1751.72	65	1	53
-- "SH004318"	"PO001177"	"Damaged"	1391.81	65	2	53
-- "SH002634"	"PO000313"	"Delivered"	1584.44	65	1	53
-- "SH001448"	"PO003584"	"Delayed"	1481.21	65	1	53
-- "SH002950"	"PO001373"	"Damaged"	1746.69	65	1	53
-- "SH002073"	"PO002132"	"Delayed"	1537.12	65	1	53
-- "SH003203"	"PO002882"	"Delayed"	1768.16	65	1	53
-- "SH002409"	"PO003666"	"Delayed"	1398.32	65	1	53
-- "SH001676"	"PO004591"	"Damaged"	1608.20	65	1	53
-- "SH005149"	"PO001317"	"Delayed"	1156.57	65	1	53
-- "SH003258"	"PO003740"	"Delayed"	1459.64	65	1	53
-- "SH003021"	"PO001316"	"Delivered"	1566.86	65	1	53
-- "SH004705"	"PO000790"	"Delayed"	1250.85	65	1	53
-- "SH004599"	"PO004572"	"Delayed"	1557.77	65	1	53
-- "SH005032"	"PO004887"	"Delivered"	1596.35	65	2	53
-- "SH005769"	"PO003733"	"Damaged"	1513.55	65	1	53
-- "SH003771"	"PO002658"	"Delayed"	1622.35	65	1	53
-- "SH005697"	"PO004745"	"Damaged"	1583.47	65	1	53
-- "SH002488"	"PO003656"	"Delayed"	1161.29	65	1	53
-- "SH005509"	"PO004286"	"Damaged"	1781.07	65	1	53
-- "SH004231"	"PO000379"	"Damaged"	1743.06	65	1	53
-- "SH002248"	"PO000596"	"Delivered"	1644.62	64	1	53
-- "SH001820"	"PO000121"	"Delayed"	1756.63	64	1	53
-- "SH003913"	"PO004216"	"Damaged"	1687.02	64	1	53
-- "SH001454"	"PO000215"	"Damaged"	1281.52	64	1	53
-- "SH005011"	"PO003671"	"Damaged"	1255.65	64	1	53
-- "SH004905"	"PO003246"	"Damaged"	1271.69	64	1	53
-- "SH004173"	"PO004153"	"Delayed"	1703.30	64	1	53
-- "SH000334"	"PO003451"	"Delayed"	1534.08	64	1	53
-- "SH004887"	"PO000943"	"Damaged"	1258.17	64	1	53
-- "SH003087"	"PO001808"	"Damaged"	1653.01	64	1	53
-- "SH001345"	"PO003405"	"Damaged"	1151.32	64	1	53
-- "SH004142"	"PO004792"	"Damaged"	1446.12	64	2	53
-- "SH001377"	"PO002988"	"Delayed"	1349.59	64	1	53
-- "SH005267"	"PO003792"	"Damaged"	1529.65	64	1	53
-- "SH005423"	"PO002685"	"Damaged"	1092.90	64	1	53
-- "SH002972"	"PO003163"	"Delivered"	1533.85	63	1	53
-- "SH004665"	"PO001708"	"Damaged"	1537.22	63	1	53
-- "SH004903"	"PO001872"	"Delayed"	1333.83	63	1	53
-- "SH002870"	"PO000205"	"Damaged"	1170.95	63	1	53
-- "SH002468"	"PO002312"	"Delayed"	1252.72	63	1	53
-- "SH002907"	"PO002454"	"Delivered"	1790.13	63	1	53
-- "SH004531"	"PO003844"	"Delayed"	1047.28	63	1	53
-- "SH005481"	"PO003006"	"Delayed"	1538.58	63	1	53
-- "SH004073"	"PO004062"	"Damaged"	1031.55	63	1	53
-- "SH002307"	"PO002947"	"Delayed"	1542.21	63	1	53
-- "SH003814"	"PO003703"	"Damaged"	1774.60	63	2	53
-- "SH002921"	"PO002921"	"Delayed"	1691.96	63	1	53
-- "SH001337"	"PO003794"	"Delivered"	1684.13	63	1	53
-- "SH004891"	"PO002613"	"Delayed"	1764.53	63	1	53
-- "SH004841"	"PO000706"	"Damaged"	1269.66	63	1	53
-- "SH001633"	"PO000921"	"Delayed"	1601.44	63	1	53
-- "SH005363"	"PO000200"	"Damaged"	1388.00	63	1	53
-- "SH005337"	"PO003627"	"Delayed"	1577.62	63	1	53
-- "SH000332"	"PO004079"	"Damaged"	1590.73	63	1	53
-- "SH004306"	"PO001003"	"Delivered"	1655.08	63	2	53
-- "SH003723"	"PO004529"	"Delayed"	1302.28	63	1	53
-- "SH000832"	"PO000281"	"Delayed"	1538.71	63	1	53
-- "SH000584"	"PO002424"	"In-Transit"	1767.73	63	1	53
-- "SH000579"	"PO004922"	"Delivered"	1769.94	63	1	53
-- "SH001156"	"PO003357"	"Damaged"	1645.44	63	1	53
-- "SH001207"	"PO003684"	"Delayed"	1110.17	63	1	53
-- "SH004942"	"PO000734"	"Damaged"	1049.07	63	2	53
-- "SH004379"	"PO004464"	"Damaged"	1786.36	63	1	53
-- "SH000378"	"PO004437"	"Damaged"	1743.99	62	1	53
-- "SH002848"	"PO003653"	"Delayed"	1396.77	62	1	53
-- "SH002710"	"PO001535"	"Delayed"	1568.61	62	1	53
-- "SH003783"	"PO000107"	"Delayed"	1566.44	62	1	53
-- "SH000435"	"PO003552"	"Delivered"	1674.77	62	1	53
-- "SH005229"	"PO003029"	"Damaged"	1440.71	62	1	53
-- "SH005255"	"PO002817"	"Delayed"	1602.96	62	1	53
-- "SH005265"	"PO001356"	"Damaged"	1309.54	62	1	53
-- "SH001876"	"PO000850"	"Delayed"	1469.50	62	1	53
-- "SH003893"	"PO004212"	"Damaged"	1784.73	62	1	53
-- "SH003946"	"PO001741"	"Delivered"	1529.02	62	2	53
-- "SH001588"	"PO000085"	"Delayed"	1606.40	62	1	53
-- "SH004123"	"PO002246"	"Delayed"	1753.80	62	1	53
-- "SH005469"	"PO004718"	"Delayed"	1730.11	62	1	53
-- "SH005499"	"PO001463"	"Delayed"	1157.70	62	1	53
-- "SH001044"	"PO003815"	"Damaged"	1512.08	62	1	53
-- "SH000755"	"PO004206"	"Damaged"	1143.46	62	1	53
-- "SH004817"	"PO002295"	"Damaged"	1390.28	62	1	53
-- "SH000555"	"PO000347"	"Delivered"	1729.89	62	1	53
-- "SH004449"	"PO003581"	"Delayed"	1625.98	62	1	53
-- "SH003143"	"PO000436"	"Delayed"	1611.40	62	1	53
-- "SH004715"	"PO000186"	"Delayed"	1674.19	61	1	53
-- "SH001200"	"PO004048"	"Delayed"	1187.06	61	1	53
-- "SH000658"	"PO000373"	"Delivered"	1796.36	61	1	53
-- "SH001131"	"PO002367"	"Delivered"	1666.56	61	1	53
-- "SH004481"	"PO002651"	"Delayed"	1641.27	61	1	53
-- "SH000713"	"PO004045"	"In-Transit"	1775.14	61	1	53
-- "SH003117"	"PO000048"	"Damaged"	1598.84	61	1	53
-- "SH005397"	"PO002250"	"Damaged"	928.59	61	1	53
-- "SH001001"	"PO003474"	"Delivered"	1793.19	61	1	53
-- "SH004519"	"PO002452"	"Damaged"	1130.14	61	1	53
-- "SH004863"	"PO004580"	"Delayed"	1792.74	61	1	53
-- "SH003823"	"PO002148"	"Delayed"	1034.38	61	1	53
-- "SH002833"	"PO004393"	"Delayed"	1449.06	61	1	53
-- "SH002807"	"PO001470"	"Delayed"	1774.34	61	1	53
-- "SH004721"	"PO000312"	"Delayed"	1125.90	61	1	53
-- "SH002984"	"PO000279"	"Delivered"	1420.80	61	1	53
-- "SH004183"	"PO001920"	"Delayed"	1312.33	60	1	53
-- "SH001989"	"PO002738"	"Delayed"	1192.03	60	1	53
-- "SH004851"	"PO000699"	"Damaged"	1776.08	60	1	53
-- "SH004541"	"PO001587"	"Damaged"	1582.07	60	1	53
-- "SH005770"	"PO003733"	"Delivered"	1599.96	60	2	53
-- "SH002219"	"PO000146"	"Delivered"	1783.64	60	1	53
-- "SH004479"	"PO004183"	"Delayed"	1294.42	60	1	53
-- "SH003891"	"PO004705"	"Damaged"	1676.31	60	1	53
-- "SH002495"	"PO001570"	"Damaged"	1636.13	60	1	53
-- "SH001069"	"PO004605"	"Damaged"	904.92	60	1	53
-- "SH001009"	"PO004304"	"Delivered"	1711.92	60	1	53
-- "SH004251"	"PO001507"	"Delayed"	1782.48	60	1	53
-- "SH005055"	"PO003315"	"Delayed"	1765.58	60	1	53
-- "SH003715"	"PO001166"	"Damaged"	1729.62	60	1	53
-- "SH000408"	"PO004540"	"Damaged"	1426.46	60	1	53
-- "SH003209"	"PO000506"	"Damaged"	1100.25	60	1	53
-- "SH004343"	"PO002206"	"Damaged"	1488.01	60	1	53
-- "SH005615"	"PO003969"	"Delayed"	1730.90	60	1	53
-- "SH002731"	"PO004761"	"Damaged"	1706.45	60	1	53
-- "SH003312"	"PO004641"	"Delivered"	1782.79	60	1	53
-- "SH000510"	"PO002859"	"Delivered"	1429.49	60	1	53
-- "SH004799"	"PO003655"	"Delayed"	1612.15	60	1	53
-- "SH000484"	"PO004966"	"Damaged"	909.77	60	1	53
-- "SH004559"	"PO002942"	"Delayed"	1427.04	60	1	53
-- "SH003942"	"PO001513"	"Delivered"	1472.03	60	2	53
-- "SH005411"	"PO004502"	"Delayed"	1280.05	60	1	53
-- "SH001441"	"PO001742"	"Delivered"	1418.39	60	1	53
-- "SH001701"	"PO001438"	"Delivered"	1792.26	59	1	53
-- "SH003739"	"PO001937"	"Damaged"	1193.73	59	1	53
-- "SH004447"	"PO003443"	"Damaged"	1323.12	59	1	53
-- "SH002199"	"PO004849"	"Damaged"	1055.86	59	1	53
-- "SH004027"	"PO000533"	"Damaged"	1534.79	59	1	53
-- "SH003550"	"PO000745"	"Delivered"	1717.74	59	1	53
-- "SH003929"	"PO003515"	"Damaged"	1343.07	59	1	53
-- "SH004723"	"PO003588"	"Damaged"	1084.89	59	1	53
-- "SH002084"	"PO004230"	"Damaged"	1496.98	59	1	53
-- "SH005125"	"PO001889"	"Damaged"	797.27	59	1	53
-- "SH003537"	"PO004584"	"Damaged"	1528.08	59	1	53
-- "SH003895"	"PO003925"	"Damaged"	1215.00	59	1	53
-- "SH005121"	"PO002802"	"Delayed"	1047.28	59	1	53
-- "SH003348"	"PO004205"	"Delivered"	1734.79	59	1	53
-- "SH000782"	"PO001823"	"Delayed"	1494.35	59	1	53
-- "SH004969"	"PO004803"	"Delayed"	1564.79	59	1	53
-- "SH003677"	"PO003466"	"Delayed"	1369.39	59	1	53
-- "SH002408"	"PO004168"	"Delayed"	1363.19	59	1	53
-- "SH004215"	"PO002573"	"Damaged"	1769.67	59	1	53
-- "SH005023"	"PO004542"	"Damaged"	1529.69	59	1	53
-- "SH000088"	"PO001659"	"Damaged"	1514.63	59	1	53
-- "SH000341"	"PO000136"	"Damaged"	1673.90	59	1	53
-- "SH004813"	"PO004547"	"Damaged"	1621.11	59	1	53
-- "SH004825"	"PO004676"	"Damaged"	986.02	59	1	53
-- "SH002714"	"PO003572"	"Delivered"	1659.22	59	1	53
-- "SH004784"	"PO004971"	"Damaged"	1437.95	58	2	53
-- "SH000115"	"PO004909"	"Delivered"	1747.23	58	1	53
-- "SH000245"	"PO001672"	"Delivered"	1650.13	58	1	53
-- "SH000284"	"PO000550"	"Delivered"	1726.90	58	1	53
-- "SH000593"	"PO001583"	"Delayed"	1606.25	58	1	53
-- "SH000623"	"PO001569"	"Delivered"	1641.45	58	1	53
-- "SH000752"	"PO004466"	"Delivered"	1676.72	58	1	53
-- "SH001227"	"PO001005"	"Delivered"	1567.18	58	1	53
-- "SH001428"	"PO000263"	"Delayed"	1539.14	58	1	53
-- "SH001894"	"PO002119"	"Delivered"	1677.93	58	1	53
-- "SH002133"	"PO004632"	"Delivered"	1532.44	58	1	53
-- "SH002335"	"PO001101"	"Damaged"	1577.49	58	1	53
-- "SH002356"	"PO003071"	"In-Transit"	1797.75	58	1	53
-- "SH002597"	"PO000667"	"Delivered"	1779.21	58	1	53
-- "SH002719"	"PO004663"	"Delivered"	1537.25	58	1	53
-- "SH002817"	"PO000399"	"Delivered"	1681.59	58	1	53
-- "SH002974"	"PO003680"	"Delayed"	1644.07	58	1	53
-- "SH003019"	"PO001048"	"Delivered"	1581.73	58	1	53
-- "SH003052"	"PO002302"	"Delayed"	1256.15	58	1	53
-- "SH003358"	"PO000479"	"Delivered"	1633.27	58	1	53
-- "SH003572"	"PO003600"	"Delivered"	1478.32	58	1	53
-- "SH003807"	"PO004084"	"Damaged"	1025.92	58	1	53
-- "SH003933"	"PO004371"	"Delayed"	1143.31	58	1	53
-- "SH004211"	"PO001971"	"Damaged"	1472.36	58	1	53
-- "SH004255"	"PO001094"	"Delayed"	1465.12	58	1	53
-- "SH004301"	"PO002765"	"Damaged"	1715.75	58	1	53
-- "SH004308"	"PO001912"	"Damaged"	1613.56	58	2	53
-- "SH004335"	"PO004169"	"Delayed"	1586.08	58	1	53
-- "SH004368"	"PO003597"	"Delivered"	1541.65	58	2	53
-- "SH004437"	"PO001784"	"Delayed"	1088.05	58	1	53
-- "SH004866"	"PO002511"	"Damaged"	1133.86	58	2	53
-- "SH004995"	"PO001565"	"Delayed"	1351.94	58	1	53
-- "SH005017"	"PO000827"	"Damaged"	1175.85	58	1	53
-- "SH005197"	"PO002697"	"Damaged"	1719.76	58	1	53
-- "SH005261"	"PO000803"	"Delayed"	1702.69	58	1	53
-- "SH005639"	"PO002166"	"Damaged"	1320.09	58	1	53
-- "SH005670"	"PO003965"	"Damaged"	1094.12	58	2	53
-- "SH005727"	"PO000523"	"Delayed"	1440.58	58	1	53
-- "SH005729"	"PO000607"	"Delayed"	1707.67	58	1	53
-- "SH005750"	"PO002200"	"Delivered"	1660.43	58	2	53
-- "SH002244"	"PO000919"	"Damaged"	1774.38	57	1	53
-- "SH004381"	"PO002522"	"Delayed"	1520.41	57	1	53
-- "SH003833"	"PO002973"	"Damaged"	1580.03	57	1	53
-- "SH005184"	"PO002648"	"Damaged"	1614.13	57	2	53
-- "SH004577"	"PO004505"	"Damaged"	918.68	57	1	53
-- "SH002993"	"PO004519"	"Delayed"	1477.66	57	1	53
-- "SH003065"	"PO003398"	"Delivered"	1714.94	57	1	53
-- "SH005047"	"PO000363"	"Delayed"	1602.16	57	1	53
-- "SH003689"	"PO003508"	"Delayed"	1747.75	57	1	53
-- "SH005621"	"PO002864"	"Damaged"	1161.19	57	1	53
-- "SH003702"	"PO001844"	"Damaged"	903.01	57	2	53
-- "SH004946"	"PO003455"	"Damaged"	1277.51	57	2	53
-- "SH004345"	"PO004700"	"Delayed"	967.42	57	1	53
-- "SH000682"	"PO000319"	"Damaged"	1481.98	57	1	53
-- "SH004543"	"PO000813"	"Delayed"	1576.76	57	1	53
-- "SH000967"	"PO001733"	"Delivered"	1780.91	57	1	53
-- "SH001361"	"PO000252"	"Delivered"	1603.14	57	1	53
-- "SH004195"	"PO003783"	"Damaged"	1305.19	57	1	53
-- "SH001709"	"PO002958"	"Delayed"	1664.38	57	1	53
-- "SH001822"	"PO000744"	"In-Transit"	1591.64	57	1	53
-- "SH004423"	"PO002091"	"Damaged"	1528.49	57	1	53
-- "SH001844"	"PO002207"	"Damaged"	1597.98	57	1	53
-- "SH004109"	"PO001721"	"Damaged"	1539.41	57	1	53
-- "SH005315"	"PO001592"	"Damaged"	1762.94	57	1	53
-- "SH005295"	"PO004561"	"Damaged"	1664.65	57	1	53
-- "SH004515"	"PO002345"	"Damaged"	1651.02	57	1	53
-- "SH004446"	"PO001100"	"Damaged"	1115.90	57	2	53
-- "SH004432"	"PO003719"	"Damaged"	1163.18	56	2	53
-- "SH004745"	"PO004317"	"Delayed"	986.20	56	1	53
-- "SH000002"	"PO001192"	"Delayed"	1444.79	56	1	53
-- "SH004399"	"PO003640"	"Damaged"	1546.42	56	1	53
-- "SH004386"	"PO004244"	"Damaged"	1162.79	56	2	53
-- "SH004219"	"PO001298"	"Damaged"	1188.20	56	1	53
-- "SH004845"	"PO004977"	"Delayed"	1548.94	56	1	53
-- "SH004060"	"PO003148"	"Damaged"	1577.61	56	2	53
-- "SH004037"	"PO001878"	"Damaged"	1621.80	56	1	53
-- "SH003837"	"PO002753"	"Damaged"	817.52	56	1	53
-- "SH003798"	"PO001527"	"Delivered"	1674.16	56	2	53
-- "SH004925"	"PO002943"	"Delayed"	1288.11	56	1	53
-- "SH003733"	"PO004413"	"Damaged"	1545.78	56	1	53
-- "SH003321"	"PO004704"	"Delivered"	1777.09	56	1	53
-- "SH003105"	"PO004982"	"Delivered"	1620.97	56	1	53
-- "SH002639"	"PO000440"	"Delayed"	1418.65	56	1	53
-- "SH002523"	"PO002153"	"Delayed"	1433.98	56	1	53
-- "SH002451"	"PO003658"	"Delayed"	1480.42	56	1	53
-- "SH005746"	"PO004043"	"Delivered"	1719.51	56	2	53
-- "SH005241"	"PO000100"	"Delayed"	1062.04	56	1	53
-- "SH002046"	"PO001943"	"Delayed"	1529.44	56	1	53
-- "SH000080"	"PO000004"	"Delayed"	1539.20	56	1	53
-- "SH002043"	"PO004090"	"Delayed"	1262.59	56	1	53
-- "SH001976"	"PO004939"	"Delayed"	1279.02	56	1	53
-- "SH001914"	"PO000009"	"Damaged"	1320.09	56	1	53
-- "SH005333"	"PO004624"	"Delayed"	1394.78	56	1	53
-- "SH005355"	"PO001473"	"Delayed"	1040.12	56	1	53
-- "SH001682"	"PO004506"	"Damaged"	1714.25	56	1	53
-- "SH005431"	"PO002534"	"Damaged"	841.25	56	1	53
-- "SH001307"	"PO002449"	"Delayed"	1673.93	56	1	53
-- "SH000875"	"PO001097"	"Delivered"	1675.92	56	1	53
-- "SH000736"	"PO004941"	"Delivered"	1792.64	56	1	53
-- "SH004595"	"PO002404"	"Delayed"	1722.86	56	1	53
-- "SH004534"	"PO001729"	"Delivered"	1503.96	56	2	53
-- "SH005669"	"PO003965"	"Delayed"	1691.22	55	1	53
-- "SH002263"	"PO002053"	"Damaged"	1331.16	55	1	53
-- "SH003943"	"PO003921"	"Delayed"	937.90	55	1	53
-- "SH002238"	"PO001876"	"Delayed"	1495.89	55	1	53
-- "SH005225"	"PO003130"	"Delayed"	1786.37	55	1	53
-- "SH002217"	"PO001864"	"Delivered"	1468.65	55	1	53
-- "SH005233"	"PO001079"	"Delayed"	1597.74	55	1	53
-- "SH002174"	"PO003119"	"Damaged"	1687.40	55	1	53
-- "SH002107"	"PO002813"	"Delayed"	1732.81	55	1	53
-- "SH000487"	"PO001969"	"Delayed"	1558.49	55	1	53
-- "SH000203"	"PO001996"	"Damaged"	1573.83	55	1	53
-- "SH004105"	"PO000410"	"Damaged"	1528.42	55	1	53
-- "SH004647"	"PO004348"	"Delayed"	1080.30	55	1	53
-- "SH001897"	"PO004645"	"Delivered"	1647.59	55	1	53
-- "SH001864"	"PO002520"	"Delivered"	1353.28	55	1	53
-- "SH005339"	"PO002219"	"Damaged"	1345.48	55	1	53
-- "SH004636"	"PO004678"	"Damaged"	1388.44	55	2	53
-- "SH001815"	"PO003869"	"Delivered"	1609.34	55	1	53
-- "SH001802"	"PO000845"	"Delivered"	1740.86	55	1	53
-- "SH001797"	"PO000782"	"Delayed"	1122.30	55	1	53
-- "SH001724"	"PO002095"	"Delayed"	1401.32	55	1	53
-- "SH004763"	"PO000197"	"Delayed"	1066.89	55	1	53
-- "SH001416"	"PO002757"	"Delayed"	1700.98	55	1	53
-- "SH004364"	"PO004236"	"Damaged"	1306.12	55	2	53
-- "SH004552"	"PO001573"	"Delivered"	1758.43	55	2	53
-- "SH001270"	"PO000754"	"Delivered"	1744.75	55	1	53
-- "SH001101"	"PO002530"	"Delivered"	1661.38	55	1	53
-- "SH001016"	"PO003843"	"Damaged"	1443.30	55	1	53
-- "SH000988"	"PO004665"	"Damaged"	1328.24	55	1	53
-- "SH000835"	"PO003225"	"Delivered"	1716.07	55	1	53
-- "SH003756"	"PO001239"	"Damaged"	1767.61	55	2	53
-- "SH003767"	"PO001899"	"Delayed"	1582.58	55	1	53
-- "SH003630"	"PO003042"	"Delivered"	1368.34	55	1	53
-- "SH005735"	"PO004588"	"Delayed"	1736.08	55	1	53
-- "SH003488"	"PO002198"	"Damaged"	1777.56	55	1	53
-- "SH003454"	"PO001083"	"Delivered"	1592.56	55	1	53
-- "SH003343"	"PO002348"	"Delivered"	1533.46	55	1	53
-- "SH003780"	"PO000546"	"Delivered"	1720.64	55	2	53
-- "SH003789"	"PO002340"	"Damaged"	1703.96	55	1	53
-- "SH002873"	"PO003239"	"Delivered"	1625.24	55	1	53
-- "SH005761"	"PO003222"	"Damaged"	1739.42	55	1	53
-- "SH002528"	"PO004981"	"Damaged"	1748.65	55	1	53
-- "SH000147"	"PO003377"	"Delivered"	1586.23	54	1	53
-- "SH005154"	"PO003158"	"Delivered"	1585.39	54	2	53
-- "SH002388"	"PO000770"	"Delivered"	1639.15	54	1	53
-- "SH002308"	"PO004652"	"Delayed"	968.25	54	1	53
-- "SH003825"	"PO004454"	"Damaged"	1626.03	54	1	53
-- "SH000314"	"PO003449"	"Delivered"	1527.08	54	1	53
-- "SH001414"	"PO003228"	"Delivered"	1519.22	54	1	53
-- "SH000599"	"PO003520"	"Delivered"	1398.25	54	1	53
-- "SH001363"	"PO004719"	"Delayed"	1316.77	54	1	53
-- "SH005471"	"PO002807"	"Delayed"	1337.15	54	1	53
-- "SH004208"	"PO004374"	"Delivered"	1728.98	54	2	53
-- "SH002737"	"PO003476"	"Delayed"	1130.16	54	1	53
-- "SH003489"	"PO000119"	"Delayed"	1228.08	54	1	53
-- "SH005673"	"PO003319"	"Damaged"	1416.73	54	1	53
-- "SH005507"	"PO001859"	"Delayed"	1477.67	54	1	53
-- "SH005247"	"PO000071"	"Delayed"	675.13	54	1	53
-- "SH000507"	"PO003724"	"Delivered"	1593.50	54	1	53
-- "SH000488"	"PO000127"	"Delivered"	1695.00	54	1	53
-- "SH001109"	"PO004197"	"Delivered"	1753.80	54	1	53
-- "SH001984"	"PO000239"	"Delayed"	1181.87	54	1	53
-- "SH000386"	"PO000132"	"Delivered"	1683.48	54	1	53
-- "SH004659"	"PO001905"	"Damaged"	1768.38	54	1	53
-- "SH001906"	"PO003708"	"Delivered"	1643.03	54	1	53
-- "SH000573"	"PO001264"	"Delivered"	1754.40	54	1	53
-- "SH001900"	"PO002633"	"Delayed"	1748.07	54	1	53
-- "SH005311"	"PO004938"	"Delayed"	979.31	54	1	53
-- "SH003793"	"PO004553"	"Delayed"	1487.08	54	1	53
-- "SH002558"	"PO002499"	"Damaged"	1464.01	54	1	53
-- "SH004213"	"PO000452"	"Damaged"	1226.31	54	1	53
-- "SH004426"	"PO002874"	"Damaged"	1607.34	54	2	53
-- "SH002791"	"PO003891"	"Delivered"	1546.33	54	1	53
-- "SH005597"	"PO002494"	"Delayed"	1204.77	54	1	53
-- "SH004849"	"PO003397"	"Delayed"	1225.33	54	1	53
-- "SH004165"	"PO002967"	"Damaged"	1342.12	54	1	53
-- "SH004747"	"PO003646"	"Damaged"	1265.32	54	1	53
-- "SH004340"	"PO003929"	"Delivered"	1797.34	54	2	53
-- "SH000670"	"PO002014"	"Damaged"	804.74	54	1	53
-- "SH004352"	"PO000636"	"Delivered"	1673.31	54	2	53
-- "SH004166"	"PO002967"	"Delivered"	1554.86	54	2	53
-- "SH005622"	"PO002864"	"Delivered"	1488.46	54	2	53
-- "SH001644"	"PO003913"	"Damaged"	1197.40	54	1	53
-- "SH001568"	"PO000477"	"Damaged"	1793.48	54	1	53

-- 6. DISTANCE VS SHIPMENT PROBLEMS
-- Business question: Do longer-distance shipments have more repeated attempts
-- or longer transit durations?

SELECT
    CASE
        WHEN distance_km < 100 THEN 'Under 100 km'
        WHEN distance_km < 300 THEN '100-299 km'
        WHEN distance_km < 500 THEN '300-499 km'
        ELSE '500 km and above'
    END AS distance_range,
    COUNT(*) AS total_shipments,
    COUNT(*) FILTER (
        WHERE status ='Damaged' or status = 'Delayed'
    ) AS failed_shipments,
    COUNT(*) FILTER (
        WHERE shipment_attempt > 1
    ) AS multiple_attempt_shipments,
    ROUND(AVG(transit_duration_hrs::numeric), 2) AS avg_transit_hours,
    ROUND(AVG(shipment_attempt::numeric), 2) AS avg_attempts
FROM shipments
WHERE distance_km IS NOT NULL
GROUP BY distance_range
ORDER BY MIN(distance_km);

-- "distance_range"	"total_shipments"	"failed_shipments"	"multiple_attempt_shipments"	"avg_transit_hours"	"avg_attempts"
-- "Under 100 km"	205	71	45	2.00	1.22
-- "100-299 km"	690	223	132	5.87	1.19
-- "300-499 km"	624	213	112	12.00	1.18
-- "500 km and above"	4281	1410	761	34.74	1.18