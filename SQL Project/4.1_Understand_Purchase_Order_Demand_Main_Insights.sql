/*
4.1 – Understand Purchase Order Demand
Database: PostgreSQL
Purpose: Analyse where and how purchase order demand is generated.

Main analyses:
1. Monthly purchase demand
2. Warehouse-wise purchase demand
3. Supplier-wise purchase demand
4. Product category demand
5. Purchase order priority analysis
6. Overall procurement spending
7. Supplier dependency analysis
*/

-- 1. MONTHLY PURCHASE DEMAND
-- Which months generate the highest purchase order demand?
SELECT
    TO_CHAR(order_date, 'YYYY-MM') AS order_month,
    COUNT(DISTINCT po_id) AS total_orders,
    SUM(quantity_ordered) AS total_quantity,
    SUM(total_cost) AS total_spending
FROM purchase_orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY order_month;

-- "order_month"	"total_orders"	"total_quantity"	"total_spending"
-- "2024-01"	129	108881	70849163.33
-- "2024-02"	139	126882	119075638.38
-- "2024-03"	161	176223	122762870.62
-- "2024-04"	148	174735	114070546.43
-- "2024-05"	175	170272	154010254.88
-- "2024-06"	165	185648	136911892.42
-- "2024-07"	158	162662	104931168.83
-- "2024-08"	156	146455	120470760.54
-- "2024-09"	133	115584	63709596.68
-- "2024-10"	147	165361	112298319.09
-- "2024-11"	158	176107	131220178.45
-- "2024-12"	153	151607	113215878.99
-- "2025-01"	173	191961	137100972.13
-- "2025-02"	140	155781	125076798.31
-- "2025-03"	174	191082	164002166.68
-- "2025-04"	148	163907	102298180.72
-- "2025-05"	157	173351	130094004.66
-- "2025-06"	173	180752	202664829.84
-- "2025-07"	169	164136	133435915.69
-- "2025-08"	199	210001	137486402.37
-- "2025-09"	155	181075	113195973.15
-- "2025-10"	152	201780	126569871.40
-- "2025-11"	166	174494	173188255.95
-- "2025-12"	194	219492	169734869.95
-- "2026-01"	174	194319	163091249.22
-- "2026-02"	143	169512	96013078.82
-- "2026-03"	153	183435	165539976.06
-- "2026-04"	135	144810	121427722.42
-- "2026-05"	159	188615	108795348.99
-- "2026-06"	167	179130	183857272.25
-- "2026-07"	181	201011	136532971.64
-- "2026-08"	66	60508	40057402.19


-- 2. WAREHOUSE-WISE PURCHASE DEMAND
-- Which warehouses generate the highest purchase demand?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.city,
    w.region,
    COUNT(DISTINCT p.po_id) AS total_orders,
    SUM(p.quantity_ordered) AS total_quantity,
    SUM(p.total_cost) AS total_spending
FROM purchase_orders AS p
JOIN warehouses AS w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    w.city,
    w.region
ORDER BY total_quantity DESC;

-- "warehouse_id"	"warehouse_name"	"city"	"region"	"total_orders"	"total_quantity"	"total_spending"
-- "W027"	"NorthPeak Hyderabad Distribution Warehouse"	"Hyderabad"	"South"	383	434838	357193289.11
-- "W001"	"NorthPeak Kochi Distribution Warehouse"	"Kochi"	"South"	399	408496	271609596.60
-- "W030"	"NorthPeak Lucknow Distribution Warehouse"	"Lucknow"	"North"	369	374375	267921105.87
-- "W006"	"NorthPeak Mumbai Distribution Warehouse"	"Mumbai"	"West"	312	358989	295750912.07
-- "W005"	"NorthPeak Jaipur Regional Warehouse"	"Jaipur"	"North"	238	254111	179408756.88
-- "W004"	"NorthPeak Bengaluru Regional Warehouse"	"Bengaluru"	"South"	190	211676	190334348.22
-- "W009"	"NorthPeak Indore Regional Warehouse"	"Indore"	"Central"	191	205644	154592993.58
-- "W015"	"NorthPeak Coimbatore Regional Warehouse"	"Coimbatore"	"South"	208	204210	110948466.62
-- "W018"	"NorthPeak Coimbatore Regional Warehouse"	"Coimbatore"	"South"	151	194605	131692985.64
-- "W002"	"NorthPeak Bengaluru Regional Warehouse"	"Bengaluru"	"South"	188	179425	162203540.60
-- "W012"	"NorthPeak Chandigarh Regional Warehouse"	"Chandigarh"	"North"	165	176447	183631365.51
-- "W008"	"NorthPeak Jaipur Regional Warehouse"	"Jaipur"	"North"	171	176128	101851460.21
-- "W029"	"NorthPeak Nagpur Regional Warehouse"	"Nagpur"	"Central"	146	162753	106519128.89
-- "W025"	"NorthPeak Nagpur Local Warehouse"	"Nagpur"	"Central"	145	157132	108604145.17
-- "W022"	"NorthPeak Chandigarh Local Warehouse"	"Chandigarh"	"North"	146	153808	166422316.78
-- "W019"	"NorthPeak Bhopal Local Warehouse"	"Bhopal"	"Central"	126	147562	87256717.13
-- "W023"	"NorthPeak Coimbatore Regional Warehouse"	"Coimbatore"	"South"	147	144776	101773434.81
-- "W010"	"NorthPeak Nagpur Local Warehouse"	"Nagpur"	"Central"	138	138866	101336685.03
-- "W026"	"NorthPeak Nagpur Local Warehouse"	"Nagpur"	"Central"	139	135732	137837472.23
-- "W020"	"NorthPeak Surat Local Warehouse"	"Surat"	"West"	123	134421	123421211.98
-- "W024"	"NorthPeak Surat Local Warehouse"	"Surat"	"West"	106	128307	115378310.52
-- "W028"	"NorthPeak Mumbai Local Warehouse"	"Mumbai"	"West"	110	125385	63968924.01
-- "W007"	"NorthPeak Bengaluru Local Warehouse"	"Bengaluru"	"South"	93	122964	73370798.48
-- "W013"	"NorthPeak Bengaluru Local Warehouse"	"Bengaluru"	"South"	99	110087	110033300.86
-- "W016"	"NorthPeak Delhi Local Warehouse"	"Delhi"	"North"	94	103030	76152878.47
-- "W014"	"NorthPeak Visakhapatnam Local Warehouse"	"Visakhapatnam"	"East"	87	95406	41542804.66
-- "W003"	"NorthPeak Chandigarh Local Warehouse"	"Chandigarh"	"North"	86	94886	103079412.72
-- "W017"	"NorthPeak Nagpur Local Warehouse"	"Nagpur"	"Central"	93	92380	66398575.05
-- "W021"	"NorthPeak Visakhapatnam Local Warehouse"	"Visakhapatnam"	"East"	77	87797	57252758.11
-- "W011"	"NorthPeak Mumbai Local Warehouse"	"Mumbai"	"West"	80	75333	46201835.27

