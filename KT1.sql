
SELECT TOP 10 *
FROM FactAccident fa
ORDER BY fa.Number_of_casualties DESC;

SELECT fa.Alcohol_level, dr.Age_band_of_driver, dr.Sex_of_driver, dr.Education_level, dr.Driving_experience
FROM FactAccident fa
INNER JOIN DimDriver dr ON fa.DriverSK = dr.DriverSK
ORDER BY fa.alcohol_level DESC;

SELECT da.Area_accident_occured, dc.Cause_of_accident
FROM DimArea da
CROSS JOIN DimCause dc;

SELECT fa.AccidentSK, ds.Accident_severity, dd.Time_of_day
FROM FactAccident fa
INNER JOIN DimSeverity ds ON fa.SeveritySK = ds.SeveritySK
INNER JOIN DimDate dd ON fa.DateSK = dd.DateSK
WHERE ds.Accident_severity = 'Fatal injury' AND dd.Time_of_day = 'Night';

SELECT dr.Road_surface_conditions, COUNT(fa.AccidentSK) AS [Total accidents], SUM(fa.Number_of_casualties) AS [Total Casualties]   
FROM FactAccident fa
INNER JOIN DimRoad dr ON fa.RoadSK = dr.RoadSK
GROUP BY dr.Road_surface_conditions;

SELECT dd.Age_band_of_driver, ROUND(AVG(fa.speed_at_impact), 2) AS [Average speed at impact], 
ROUND(STDEV(fa.speed_at_impact), 2) AS [Standard deviation of speed at impact]
FROM FactAccident fa
INNER JOIN DimDriver dd ON FA.DriverSK = dd.DriverSK
GROUP BY dd.Age_band_of_driver;

SELECT dd.Education_level, fa.speed_at_impact, DENSE_RANK() OVER (PARTITION BY dd.Education_level ORDER BY fa.speed_at_impact DESC) AS [Rank for speed at impact]
FROM FactAccident fa
INNER JOIN DimDriver dd ON fa.DriverSK = dd.DriverSK;

SELECT ds.Accident_severity, PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY fa.Number_of_casualties) OVER (PARTITION BY ds.Accident_severity) AS [Median Casualties]
FROM FactAccident fa
INNER JOIN DimSeverity ds ON fa.SeveritySK = ds.SeveritySK;

SELECT dd.Time_of_day, dd.Day_of_week, COUNT(fa.AccidentSK) AS [Total Accidents], SUM(fa.Number_of_casualties) AS [Total Casualties], 
GROUPING_ID(dd.Day_of_week, dd.Time_of_day) AS [Index of aggregated values]
FROM FactAccident fa
INNER JOIN DimDate dd ON FA.DateSK = dd.DateSK
GROUP BY ROLLUP(dd.Day_of_week, dd.Time_of_day);

SELECT da.Area_accident_occured, ds.Accident_severity, COUNT(fa.AccidentSK) AS [Total Accidents], SUM(fa.Number_of_casualties) AS [Total Casualties], 
GROUPING_ID(da.Area_accident_occured, ds.Accident_severity) AS [Index of aggregated value]
FROM FactAccident fa
INNER JOIN DimArea da ON fa.AreaSK = da.AreaSK
INNER JOIN DimSeverity ds ON fa.SeveritySK = ds.SeveritySK
GROUP BY CUBE(da.Area_accident_occured, ds.Accident_severity);

