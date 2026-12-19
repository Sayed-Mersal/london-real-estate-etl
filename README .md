# London Real Estate ETL

An end-to-end ETL and analysis project built with Python, pandas, PostgreSQL, SQL, and matplotlib. It takes a raw CSV of 1,000 London properties, cleans and models it into two related tables, loads it into PostgreSQL, and answers pricing questions with SQL and charts.

## Data

- 1,000 properties across 10 London areas: Camden, Chelsea, Greenwich, Islington, Kensington, Marylebone, Notting Hill, Shoreditch, Soho, and Westminster.
- 17 raw columns covering address, area, rooms, size, building features, and price in GBP.
- Price range: £386,666 to £4,980,000. Overall average price: £1,840,807.28.

## What the ETL does

1. **Extract** — reads `London_properties.csv` with pandas.
2. **Transform** — cleans column names to lowercase snake_case, renames `price_(£)` to `price_gbp` and `neighborhood` to `area_name`, converts price to float, and converts garden/garage from Yes/No to boolean.
3. **Model** — builds an `areas` table (10 rows: area_id, area_name, average_price, property_count, total_value) and a `properties` table (1,000 rows), linking each property to its area through `area_id` instead of repeating the area name.
4. **Load** — writes both tables to PostgreSQL with SQLAlchemy and psycopg2 as `areas_new` and `properties_new`, so rerunning the script never overwrites the manually built `areas` and `properties` tables, then verifies the row counts (10 areas, 1,000 properties).

The database password is entered at runtime and is never stored in the code.

## SQL analysis

`london-properties.sql` contains the table schema and five analytical queries:

1. Overall property count, average, minimum, and maximum price.
2. Count, average, minimum, and maximum price per area.
3. Average price per square meter per area.
4. Average price split by garden, and separately by garage.
5. Most expensive property in each area, using `ROW_NUMBER()` with `PARTITION BY`.

## Key findings

- Chelsea is the most expensive area: average price £2,452,893.53 and £16,723.40 per m².
- Greenwich is the cheapest: average price £1,269,408.81 and £8,295.53 per m².
- Properties with a garage average £1,881,849.19, versus £1,799,600.87 without one.
- A garden does not raise the average in this data: £1,833,433.28 with a garden versus £1,848,543.93 without.
- The most expensive property overall is 77 Oxford Street, Chelsea, at £4,980,000.

## Charts

![Average property price by area](avg-price-by-area.png)

![Average property price per square meter by area](avg-price-per-m2.png)

## Files

- `ETL.py` — the reproducible ETL script: CSV to cleaned tables to PostgreSQL.
- `charts.py` — builds the two charts above with matplotlib.
- `london-properties.sql` — schema and the five analytical queries, with expected results.
- `London_properties.csv` — the source data.

## Tools

Python, pandas, SQLAlchemy, psycopg2, PostgreSQL, pgAdmin, matplotlib.