-- 3. SUPPLIER-WISE PURCHASE DEMAND
-- Which suppliers receive the highest purchasing demand?
SELECT
    s.supplier_id,
    s.supplier_name,
    s.city,
    s.supplier_category,
    s.reliability_rating,
    COUNT(DISTINCT p.po_id) AS total_orders,
    SUM(p.quantity_ordered) AS total_quantity,
    SUM(p.total_cost) AS total_spending
FROM purchase_orders AS p
JOIN suppliers AS s
    ON p.supplier_id = s.supplier_id
GROUP BY
    s.supplier_id,
    s.supplier_name,
    s.city,
    s.supplier_category,
    s.reliability_rating
ORDER BY total_spending DESC;

-- "supplier_id"	"supplier_name"	"city"	"supplier_category"	"reliability_rating"	"total_orders"	"total_quantity"	"total_spending"
-- "SUP0072"	"Galloway, Bishop and Smith"	"Coimbatore"	"Distributor"	3.86	38	43066	66570940.84
-- "SUP0101"	"Mcdowell, Dunlap and Green"	"Indore"	"Wholesaler"	3.57	42	39360	62208977.48
-- "SUP0007"	"Mccoy PLC"	"Hyderabad"	"Distributor"	4.00	40	46212	62123710.28
-- "SUP0140"	"Haas LLC"	"Pune"	"Distributor"	4.19	45	55124	54959992.34
-- "SUP0131"	"Williams-Harris"	"Jaipur"	"Manufacturer"	3.69	37	47984	53085619.53
-- "SUP0106"	"Prince and Sons"	"Nagpur"	"Distributor"	3.72	42	61187	50443338.90
-- "SUP0115"	"Phillips, Yu and Rodriguez"	"Lucknow"	"Wholesaler"	3.38	36	37067	50237247.13
-- "SUP0055"	"Garcia LLC"	"Kolkata"	"Manufacturer"	3.93	32	34398	49453909.34
-- "SUP0098"	"Nguyen-Mcpherson"	"Chennai"	"Distributor"	4.43	34	43038	47726260.21
-- "SUP0076"	"Mccormick-Cook"	"Lucknow"	"Distributor"	3.89	36	45778	47588975.69
-- "SUP0013"	"Davis-Joseph"	"Mumbai"	"Distributor"	4.25	32	51085	45995197.42
-- "SUP0029"	"Cruz, Barnett and Johnson"	"Bhopal"	"Distributor"	4.52	35	44522	44597821.56
-- "SUP0118"	"Nelson and Sons"	"Lucknow"	"Wholesaler"	3.79	37	51373	44583156.49
-- "SUP0002"	"Jones PLC"	"Ahmedabad"	"Wholesaler"	3.77	37	38932	43945178.89
-- "SUP0109"	"Cisneros, Sanders and Freeman"	"Bhopal"	"Distributor"	4.86	41	55816	43722868.62
-- "SUP0078"	"Moore, Kaiser and Johnson"	"Nagpur"	"Importer"	4.37	39	48141	42441936.74
-- "SUP0143"	"Hood Inc"	"Jaipur"	"Distributor"	3.73	33	41937	41767851.78
-- "SUP0124"	"Walters LLC"	"Kolkata"	"Distributor"	4.07	46	59556	41387097.27
-- "SUP0006"	"Serrano Inc"	"Pune"	"Manufacturer"	4.00	31	30748	41386927.39
-- "SUP0080"	"Baird, Sandoval and Bell"	"Coimbatore"	"Manufacturer"	3.11	36	35659	41052128.72
-- "SUP0056"	"Baker, Poole and Martin"	"Nagpur"	"Distributor"	3.85	32	38208	40965754.21
-- "SUP0135"	"Johnson-Smith"	"Bengaluru"	"Wholesaler"	3.46	32	48436	40405098.06
-- "SUP0130"	"Hurley and Sons"	"Lucknow"	"Manufacturer"	4.14	30	33782	39842400.24
-- "SUP0023"	"Duran PLC"	"Chennai"	"Manufacturer"	3.81	37	40576	39725016.02
-- "SUP0035"	"Ware-Fuentes"	"Hyderabad"	"Wholesaler"	2.97	46	41412	38492394.03
-- "SUP0037"	"Rosario-Hernandez"	"Coimbatore"	"Wholesaler"	3.40	29	35059	38377782.43
-- "SUP0034"	"Cole PLC"	"Kolkata"	"Distributor"	4.27	34	35096	38218240.26
-- "SUP0142"	"Fields, Sullivan and Bailey"	"Bengaluru"	"Distributor"	4.25	31	38766	38084641.58
-- "SUP0060"	"Boyer, Horton and Green"	"Indore"	"Wholesaler"	4.60	35	37547	37672163.85
-- "SUP0017"	"Hale and Sons"	"Pune"	"Distributor"	4.28	41	51844	37390388.90
-- "SUP0134"	"Thompson, Reed and Smith"	"Pune"	"Manufacturer"	4.10	35	31554	37200058.60
-- "SUP0020"	"Lynch-Jones"	"Chandigarh"	"Distributor"	3.24	46	41453	36982696.55
-- "SUP0047"	"Lee and Sons"	"Delhi"	"Manufacturer"	4.19	48	47874	36647840.17
-- "SUP0021"	"Barnes, Sherman and Hernandez"	"Mumbai"	"Manufacturer"	4.83	33	32450	36620861.78
-- "SUP0145"	"Martin-Miller"	"Visakhapatnam"	"Manufacturer"	3.38	33	44267	36560572.66
-- "SUP0073"	"Cooper, Day and Davenport"	"Bhopal"	"Wholesaler"	4.05	44	50892	36324730.09
-- "SUP0018"	"Andrews PLC"	"Hyderabad"	"Manufacturer"	4.06	38	41802	35614196.60
-- "SUP0061"	"Odonnell-Kelly"	"Pune"	"Distributor"	3.82	40	37150	35435518.76
-- "SUP0044"	"Lam-Deleon"	"Surat"	"Wholesaler"	3.62	31	34867	35107026.78
-- "SUP0128"	"Mcintosh-Adams"	"Chennai"	"Manufacturer"	4.18	30	32165	35084491.79
-- "SUP0045"	"Yates, Long and Ross"	"Kochi"	"Manufacturer"	3.15	30	37667	34945561.34
-- "SUP0069"	"Friedman-Diaz"	"Bhopal"	"Distributor"	3.85	34	40437	34773900.65
-- "SUP0137"	"Rodriguez-Fuentes"	"Pune"	"Wholesaler"	4.04	31	41282	33820127.70
-- "SUP0036"	"Ramirez, Perry and Howard"	"Surat"	"Manufacturer"	3.67	26	33937	33756644.78
-- "SUP0107"	"Schneider, Diaz and King"	"Ahmedabad"	"Manufacturer"	4.71	38	44284	33232674.46
-- "SUP0096"	"Romero PLC"	"Indore"	"Wholesaler"	3.97	31	31435	32744519.49
-- "SUP0079"	"Stein, Drake and Thomas"	"Chandigarh"	"Manufacturer"	3.90	35	41566	32353447.93
-- "SUP0009"	"Cherry Inc"	"Pune"	"Distributor"	4.51	35	38516	31683186.58
-- "SUP0141"	"Collier Ltd"	"Lucknow"	"Wholesaler"	3.64	37	47503	31390142.15
-- "SUP0123"	"Woodard-Adams"	"Kochi"	"Manufacturer"	4.32	27	41310	31000412.64
-- "SUP0097"	"Wolf Inc"	"Hyderabad"	"Distributor"	5.00	36	32015	30964782.93
-- "SUP0064"	"Shaffer Group"	"Delhi"	"Manufacturer"	4.85	24	20121	30950282.59
-- "SUP0112"	"Bowen Inc"	"Surat"	"Distributor"	4.15	37	36025	30758807.44
-- "SUP0144"	"Garrett LLC"	"Coimbatore"	"Importer"	3.44	37	40716	30729777.65
-- "SUP0024"	"Peterson-Bell"	"Ahmedabad"	"Distributor"	5.00	33	34800	30480538.27
-- "SUP0031"	"Brown-Tate"	"Visakhapatnam"	"Importer"	3.63	27	33277	30304206.34
-- "SUP0103"	"Martinez-Ramos"	"Mumbai"	"Wholesaler"	4.20	40	44378	29704557.84
-- "SUP0010"	"Garrison, Roberts and Thomas"	"Kochi"	"Wholesaler"	4.30	31	50031	29586427.61
-- "SUP0089"	"Fisher, Hardin and Shaw"	"Jaipur"	"Wholesaler"	4.76	30	32844	29361405.53
-- "SUP0059"	"Chang LLC"	"Coimbatore"	"Importer"	3.95	28	37420	29343137.10
-- "SUP0116"	"Bonilla Inc"	"Pune"	"Manufacturer"	4.09	32	39153	28614663.13
-- "SUP0046"	"Olson Group"	"Coimbatore"	"Distributor"	3.10	25	30310	28350187.36
-- "SUP0150"	"Kaufman-Payne"	"Surat"	"Wholesaler"	3.23	34	34577	27979754.26
-- "SUP0082"	"Santos, Rose and Peck"	"Jaipur"	"Manufacturer"	4.45	37	40081	27919006.54
-- "SUP0074"	"Browning Ltd"	"Ahmedabad"	"Wholesaler"	4.72	41	49268	27873699.17
-- "SUP0051"	"Johnson, Sawyer and Mendez"	"Pune"	"Distributor"	4.96	27	35412	27794716.86
-- "SUP0110"	"Wall, Martin and Reynolds"	"Bhopal"	"Distributor"	3.77	32	36820	27654789.77
-- "SUP0004"	"Lewis, Miller and Barnes"	"Chandigarh"	"Importer"	4.20	36	40015	27615363.63
-- "SUP0058"	"Thomas-Daniels"	"Pune"	"Manufacturer"	4.25	33	37847	27282822.37
-- "SUP0053"	"Diaz, Martinez and Sweeney"	"Bhopal"	"Importer"	4.05	28	28037	27222351.23
-- "SUP0108"	"Ponce and Sons"	"Ahmedabad"	"Manufacturer"	4.08	29	30664	27017061.63
-- "SUP0132"	"Fuller-Schmidt"	"Pune"	"Importer"	3.82	34	49814	26975832.00
-- "SUP0093"	"Martinez, Brown and Fleming"	"Lucknow"	"Manufacturer"	3.99	28	32211	26176220.96
-- "SUP0040"	"Baker Inc"	"Kolkata"	"Distributor"	3.84	50	58902	26173364.28
-- "SUP0105"	"Lewis LLC"	"Nagpur"	"Distributor"	4.24	39	40635	26171806.48
-- "SUP0033"	"Rangel-Crawford"	"Jaipur"	"Wholesaler"	3.17	35	41877	25883652.81
-- "SUP0083"	"Downs-Lee"	"Bhopal"	"Distributor"	4.21	46	41942	25455925.35
-- "SUP0117"	"Baker Inc"	"Indore"	"Manufacturer"	4.01	40	35290	25083196.31
-- "SUP0100"	"Aguirre, Romero and Wright"	"Coimbatore"	"Manufacturer"	3.76	32	30701	24616345.80
-- "SUP0149"	"Griffin-Baker"	"Jaipur"	"Importer"	3.86	24	25934	24467954.55
-- "SUP0119"	"Atkinson-Lowe"	"Jaipur"	"Importer"	3.68	37	42612	23987719.51
-- "SUP0042"	"Knight, Benton and Vaughn"	"Chennai"	"Wholesaler"	3.91	30	24860	23800245.46
-- "SUP0052"	"Walters LLC"	"Hyderabad"	"Manufacturer"	4.12	30	37323	23360037.44
-- "SUP0030"	"Kelly-Carr"	"Chandigarh"	"Importer"	3.79	29	31064	22794627.88
-- "SUP0026"	"Duffy Group"	"Chandigarh"	"Manufacturer"	3.27	40	50515	22669366.87
-- "SUP0099"	"Hunt, Schwartz and Chavez"	"Chennai"	"Manufacturer"	3.83	39	31284	22608847.65
-- "SUP0062"	"Patel PLC"	"Bhopal"	"Manufacturer"	3.05	37	34610	22329583.01
-- "SUP0049"	"Garcia PLC"	"Pune"	"Distributor"	4.13	27	28783	22278255.05
-- "SUP0019"	"Golden-Blair"	"Lucknow"	"Manufacturer"	4.14	29	34796	22118209.02
-- "SUP0085"	"Mason-Gallagher"	"Chandigarh"	"Manufacturer"	3.90	31	38467	21959913.12
-- "SUP0146"	"Harrell-Lambert"	"Chennai"	"Importer"	3.74	29	38539	21898356.35
-- "SUP0057"	"Harris PLC"	"Kochi"	"Manufacturer"	3.28	22	23342	21544114.96
-- "SUP0032"	"Rodgers Group"	"Jaipur"	"Distributor"	4.54	37	33469	21511348.79
-- "SUP0071"	"Morgan Group"	"Bhopal"	"Manufacturer"	4.75	33	32565	21404135.23
-- "SUP0054"	"Castillo-Collins"	"Indore"	"Wholesaler"	4.13	46	43450	21213778.33
-- "SUP0070"	"Garcia Group"	"Chennai"	"Distributor"	3.41	29	27295	21045031.34
-- "SUP0147"	"George-Schwartz"	"Ahmedabad"	"Wholesaler"	3.86	39	43799	20827098.90
-- "SUP0139"	"Waller-Parker"	"Jaipur"	"Manufacturer"	3.02	32	39271	20747302.26
-- "SUP0015"	"Waters-Owens"	"Coimbatore"	"Manufacturer"	3.88	34	33281	20352973.14
-- "SUP0122"	"Marsh and Sons"	"Kochi"	"Wholesaler"	3.58	38	38948	20241571.48
-- "SUP0077"	"Foster, Morales and Arroyo"	"Jaipur"	"Distributor"	4.17	25	31285	20199491.76
-- "SUP0066"	"Johnson, Johnson and Ramirez"	"Bhopal"	"Distributor"	3.56	26	22905	19989479.26
-- "SUP0025"	"Riley-Bryant"	"Bhopal"	"Manufacturer"	3.98	34	33997	19880728.83
-- "SUP0075"	"Woods and Sons"	"Coimbatore"	"Manufacturer"	4.75	36	42751	19860334.00
-- "SUP0050"	"Herrera LLC"	"Surat"	"Importer"	3.74	29	22336	19840252.80
-- "SUP0088"	"Hurst-Bates"	"Bhopal"	"Wholesaler"	4.65	28	37782	19249736.78
-- "SUP0016"	"Ward-Wright"	"Bengaluru"	"Manufacturer"	3.27	26	29026	19010888.65
-- "SUP0094"	"Peters, Mueller and Rodriguez"	"Surat"	"Importer"	3.96	30	24000	18935657.70
-- "SUP0138"	"Douglas-Gardner"	"Hyderabad"	"Wholesaler"	3.33	31	32358	18836420.26
-- "SUP0067"	"Lee-Jacobs"	"Visakhapatnam"	"Manufacturer"	3.40	29	20266	18669020.25
-- "SUP0022"	"Fisher-Hayden"	"Coimbatore"	"Distributor"	4.08	35	36673	18581649.45
-- "SUP0121"	"Duncan, Graves and Davis"	"Coimbatore"	"Manufacturer"	3.80	41	29003	18468966.60
-- "SUP0041"	"Barnes LLC"	"Surat"	"Wholesaler"	4.42	29	33610	18289690.61
-- "SUP0048"	"Martin-Peterson"	"Hyderabad"	"Manufacturer"	5.00	30	37034	17629147.96
-- "SUP0012"	"White, Perkins and Fowler"	"Lucknow"	"Distributor"	3.91	33	21700	17210188.37
-- "SUP0095"	"Brown, Lee and Williams"	"Ahmedabad"	"Manufacturer"	3.66	34	29267	17094971.99
-- "SUP0001"	"Gould-Foster"	"Delhi"	"Distributor"	4.85	36	32731	17044594.54
-- "SUP0068"	"West-Giles"	"Ahmedabad"	"Manufacturer"	3.47	29	30395	16979117.97
-- "SUP0091"	"Franklin and Sons"	"Delhi"	"Manufacturer"	4.27	41	35910	16965050.76
-- "SUP0113"	"Spencer-Alexander"	"Bhopal"	"Manufacturer"	4.53	36	34271	16720945.49
-- "SUP0027"	"Beck, Brown and Miles"	"Hyderabad"	"Importer"	3.80	24	19808	16675291.19
-- "SUP0014"	"Brown, Harris and Becker"	"Bengaluru"	"Manufacturer"	3.87	36	35461	16669502.70
-- "SUP0120"	"Sullivan-Herrera"	"Coimbatore"	"Manufacturer"	4.87	33	38899	16643871.76
-- "SUP0039"	"Smith PLC"	"Jaipur"	"Distributor"	4.88	30	28792	16524770.66
-- "SUP0087"	"Brown Ltd"	"Lucknow"	"Manufacturer"	3.85	38	32152	16513332.74
-- "SUP0081"	"Kelley, Smith and Lloyd"	"Lucknow"	"Wholesaler"	4.33	29	31812	16434089.25
-- "SUP0038"	"Hernandez Ltd"	"Chandigarh"	"Manufacturer"	4.73	21	27772	16232763.35
-- "SUP0125"	"Franklin and Sons"	"Kochi"	"Distributor"	3.96	29	26742	16023812.75
-- "SUP0003"	"Diaz Inc"	"Visakhapatnam"	"Manufacturer"	4.02	27	29809	15386640.19
-- "SUP0129"	"Williams Ltd"	"Pune"	"Distributor"	4.48	26	16375	15326056.93
-- "SUP0104"	"Lambert Group"	"Bengaluru"	"Manufacturer"	3.28	27	30073	15208592.01
-- "SUP0008"	"Ray Group"	"Delhi"	"Manufacturer"	3.12	34	32696	15017583.62
-- "SUP0028"	"Lane, Maldonado and Griffin"	"Chennai"	"Importer"	2.86	34	36565	14637539.27
-- "SUP0114"	"Cruz PLC"	"Jaipur"	"Manufacturer"	4.28	35	42276	14284894.53
-- "SUP0065"	"Pratt, Gonzalez and Vasquez"	"Visakhapatnam"	"Manufacturer"	3.81	32	24567	13388072.53
-- "SUP0086"	"Green-Barnes"	"Coimbatore"	"Distributor"	3.70	27	25598	13349321.46
-- "SUP0005"	"Davis Group"	"Jaipur"	"Manufacturer"	3.61	36	27672	12944132.85
-- "SUP0011"	"Duncan PLC"	"Bengaluru"	"Distributor"	3.69	37	36719	12682729.70
-- "SUP0126"	"Baker Inc"	"Ahmedabad"	"Distributor"	4.39	28	25398	12681163.30
-- "SUP0043"	"Clements, Pena and Singh"	"Lucknow"	"Importer"	4.28	29	31848	12504771.20
-- "SUP0136"	"Arnold, Lopez and Wells"	"Indore"	"Importer"	3.08	36	31215	11955483.81
-- "SUP0092"	"Thomas PLC"	"Indore"	"Wholesaler"	4.34	30	36875	11743864.39
-- "SUP0063"	"Fields-Austin"	"Delhi"	"Distributor"	3.95	41	31821	9929229.81
-- "SUP0148"	"Stevens and Sons"	"Jaipur"	"Importer"	3.59	23	22023	9602534.17
-- "SUP0102"	"Orozco, Harris and West"	"Pune"	"Manufacturer"	4.19	34	25951	9336728.39
-- "SUP0133"	"Roberts PLC"	"Lucknow"	"Importer"	3.74	24	20185	9064290.60
-- "SUP0111"	"Powell, Fisher and Kelly"	"Mumbai"	"Importer"	3.86	21	15351	8327746.30
-- "SUP0084"	"Johnson and Sons"	"Kolkata"	"Distributor"	3.54	22	19242	7731020.37
-- "SUP0127"	"Smith-Gamble"	"Jaipur"	"Distributor"	4.24	30	21321	7730719.97
-- "SUP0090"	"Hernandez, Dixon and Salas"	"Chennai"	"Manufacturer"	4.33	18	13741	6745865.97

