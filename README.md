# Road Accident Data Warehouse – SQL Analytics

A collection of T-SQL queries that analyse road accidents stored in a **star-schema data warehouse** on Microsoft SQL Server. The goal is to find out *when, where and why* serious accidents happen and who is involved.

## Data model

| Table | Type | What it holds |
|---|---|---|
| `FactAccident` | Fact | One row per accident: casualties, vehicles involved, speed at impact, alcohol level, people involved |
| `DimDriver` | Dimension | Age band, sex, education level, driving experience |
| `DimDate` | Dimension | Day of week, time of day |
| `DimArea` | Dimension | Area where the accident occurred |
| `DimRoad` | Dimension | Road surface type and conditions |
| `DimEnvironment` | Dimension | Light and weather conditions |
| `DimCause` | Dimension | Cause of the accident |
| `DimSeverity` | Dimension | Fatal, serious or slight injury |

Each dimension is linked to the fact table through a surrogate key (e.g. `DriverSK`, `AreaSK`).

## What the queries cover

- **Basics:** top 10 accidents by casualties, `INNER JOIN` and `CROSS JOIN` examples, filtering fatal night-time accidents.
- **Aggregations:** accidents and casualties by road surface condition; average and standard deviation of speed at impact per driver age band.
- **Window functions:** `DENSE_RANK` of speed by education level, median casualties per severity (`PERCENTILE_CONT`), moving averages (accidents per area by weekday, casualties by severity and vehicles involved).
- **Multi-level summaries:** `ROLLUP` (day of week → time of day) and `CUBE` (area × severity) with `GROUPING_ID`.
- **Pivoting:** accident counts per area, with one column per severity (`PIVOT`).
- **Reporting layer:** the view `vw_AccidentFullProfile` joins the fact table with all dimensions, and `AccidentFullProfile_Materialized` stores the result as a table.

## How to run

1. Create the warehouse database and load the fact and dimension tables.
2. Open `KT1.sql` in SQL Server Management Studio (or Azure Data Studio).
3. Run the statements one by one, in order. The view must be created before the last `SELECT ... INTO`.

## Technologies

Microsoft SQL Server · T-SQL · Dimensional modelling (star schema)
