# Road Accident Data Warehouse – SQL & Power BI Analytics

A collection of SQL queries and Power BI visualisations that analyse road accidents stored in a **star-schema data warehouse** on Microsoft SQL Server. The goal is to find out *when, where and why* serious accidents happen and who is involved.

## Data source

The warehouse is built from the Kaggle dataset [Road Traffic Accidents](https://www.kaggle.com/datasets/saurabhshahane/road-traffic-accidents?select=RTA+Dataset.csv) (`RTA Dataset.csv`), which contains road traffic accident records from Addis Ababa, Ethiopia.

Three columns of the fact table (`speed_at_impact`, `alcohol_level` and `total_number_of_involved_people`) are **not part of the original dataset**. They were generated with the help of artificial intelligence in order to complete the analysis, so results based on them are illustrative and should not be treated as real-world measurements.

## Data model

<img width="941" height="780" alt="star_schema" src="https://github.com/user-attachments/assets/237452f9-c2f9-4e91-be29-dc22f4601b03" />

| Table            | Type      | What it holds                                                                                        | Columns                                                                                                                                                                                                          |
| ---------------- | --------- | ---------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `FactAccident`   | Fact      | One row per accident: casualties, vehicles involved, speed at impact, alcohol level, people involved | `AccidentSK`, `DateSK`, `DriverSK`, `RoadSK`, `AreaSK`, `EnvironmentSK`, `CauseSK`, `SeveritySK`, `Number_of_vehicles_involved`, `Number_of_casualties`, `Age_band_of_casualty`, `speed_at_impact`, `alcohol_level`, `total_number_of_involved_people` |
| `DimDriver`      | Dimension | Age band, sex, education level, driving experience                                                   | `DriverSK`, `Age_band_of_driver`, `Sex_of_driver`, `Education_level`, `Driving_experience`                                                                                                                       |
| `DimDate`        | Dimension | Day of week, time of day                                                                             | `DateSK`, `Time_of_day`, `Day_of_week`                                                                                                                                                                           |
| `DimArea`        | Dimension | Area where the accident occurred                                                                     | `AreaSK`, `Area_accident_occured`                                                                                                                                                                                |
| `DimRoad`        | Dimension | Road surface type and conditions                                                                     | `RoadSK`, `Road_surface_type`, `Road_surface_conditions`                                                                                                                                                         |
| `DimEnvironment` | Dimension | Light and weather conditions                                                                         | `EnvironmentSK`, `Light_conditions`, `Weather_conditions`                                                                                                                                                        |
| `DimCause`       | Dimension | Cause of the accident                                                                                | `CauseSK`, `Cause_of_accident`                                                                                                                                                                                   |
| `DimSeverity`    | Dimension | Fatal, serious or slight injury                                                                      | `SeveritySK`, `Accident_severity`                                                                                                                                                                                |

## How to run

### SQL queries

1. Create the warehouse database and load the fact and dimension tables.
2. Open `KT1.sql` in SQL Server Management Studio (or Azure Data Studio).
3. Run the statements one by one, in order. The view must be created before the last `SELECT ... INTO`.

### Power BI

1. Open the `.pbix` file in Power BI Desktop.
2. Point the SQL Server data source to your own server and database (Transform data → Data source settings).
3. Hit Refresh to load the data.

## Technologies

Microsoft SQL Server · SQL · Power BI · Dimensional modelling (star schema)