-- 4. PRODUCT CATEGORY DEMAND
-- Which product categories have the highest demand?
SELECT
    product_category,
    COUNT(DISTINCT po_id) AS total_orders,
    SUM(quantity_ordered) AS total_quantity,
    SUM(total_cost) AS total_spending,
    ROUND(AVG(quantity_ordered), 2) AS avg_quantity_per_order
FROM purchase_orders
GROUP BY product_category
ORDER BY total_quantity DESC;

-- "product_category"	"total_orders"	"total_quantity"	"total_spending"	"avg_quantity_per_order"
-- "Grocery"	1406	1538452	94208754.47	1094.20
-- "Apparel"	887	949353	308991854.74	1070.30
-- "Electronics"	720	797937	1797127739.93	1108.25
-- "Home & Kitchen"	699	721813	357574028.93	1032.64
-- "Personal Care"	595	600416	86218299.35	1009.10
-- "Furniture"	329	399363	1431823285.53	1213.87
-- "Stationery"	364	382235	17745568.13	1050.10

-- 5. PURCHASE ORDER PRIORITY ANALYSIS
-- How is purchase demand distributed across order priorities?
SELECT
    order_priority,
    COUNT(DISTINCT po_id) AS total_orders,
    SUM(quantity_ordered) AS total_quantity,
    SUM(total_cost) AS total_spending,
    ROUND(AVG(total_cost), 2) AS avg_order_value
