-- London Properties ETL
-- Schema + analytical queries
-- Note: table names here are lowercase (areas, properties).
-- In the local pgAdmin database the areas table was created as "Areas"
-- (capital A, must be quoted) and the Python script loaded areas_new /
-- properties_new, so adjust the names if you run this file there.

-- ============================================================
-- Schema
-- ============================================================

CREATE TABLE areas (
    area_id        INTEGER PRIMARY KEY,
    area_name      TEXT NOT NULL,
    average_price  NUMERIC,
    property_count INTEGER,
    total_value    NUMERIC
);

CREATE TABLE properties (
    property_id     INTEGER PRIMARY KEY,
    area_id         INTEGER REFERENCES areas (area_id),
    address         TEXT,
    bedrooms        INTEGER,
    bathrooms       INTEGER,
    square_meters   INTEGER,
    building_age    INTEGER,
    garden          BOOLEAN,
    garage          BOOLEAN,
    floors          INTEGER,
    property_type   TEXT,
    heating_type    TEXT,
    balcony         TEXT,
    interior_style  TEXT,
    view            TEXT,
    materials       TEXT,
    building_status TEXT,
    price_gbp       NUMERIC
);

-- ============================================================
-- Query 1: overall summary
-- One row: total properties, average / min / max price.
-- Expected: 1000 properties, avg 1,840,807.278 GBP,
--           min 386,666 GBP, max 4,980,000 GBP.
-- ============================================================

SELECT
    COUNT(p.property_id) AS total_properties,
    AVG(p.price_gbp)     AS avg_price,
    MIN(p.price_gbp)     AS min_price,
    MAX(p.price_gbp)     AS max_price
FROM properties AS p;

-- ============================================================
-- Query 2: price summary per area
-- Expected: 10 rows, Chelsea first (94 properties,
--           avg 2,452,893.53 GBP), Greenwich last
--           (97 properties, avg 1,269,408.81 GBP).
-- ============================================================

SELECT
    a.area_name,
    COUNT(p.property_id) AS property_count,
    AVG(p.price_gbp)     AS avg_price,
    MIN(p.price_gbp)     AS min_price,
    MAX(p.price_gbp)     AS max_price
FROM areas AS a
JOIN properties AS p
    ON p.area_id = a.area_id
GROUP BY a.area_name
ORDER BY avg_price DESC;

-- ============================================================
-- Query 3: average price per square meter per area
-- Expected: Chelsea highest at 16,723.40 GBP/m2,
--           Greenwich lowest at 8,295.53 GBP/m2.
-- ============================================================

SELECT
    a.area_name,
    AVG(p.price_gbp / p.square_meters) AS avg_price_per_m2
FROM areas AS a
JOIN properties AS p
    ON p.area_id = a.area_id
GROUP BY a.area_name
ORDER BY avg_price_per_m2 DESC;

-- ============================================================
-- Query 4a: average price by garden
-- Expected: Yes = 512 properties, avg 1,833,433.28 GBP
--           No  = 488 properties, avg 1,848,543.93 GBP
-- ============================================================

SELECT
    p.garden,
    COUNT(p.property_id) AS property_count,
    AVG(p.price_gbp)     AS avg_price
FROM properties AS p
GROUP BY p.garden
ORDER BY p.garden DESC;

-- ============================================================
-- Query 4b: average price by garage
-- Expected: Yes = 501 properties, avg 1,881,849.19 GBP
--           No  = 499 properties, avg 1,799,600.87 GBP
-- ============================================================

SELECT
    p.garage,
    COUNT(p.property_id) AS property_count,
    AVG(p.price_gbp)     AS avg_price
FROM properties AS p
GROUP BY p.garage
ORDER BY p.garage DESC;

-- ============================================================
-- Query 5: most expensive property in each area
-- ROW_NUMBER ranks properties inside each area; the outer
-- query keeps rank 1 only.
-- Expected: 10 rows, top row 77 Oxford Street, Chelsea,
--           4,980,000 GBP.
-- ============================================================

SELECT area_name, address, price_gbp
FROM (
    SELECT
        a.area_name,
        p.address,
        p.price_gbp,
        ROW_NUMBER() OVER (
            PARTITION BY a.area_name
            ORDER BY p.price_gbp DESC
        ) AS rn
    FROM areas AS a
    JOIN properties AS p
        ON p.area_id = a.area_id
) AS ranked
WHERE rn = 1
ORDER BY price_gbp DESC;
