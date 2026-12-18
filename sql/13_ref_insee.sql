----------------- IMPORT DATA -----------------
-----------------------------------------------

CREATE OR REPLACE TABLE insee AS
SELECT * FROM read_csv('data/raw/DS_RP_LOGEMENT_PRINC_2023_data.csv', all_varchar = true);
-- all_varchar: every column is read as text; we cast OBS_VALUE to DOUBLE later
DESCRIBE 
SELECT * 
from INSEE;

----------------- CHECKS

-- There is exactly one row per GEO * OCS  
SELECT GEO, OCS, COUNT(*) AS n 
FROM insee 
WHERE TIME_PERIOD='2023' AND GEO LIKE '751__'
    AND GEO_OBJECT = 'ARM'
    AND RP_MEASURE='DWELLINGS'
    AND L_STAY='_T'
    AND TDW='_T'
    AND CARS='_T'
    AND CARPARK='_T'
    AND NOR='_T'
    AND TSH='_T'
    AND BUILD_END='_T'
    AND NRG_SRC='_T'
GROUP BY GEO, OCS
HAVING COUNT(*)>1; -- 0

----------------- SAVE PIVOT -----------------
----------------------------------------------

COPY(
WITH 
insee_short AS (
    SELECT TIME_PERIOD AS year, GEO AS insee_code, RP_MEASURE AS dwellings, OCS,
        CAST(OBS_VALUE AS DOUBLE) AS OBS_VALUE_CAST 
    FROM insee 
    WHERE TIME_PERIOD='2023' AND GEO LIKE '751__' AND GEO_OBJECT = 'ARM'
        AND RP_MEASURE='DWELLINGS'
        AND L_STAY='_T'
        AND TDW='_T'
        AND CARS='_T'
        AND CARPARK='_T'
        AND NOR='_T'
        AND TSH='_T'
        AND BUILD_END='_T'
        AND NRG_SRC='_T'
),
pivot_table AS (
    PIVOT insee_short
    ON OCS
    USING SUM(OBS_VALUE_CAST)
    GROUP BY year, insee_code, dwellings
)
SELECT 
    insee_code, 
    _T AS dwellings_total,
    DW_MAIN AS main_res,
    DW_SEC_DW_OCC AS second_occasional,
    DW_VAC AS vacant
FROM pivot_table
)
TO 'data/ref/insee_logement_2023_paris.csv' (HEADER);

----------------- ASSERT -----------------
------------------------------------------

-- Assert 1: For every row, abs(dwellings_total − (main_res + second_occasional + vacant)) < 1.
WITH 
insee_short AS (
    SELECT TIME_PERIOD, GEO, OCS, RP_MEASURE,
        CAST(OBS_VALUE AS DOUBLE) AS OBS_VALUE_CAST 
    FROM insee 
    WHERE TIME_PERIOD='2023' AND GEO LIKE '751__'
        AND RP_MEASURE='DWELLINGS'
        AND L_STAY='_T'
        AND TDW='_T'
        AND CARS='_T'
        AND CARPARK='_T'
        AND NOR='_T'
        AND TSH='_T'
        AND BUILD_END='_T'
        AND NRG_SRC='_T'
),
table_final AS (
    PIVOT insee_short
    ON OCS
    USING SUM(OBS_VALUE_CAST)
    GROUP BY TIME_PERIOD, GEO, RP_MEASURE
),
table_final_check AS (
    SELECT 
        ABS(_T - (DW_MAIN+DW_SEC_DW_OCC+DW_VAC)) AS to_check 
    FROM table_final 
)
SELECT SUM(to_check)
FROM table_final_check; -- very close to 0

-- Assert 2: The sum over the 20 arrondissements vs the Paris commune row
WITH 
insee_short AS (
    SELECT TIME_PERIOD, GEO, GEO_OBJECT, OCS, RP_MEASURE,
        CAST(OBS_VALUE AS DOUBLE) AS OBS_VALUE_CAST 
    FROM insee 
    WHERE TIME_PERIOD='2023' AND GEO LIKE '751__' AND GEO_OBJECT='ARM'
        AND RP_MEASURE='DWELLINGS'
        AND L_STAY='_T'
        AND TDW='_T'
        AND CARS='_T'
        AND CARPARK='_T'
        AND NOR='_T'
        AND TSH='_T'
        AND BUILD_END='_T'
        AND NRG_SRC='_T'
),
table_final AS (
    PIVOT insee_short
    ON OCS
    USING SUM(OBS_VALUE_CAST)
    GROUP BY TIME_PERIOD, GEO, RP_MEASURE
)
SELECT 
     SUM(_T) AS total_20_arrondissements
FROM table_final 
GROUP BY ALL; -- 1402023.98413

SELECT TIME_PERIOD, GEO, GEO_OBJECT, OCS, RP_MEASURE, FREQ, OBS_STATUS,
    CAST(OBS_VALUE AS DOUBLE) AS OBS_VALUE_CAST 
FROM insee 
WHERE TIME_PERIOD='2023' AND GEO = '75056' AND GEO_OBJECT='COM'
    AND RP_MEASURE='DWELLINGS'
    AND L_STAY='_T'
    AND TDW='_T'
    AND CARS='_T'
    AND CARPARK='_T'
    AND NOR='_T'
    AND TSH='_T'
    AND BUILD_END='_T'
    AND NRG_SRC='_T';
 -- 1402023.98413 but only on the second OCS="_T"