FROM purchase_orders
GROUP BY order_priority
ORDER BY total_orders DESC;

-- "order_priority"	"total_orders"	"total_quantity"	"total_spending"	"avg_order_value"
-- "Standard"	2720	1701311	1161818767.84	427139.25
-- "Bulk"	1286	3476891	2772736652.46	2156093.82
-- "Urgent"	994	211367	159134110.78	160094.68

-- 6. OVERALL PROCUREMENT SPENDING
-- What is the overall procurement spending and average order value?
SELECT
    COUNT(DISTINCT po_id) AS total_orders,
    SUM(quantity_ordered) AS total_quantity,
    SUM(total_cost) AS total_procurement_cost,
    ROUND(AVG(total_cost), 2) AS avg_order_value,
    ROUND(
        SUM(total_cost) / NULLIF(SUM(quantity_ordered), 0),
        2
    ) AS avg_cost_per_unit
FROM purchase_orders;

-- "total_orders"	"total_quantity"	"total_procurement_cost"	"avg_order_value"	"avg_cost_per_unit"
-- 5000	5389569	4093689531.08	818737.91	759.56

-- 7. SUPPLIER DEPENDENCY ANALYSIS
-- What percentage of total procurement spending comes from each supplier?
WITH supplier_spending AS (
    SELECT
        s.supplier_id,
        s.supplier_name,
        COUNT(DISTINCT p.po_id) AS total_orders,
        SUM(p.total_cost) AS supplier_spending
    FROM purchase_orders AS p
    JOIN suppliers AS s
        ON p.supplier_id = s.supplier_id
    GROUP BY
        s.supplier_id,
        s.supplier_name
)
SELECT
    supplier_id,
    supplier_name,
    total_orders,
    supplier_spending,
    ROUND(
        supplier_spending * 100.0 /
        NULLIF(SUM(supplier_spending) OVER (), 0),
        2
    ) AS spending_contribution_percentage