WITH AreaAccidents AS (
    SELECT da.Area_accident_occured, dd.Day_of_week, COUNT(fa.AccidentSK) AS [Total Accidents]
    FROM FactAccident fa
    INNER JOIN DimArea da ON fa.AreaSK = da.AreaSK
    INNER JOIN DimDate dd ON fa.DateSK = dd.DateSK
    GROUP BY da.Area_accident_occured, dd.Day_of_week
),
DayOrdered AS (
    SELECT aa.Area_accident_occured, aa.Day_of_week, aa.[Total Accidents],
        CASE aa.Day_of_week
            WHEN 'Monday'    THEN 1
            WHEN 'Tuesday'   THEN 2
            WHEN 'Wednesday' THEN 3
            WHEN 'Thursday'  THEN 4
            WHEN 'Friday'    THEN 5
            WHEN 'Saturday'  THEN 6
            WHEN 'Sunday'    THEN 7
        END AS Day_order
    FROM AreaAccidents aa
)
SELECT do.Area_accident_occured, do.Day_of_week, do.[Total Accidents],
    AVG(CAST(do.[Total Accidents] AS FLOAT)) OVER (
        PARTITION BY do.Area_accident_occured
        ORDER BY do.Day_order
        ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING
    ) AS [Moving Average of accidents by day]
FROM DayOrdered do
ORDER BY do.Area_accident_occured, do.Day_order;

SELECT ds.Accident_severity, fa.Number_of_vehicles_involved, fa.Number_of_casualties, AVG(CAST(fa.Number_of_casualties AS FLOAT)) 
OVER (PARTITION BY ds.Accident_severity ORDER BY fa.Number_of_vehicles_involved ROWS BETWEEN 2 PRECEDING AND 2 FOLLOWING)
AS [Moving average of casualties by severity and vehicles involved]
FROM FactAccident fa
INNER JOIN DimSeverity ds ON fa.SeveritySK = ds.SeveritySK
ORDER BY ds.Accident_severity, fa.Number_of_vehicles_involved;

SELECT da.Area_accident_occured, ds.Accident_severity, COUNT(fa.AccidentSK) AS [Total accidents]
FROM FactAccident fa
JOIN DimArea da ON fa.AreaSK = da.AreaSK
JOIN DimSeverity ds ON fa.SeveritySK = ds.SeveritySK
GROUP BY da.Area_accident_occured, ds.Accident_severity
ORDER BY da.Area_accident_occured, ds.Accident_severity;

SELECT
    Area_accident_occured,
    [Fatal injury],
    [Serious injury],
    [Slight injury]
FROM (
    SELECT da.Area_accident_occured, ds.Accident_severity, fa.AccidentSK
    FROM FactAccident fa
    JOIN DimArea da ON fa.AreaSK = da.AreaSK
    JOIN DimSeverity ds ON fa.SeveritySK = ds.SeveritySK
) AS Source
PIVOT (
    COUNT(AccidentSK)
    FOR Accident_severity IN ([Fatal injury], [Serious injury], [Slight injury])
) AS PivotTable
ORDER BY Area_accident_occured;

CREATE OR ALTER VIEW vw_AccidentFullProfile AS
SELECT fa.AccidentSK, dd.Time_of_day, dd.Day_of_week, dr.Age_band_of_driver, dr.Sex_of_driver, dr.Education_level, dr.Driving_experience, r.Road_surface_type,
r.Road_surface_conditions, da.Area_accident_occured, en.Light_conditions, en.Weather_conditions, dc.Cause_of_accident, ds.Accident_severity, 
fa.Number_of_vehicles_involved, fa.Number_of_casualties, fa.Age_band_of_casualty, fa.speed_at_impact, fa.alcohol_level, fa.total_number_of_involved_people
FROM FactAccident fa
JOIN DimDate dd ON fa.DateSK = dd.DateSK
JOIN DimDriver dr ON fa.DriverSK = dr.DriverSK
JOIN DimRoad r ON fa.RoadSK = r.RoadSK
JOIN DimArea da ON fa.AreaSK = da.AreaSK
JOIN DimEnvironment en ON fa.EnvironmentSK = en.EnvironmentSK
JOIN DimCause dc ON fa.CauseSK = dc.CauseSK
JOIN DimSeverity ds ON fa.SeveritySK = ds.SeveritySK;

SELECT *
INTO AccidentFullProfile_Materialized
FROM vw_AccidentFullProfile;