FROM supplier_spending
ORDER BY supplier_spending DESC;

-- "supplier_id"	"supplier_name"	"total_orders"	"supplier_spending"	"spending_contribution_percentage"
-- "SUP0072"	"Galloway, Bishop and Smith"	38	66570940.84	1.63
-- "SUP0101"	"Mcdowell, Dunlap and Green"	42	62208977.48	1.52
-- "SUP0007"	"Mccoy PLC"	40	62123710.28	1.52
-- "SUP0140"	"Haas LLC"	45	54959992.34	1.34
-- "SUP0131"	"Williams-Harris"	37	53085619.53	1.30
-- "SUP0106"	"Prince and Sons"	42	50443338.90	1.23
-- "SUP0115"	"Phillips, Yu and Rodriguez"	36	50237247.13	1.23
-- "SUP0055"	"Garcia LLC"	32	49453909.34	1.21
-- "SUP0098"	"Nguyen-Mcpherson"	34	47726260.21	1.17
-- "SUP0076"	"Mccormick-Cook"	36	47588975.69	1.16
-- "SUP0013"	"Davis-Joseph"	32	45995197.42	1.12
-- "SUP0029"	"Cruz, Barnett and Johnson"	35	44597821.56	1.09
-- "SUP0118"	"Nelson and Sons"	37	44583156.49	1.09
-- "SUP0002"	"Jones PLC"	37	43945178.89	1.07
-- "SUP0109"	"Cisneros, Sanders and Freeman"	41	43722868.62	1.07
-- "SUP0078"	"Moore, Kaiser and Johnson"	39	42441936.74	1.04
-- "SUP0143"	"Hood Inc"	33	41767851.78	1.02
-- "SUP0124"	"Walters LLC"	46	41387097.27	1.01
-- "SUP0006"	"Serrano Inc"	31	41386927.39	1.01
-- "SUP0080"	"Baird, Sandoval and Bell"	36	41052128.72	1.00
-- "SUP0056"	"Baker, Poole and Martin"	32	40965754.21	1.00
-- "SUP0135"	"Johnson-Smith"	32	40405098.06	0.99
-- "SUP0130"	"Hurley and Sons"	30	39842400.24	0.97
-- "SUP0023"	"Duran PLC"	37	39725016.02	0.97
-- "SUP0035"	"Ware-Fuentes"	46	38492394.03	0.94
-- "SUP0037"	"Rosario-Hernandez"	29	38377782.43	0.94
-- "SUP0034"	"Cole PLC"	34	38218240.26	0.93
-- "SUP0142"	"Fields, Sullivan and Bailey"	31	38084641.58	0.93
-- "SUP0060"	"Boyer, Horton and Green"	35	37672163.85	0.92
-- "SUP0017"	"Hale and Sons"	41	37390388.90	0.91
-- "SUP0134"	"Thompson, Reed and Smith"	35	37200058.60	0.91
-- "SUP0020"	"Lynch-Jones"	46	36982696.55	0.90
-- "SUP0047"	"Lee and Sons"	48	36647840.17	0.90
-- "SUP0021"	"Barnes, Sherman and Hernandez"	33	36620861.78	0.89
-- "SUP0145"	"Martin-Miller"	33	36560572.66	0.89
-- "SUP0073"	"Cooper, Day and Davenport"	44	36324730.09	0.89
-- "SUP0018"	"Andrews PLC"	38	35614196.60	0.87
-- "SUP0061"	"Odonnell-Kelly"	40	35435518.76	0.87
-- "SUP0044"	"Lam-Deleon"	31	35107026.78	0.86
-- "SUP0128"	"Mcintosh-Adams"	30	35084491.79	0.86
-- "SUP0045"	"Yates, Long and Ross"	30	34945561.34	0.85
-- "SUP0069"	"Friedman-Diaz"	34	34773900.65	0.85
-- "SUP0137"	"Rodriguez-Fuentes"	31	33820127.70	0.83
-- "SUP0036"	"Ramirez, Perry and Howard"	26	33756644.78	0.82
-- "SUP0107"	"Schneider, Diaz and King"	38	33232674.46	0.81
-- "SUP0096"	"Romero PLC"	31	32744519.49	0.80
-- "SUP0079"	"Stein, Drake and Thomas"	35	32353447.93	0.79
-- "SUP0009"	"Cherry Inc"	35	31683186.58	0.77
-- "SUP0141"	"Collier Ltd"	37	31390142.15	0.77
-- "SUP0123"	"Woodard-Adams"	27	31000412.64	0.76
-- "SUP0097"	"Wolf Inc"	36	30964782.93	0.76
-- "SUP0064"	"Shaffer Group"	24	30950282.59	0.76
-- "SUP0112"	"Bowen Inc"	37	30758807.44	0.75
-- "SUP0144"	"Garrett LLC"	37	30729777.65	0.75
-- "SUP0024"	"Peterson-Bell"	33	30480538.27	0.74
-- "SUP0031"	"Brown-Tate"	27	30304206.34	0.74
-- "SUP0103"	"Martinez-Ramos"	40	29704557.84	0.73
-- "SUP0010"	"Garrison, Roberts and Thomas"	31	29586427.61	0.72
-- "SUP0089"	"Fisher, Hardin and Shaw"	30	29361405.53	0.72
-- "SUP0059"	"Chang LLC"	28	29343137.10	0.72
-- "SUP0116"	"Bonilla Inc"	32	28614663.13	0.70
-- "SUP0046"	"Olson Group"	25	28350187.36	0.69
-- "SUP0150"	"Kaufman-Payne"	34	27979754.26	0.68
-- "SUP0082"	"Santos, Rose and Peck"	37	27919006.54	0.68
-- "SUP0074"	"Browning Ltd"	41	27873699.17	0.68
-- "SUP0051"	"Johnson, Sawyer and Mendez"	27	27794716.86	0.68
-- "SUP0110"	"Wall, Martin and Reynolds"	32	27654789.77	0.68
-- "SUP0004"	"Lewis, Miller and Barnes"	36	27615363.63	0.67
-- "SUP0058"	"Thomas-Daniels"	33	27282822.37	0.67
-- "SUP0053"	"Diaz, Martinez and Sweeney"	28	27222351.23	0.66
-- "SUP0108"	"Ponce and Sons"	29	27017061.63	0.66
-- "SUP0132"	"Fuller-Schmidt"	34	26975832.00	0.66
-- "SUP0093"	"Martinez, Brown and Fleming"	28	26176220.96	0.64
-- "SUP0040"	"Baker Inc"	50	26173364.28	0.64
-- "SUP0105"	"Lewis LLC"	39	26171806.48	0.64
-- "SUP0033"	"Rangel-Crawford"	35	25883652.81	0.63
-- "SUP0083"	"Downs-Lee"	46	25455925.35	0.62
-- "SUP0117"	"Baker Inc"	40	25083196.31	0.61
-- "SUP0100"	"Aguirre, Romero and Wright"	32	24616345.80	0.60
-- "SUP0149"	"Griffin-Baker"	24	24467954.55	0.60
-- "SUP0119"	"Atkinson-Lowe"	37	23987719.51	0.59
-- "SUP0042"	"Knight, Benton and Vaughn"	30	23800245.46	0.58
-- "SUP0052"	"Walters LLC"	30	23360037.44	0.57
-- "SUP0030"	"Kelly-Carr"	29	22794627.88	0.56
-- "SUP0026"	"Duffy Group"	40	22669366.87	0.55
-- "SUP0099"	"Hunt, Schwartz and Chavez"	39	22608847.65	0.55
-- "SUP0062"	"Patel PLC"	37	22329583.01	0.55
-- "SUP0049"	"Garcia PLC"	27	22278255.05	0.54
-- "SUP0019"	"Golden-Blair"	29	22118209.02	0.54
-- "SUP0085"	"Mason-Gallagher"	31	21959913.12	0.54
-- "SUP0146"	"Harrell-Lambert"	29	21898356.35	0.53
-- "SUP0057"	"Harris PLC"	22	21544114.96	0.53
-- "SUP0032"	"Rodgers Group"	37	21511348.79	0.53
-- "SUP0071"	"Morgan Group"	33	21404135.23	0.52
-- "SUP0054"	"Castillo-Collins"	46	21213778.33	0.52
-- "SUP0070"	"Garcia Group"	29	21045031.34	0.51
-- "SUP0147"	"George-Schwartz"	39	20827098.90	0.51
-- "SUP0139"	"Waller-Parker"	32	20747302.26	0.51
-- "SUP0015"	"Waters-Owens"	34	20352973.14	0.50
-- "SUP0122"	"Marsh and Sons"	38	20241571.48	0.49
-- "SUP0077"	"Foster, Morales and Arroyo"	25	20199491.76	0.49
-- "SUP0066"	"Johnson, Johnson and Ramirez"	26	19989479.26	0.49
-- "SUP0025"	"Riley-Bryant"	34	19880728.83	0.49
-- "SUP0075"	"Woods and Sons"	36	19860334.00	0.49
-- "SUP0050"	"Herrera LLC"	29	19840252.80	0.48
-- "SUP0088"	"Hurst-Bates"	28	19249736.78	0.47
-- "SUP0016"	"Ward-Wright"	26	19010888.65	0.46
-- "SUP0094"	"Peters, Mueller and Rodriguez"	30	18935657.70	0.46
-- "SUP0138"	"Douglas-Gardner"	31	18836420.26	0.46
-- "SUP0067"	"Lee-Jacobs"	29	18669020.25	0.46
-- "SUP0022"	"Fisher-Hayden"	35	18581649.45	0.45
-- "SUP0121"	"Duncan, Graves and Davis"	41	18468966.60	0.45
-- "SUP0041"	"Barnes LLC"	29	18289690.61	0.45
-- "SUP0048"	"Martin-Peterson"	30	17629147.96	0.43
-- "SUP0012"	"White, Perkins and Fowler"	33	17210188.37	0.42
-- "SUP0095"	"Brown, Lee and Williams"	34	17094971.99	0.42
-- "SUP0001"	"Gould-Foster"	36	17044594.54	0.42
-- "SUP0068"	"West-Giles"	29	16979117.97	0.41
-- "SUP0091"	"Franklin and Sons"	41	16965050.76	0.41
-- "SUP0113"	"Spencer-Alexander"	36	16720945.49	0.41
-- "SUP0027"	"Beck, Brown and Miles"	24	16675291.19	0.41
-- "SUP0014"	"Brown, Harris and Becker"	36	16669502.70	0.41
-- "SUP0120"	"Sullivan-Herrera"	33	16643871.76	0.41
-- "SUP0039"	"Smith PLC"	30	16524770.66	0.40
-- "SUP0087"	"Brown Ltd"	38	16513332.74	0.40
-- "SUP0081"	"Kelley, Smith and Lloyd"	29	16434089.25	0.40
-- "SUP0038"	"Hernandez Ltd"	21	16232763.35	0.40
-- "SUP0125"	"Franklin and Sons"	29	16023812.75	0.39
-- "SUP0003"	"Diaz Inc"	27	15386640.19	0.38
-- "SUP0129"	"Williams Ltd"	26	15326056.93	0.37
-- "SUP0104"	"Lambert Group"	27	15208592.01	0.37
-- "SUP0008"	"Ray Group"	34	15017583.62	0.37
-- "SUP0028"	"Lane, Maldonado and Griffin"	34	14637539.27	0.36
-- "SUP0114"	"Cruz PLC"	35	14284894.53	0.35
-- "SUP0065"	"Pratt, Gonzalez and Vasquez"	32	13388072.53	0.33
-- "SUP0086"	"Green-Barnes"	27	13349321.46	0.33
-- "SUP0005"	"Davis Group"	36	12944132.85	0.32
-- "SUP0011"	"Duncan PLC"	37	12682729.70	0.31
-- "SUP0126"	"Baker Inc"	28	12681163.30	0.31
-- "SUP0043"	"Clements, Pena and Singh"	29	12504771.20	0.31
-- "SUP0136"	"Arnold, Lopez and Wells"	36	11955483.81	0.29
-- "SUP0092"	"Thomas PLC"	30	11743864.39	0.29
-- "SUP0063"	"Fields-Austin"	41	9929229.81	0.24
-- "SUP0148"	"Stevens and Sons"	23	9602534.17	0.23
-- "SUP0102"	"Orozco, Harris and West"	34	9336728.39	0.23
-- "SUP0133"	"Roberts PLC"	24	9064290.60	0.22
-- "SUP0111"	"Powell, Fisher and Kelly"	21	8327746.30	0.20
-- "SUP0084"	"Johnson and Sons"	22	7731020.37	0.19
-- "SUP0127"	"Smith-Gamble"	30	7730719.97	0.19
-- "SUP0090"	"Hernandez, Dixon and Salas"	18	6745865.97	0.16