use bc2402_gp;

#==================================Q1==================================#

-- Calculate increase in daily carbohydrate calories per country
Select Entity,(MAX(Daily_calorie_carbohydrates)-MIN(Daily_calorie_carbohydrates)) as carb_increase
from daily_intake 
GROUP BY entity
-- Show countries with the largest increase first
order by carb_increase DESC;

#==================================Q2==================================#

-- Calculate average nutrient intake per country between 2013 and 2022
Select Entity, -- Country or region name
avg(Daily_calorie_animal_protein) as avg_animal_protein,
avg(Daily_calorie_vegetal_protein) as avg_vegetal_protein,
avg(Daily_calorie_fat) as avg_fat,
avg(Daily_calorie_carbohydrates) as avg_carbs
from daily_intake 
-- Include only data within the selected years
where Year between 2013 and 2022 
-- Group by country so each row represents one country's averages
GROUP BY Entity
-- Sort by highest average fat intake first
ORDER BY avg_fat DESC;

#==================================Q3==================================#

-- Compare protein intake between 1961 and 2022 for each country
Select A.Entity, 
-- Change in animal protein calories from 1961 to 2022
(A.Daily_calorie_animal_protein-B.Daily_calorie_animal_protein) as animal_protein_change,
-- Change in vegetal protein calories from 1961 to 2022
(A.Daily_calorie_vegetal_protein-B.Daily_calorie_vegetal_protein) as vegetal_protein_drop
-- Use the same table twice (self-join) to compare two different years
from daily_intake A, daily_intake B
-- Match rows by country 
where A.Entity = B.Entity 
-- Select only data for the years 2022 and 1961
and A.Year = 2022 and B.Year = 1961
-- Show countries with the largest animal protein increase
order by animal_protein_change DESC
-- Limit output to the top 10 countries
LIMIT 10;

#==================================Q4==================================#

SELECT 
    entity, year, daily_calorie_fat, prev_year_fat, fat_change
FROM (
    SELECT entity,year,daily_calorie_fat,prev_year_fat,fat_change,
        -- Rank fat changes within each country (highest change = rank 1)
        RANK() OVER (PARTITION BY entity ORDER BY fat_change DESC) AS rank_fat_change
    FROM (
        SELECT
            entity,year,daily_calorie_fat,
            -- Get previous year's fat value for the same country
            LAG(daily_calorie_fat) OVER (PARTITION BY entity ORDER BY year) AS prev_year_fat,
            -- Calculate year-to-year change in fat intake
            daily_calorie_fat - LAG(daily_calorie_fat) OVER (PARTITION BY entity ORDER BY year) AS fat_change
        FROM daily_intake
        -- Focus only on these five countries
        WHERE entity IN ('United States', 'India', 'Germany', 'Brazil', 'Japan')
    ) AS diff
    -- Exclude the first year (which has no previous year to compare)
    WHERE fat_change IS NOT NULL
) AS ranked
-- Keep only the year with the highest fat increase per country
WHERE rank_fat_change = 1;

#==================================Q5==================================#

-- Calculate the average nutrient intake for each month (2015–2020)
SELECT 
    Month,  -- Month number or name
    AVG(Daily_calorie_animal_protein) AS avg_animal_protein,
    AVG(Daily_calorie_vegetal_protein) AS avg_vegetal_protein,
    AVG(Daily_calorie_fat) AS avg_fat,
    AVG(Daily_calorie_carbohydrates) AS avg_carbs
FROM simulated_food_intake_2015_2020
-- Group all data by month to get monthly averages
GROUP BY Month
-- Display results in chronological order
ORDER BY Month;

#==================================Q6==================================#

select entity,
	MAX(CASE WHEN rank_fat = 1 THEN month END) AS peak_month_fat,
    # The CASE WHEN rank_fat = 1 THEN month END produces the month number for rank 1 and NULL for other rows.
	# MAX() ignores the NULLs and returns the highest non-NULL value, which in this case is exactly the month with rank 1
	MAX(CASE WHEN rank_animal_protein = 1 THEN month END) AS peak_month_animal_protein,
	MAX(CASE WHEN rank_vegetal_protein = 1 THEN month END) AS peak_month_vagetal_protein,
    MAX(CASE WHEN rank_carb = 1 THEN month END) AS peak_month_carbohydrates
	from (select entity, month,
		RANK() over (PARTITION BY entity ORDER BY AVG(Daily_calorie_fat) DESC) AS rank_fat,
		RANK() over (PARTITION BY entity ORDER BY AVG(Daily_calorie_animal_protein) DESC) AS rank_animal_protein,
		RANK() over (PARTITION BY entity ORDER BY AVG(Daily_calorie_vegetal_protein) DESC) AS rank_vegetal_protein,
		RANK() over (PARTITION BY entity ORDER BY AVG(Daily_calorie_carbohydrates) DESC) AS rank_carb
    from  simulated_food_intake_2015_2020
    where entity IN ('United States', 'India', 'Germany', 'Brazil', 'Japan')
    group by entity, month) as t
group by entity
order by entity;

#==================================Q9==================================#

SELECT item, totalfat, protien, (CAST(totalfat AS DOUBLE)/CAST(protien AS DOUBLE)) AS fat_to_protein_ratio
FROM mcdonaldata
ORDER BY fat_to_protein_ratio DESC; -- Sort by highest ratio

#==================================Q11==================================#

select category,avg(Weight_Watchers) as Avg_WW_Score from burger_king_menu
group by category
order by avg_WW_score asc; -- Lowest score first

#==================================Q12==================================#

select item,category,calories from burger_king_menu
ORDER BY calories DESC   -- Highest calorie items first
LIMIT 10;                -- Show top 10 items

#==================================Q13==================================#

-- CAST the nutrition facts into double to ensure correct arithmetic calculation
SELECT type, COUNT(*) AS count_items, AVG(CAST(calories AS DOUBLE)) AS avg_calories, 
AVG(CAST(fat AS DOUBLE)) AS avg_fat, AVG(CAST(protein AS DOUBLE)) AS avg_protein
FROM starbucks
-- group by the type of the menu
GROUP BY type
-- order by the average calories descending
ORDER BY avg_calories DESC;

#==================================Q16==================================#

WITH happiness_all_years AS (
    SELECT Country, Happiness_Score, Health_Life_Expectancy AS Healthy_Life_Expectancy, Economy_GDP_per_Capita AS GDP_Per_Capita, 2015 AS Year FROM happiness
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2016 AS Year FROM happiness_2016
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2017 AS Year FROM happiness_2017
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2018 AS Year FROM happiness_2018
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2019 AS Year FROM happiness_2019
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2020 AS Year FROM happiness_2020
)

select f.entity, f.avg_animal_protein, f.avg_vegetal_protein, (f.avg_animal_protein + f.avg_vegetal_protein) AS total_protein, f.avg_fat, f.Year, h.happiness_score
from (select entity, AVG(Daily_calorie_animal_protein) AS avg_animal_protein, 
					 AVG(Daily_calorie_vegetal_protein) AS avg_vegetal_protein,
					 AVG(Daily_calorie_fat) AS avg_fat, Year 
	  from simulated_food_intake_2015_2020
	  where (entity IN ('United States', 'India', 'Germany', 'Japan') AND month IN (12, 1, 2)) # Northern Hemisphere winter
		  OR (entity IN ('Brazil') AND month IN (6, 7, 8))					  				   # Southern Hemisphere winter
	  group by entity, year ) f
join happiness_all_years h ON f.entity = h.country AND f.Year = h.Year
order by h.Year, h.happiness_score; 

#==================================Q17==================================#

-- Combine happiness data from 2015–2020 into one table
WITH happiness_all AS (
    SELECT Country, Happiness_score, 2015 AS Year FROM happiness
    UNION ALL
    SELECT Country, Happiness_Score, 2016 FROM happiness_2016
    UNION ALL
    SELECT Country, Happiness_Score, 2017 FROM happiness_2017
    UNION ALL
    SELECT Country, Happiness_score, 2018 FROM happiness_2018
    UNION ALL
    SELECT Country, Happiness_score, 2019 FROM happiness_2019
    UNION ALL
    SELECT Country, Happiness_score, 2020 FROM happiness_2020
),

-- Pivot the happiness scores so each year becomes a separate column
happiness_pivot AS (
    SELECT
        Country,
        MAX(CASE WHEN Year = 2015 THEN Happiness_score END) AS happiness_2015,
        MAX(CASE WHEN Year = 2016 THEN Happiness_score END) AS happiness_2016,
        MAX(CASE WHEN Year = 2017 THEN Happiness_score END) AS happiness_2017,
        MAX(CASE WHEN Year = 2018 THEN Happiness_score END) AS happiness_2018,
        MAX(CASE WHEN Year = 2019 THEN Happiness_score END) AS happiness_2019,
        MAX(CASE WHEN Year = 2020 THEN Happiness_score END) AS happiness_2020
    FROM happiness_all
    GROUP BY Country
)

-- Join happiness data with average fat intake up to each year
SELECT 
    d.Entity AS Country,

    -- Average fat intake from 1961 up to each cutoff year
    AVG(CASE WHEN d.Year BETWEEN 1961 AND 2015 THEN CAST(d.Daily_Calorie_fat AS DOUBLE) END) AS avg_fat_1961_2015,
    AVG(CASE WHEN d.Year BETWEEN 1961 AND 2016 THEN CAST(d.Daily_Calorie_fat AS DOUBLE) END) AS avg_fat_1961_2016,
    AVG(CASE WHEN d.Year BETWEEN 1961 AND 2017 THEN CAST(d.Daily_Calorie_fat AS DOUBLE) END) AS avg_fat_1961_2017,
    AVG(CASE WHEN d.Year BETWEEN 1961 AND 2018 THEN CAST(d.Daily_Calorie_fat AS DOUBLE) END) AS avg_fat_1961_2018,
    AVG(CASE WHEN d.Year BETWEEN 1961 AND 2019 THEN CAST(d.Daily_Calorie_fat AS DOUBLE) END) AS avg_fat_1961_2019,
    AVG(CASE WHEN d.Year BETWEEN 1961 AND 2020 THEN CAST(d.Daily_Calorie_fat AS DOUBLE) END) AS avg_fat_1961_2020,

    -- Corresponding happiness scores by year
    h.happiness_2015,
    h.happiness_2016,
    h.happiness_2017,
    h.happiness_2018,
    h.happiness_2019,
    h.happiness_2020

FROM daily_intake d
LEFT JOIN happiness_pivot h 
    ON d.Entity = h.Country

-- Aggregate by country to align fat averages with happiness data
GROUP BY 
    d.Entity,
    h.happiness_2015,
    h.happiness_2016,
    h.happiness_2017,
    h.happiness_2018,
    h.happiness_2019,
    h.happiness_2020

-- Display countries sorted by 2020 happiness score (highest first)
ORDER BY h.happiness_2020 DESC;

#==================================Q18==================================#

-- Measure how much nutrient intake fluctuates (varies) for each country and see how that relates to their happiness score
SELECT 
    d.Entity AS Country,
    h.Happiness_score,
    -- Standard deviation of each nutrient shows how variable it is over time
    STDDEV(Daily_calorie_fat) AS fat_variation,
    STDDEV(Daily_calorie_carbohydrates) AS carb_variation,
    STDDEV(Daily_calorie_animal_protein) AS protein_animal_variation,
    STDDEV(Daily_calorie_vegetal_protein) AS protein_vegetal_variation

FROM daily_intake d
-- Match nutrient data with happiness data by country
JOIN happiness h 
    ON d.Entity = h.Country

-- Focus on data from 1961 to 2015
WHERE d.Year BETWEEN 1961 AND 2015

-- One row per country and its happiness score
GROUP BY d.Entity, h.Happiness_score;

#==================================Q19==================================#

### PART A
-- upf intake vs fast food supply in a country
-- create an estimate share of calories from ultra-processed foods in a country based
-- on the percentage of calorie consumed derived from fat
WITH processed_proxy AS 
(SELECT 
Year,
  Entity,
  (daily_calorie_fat / 
     (daily_calorie_fat + daily_calorie_carbohydrates + 
      daily_calorie_animal_protein + daily_calorie_vegetal_protein)
  ) * 100 AS percent_fat
FROM daily_intake
-- choose only intake data from 2022 as the mcdonald outlet data is based on 2022 data
WHERE Year = 2022), outlet AS
-- calculate outlet per million population for each countries
(SELECT Entity, (Outlet/Population)*1000000 AS outlet_per_mil FROM mcd_outlet_popul)
-- select the region from the happiness dataset to observe potential region trend
SELECT  p.Year, p.Entity, h.Region, p.percent_fat, o.outlet_per_mil
FROM processed_proxy p
JOIN outlet o
ON p.Entity = o.Entity
JOIN happiness h ON h.Country = p.Entity;

-- check the average nutritional content of mcdonald's menu
WITH macros AS (
SELECT item,
-- convert the nutrition content from gram to calories
calories, ROUND((totalfat*9/calories)*100,2) AS percent_fat,
ROUND((protien*4/calories)*100,2) AS percent_protein,
ROUND((carbs*4/calories)*100,2) AS percent_carbs, menu
FROM mcdonaldata)
-- find the average based on menu type
SELECT menu, AVG(percent_fat) AS avg_fat, AVG(percent_protein) AS avg_protein, AVG(percent_carbs) AS avg_carbs
FROM macros
GROUP BY menu;


### PART B
-- To calculate the fat and carb proportion out of total calories
-- Step 1: Create a temporary table (CTE) to combine daily intake and happiness data
WITH daily_extra AS (
	SELECT
		di.Entity,															-- Country name
        di.Year,															-- Year of observation
		CONVERT(di.Daily_calorie_animal_protein, DOUBLE) AS Pro_Cal, 		-- Animal protein calories
		CONVERT(di.Daily_calorie_vegetal_protein, DOUBLE) AS Veg_Pro_Cal, 	-- Plant protein calories
		CONVERT(di.Daily_calorie_fat, DOUBLE) AS Fat_Cal,					-- Fat calories
		CONVERT(di.Daily_calorie_carbohydrates, DOUBLE) AS Carb_Cal,		-- Carbohydrate calories
        CONVERT(hh.Happiness_Score, DOUBLE) AS Happ_Score,					-- Happiness score
        CONVERT(hh.Happiness_Rank, SIGNED) AS Happ_Rank,					-- Happiness rank
        hh.Region															-- Region category
	FROM
		bc2402_gp.daily_intake di
	JOIN bc2402_gp.happiness hh ON hh.Country = di.Entity					-- Match country names between the two tables
	WHERE
		di.Year = 2015														-- Only take 2015 data
),
-- Step 2: Add a total calorie column
daily_2 AS (
	SELECT
		*,
		Pro_Cal + Veg_Pro_Cal + Fat_Cal + Carb_Cal AS TotalCal				-- Total daily calories from animal protein, plant protein, fat, and carbs
	FROM daily_extra
    ORDER BY Happ_Score DESC												-- Sort by happiness score
)
-- Step 3: Final selection + compute macronutrient percentages
SELECT
	*,
    (Fat_Cal / TotalCal * 100) AS fat_percent,								-- % of calories from fat
    (Carb_Cal/ TotalCal * 100) AS carb_percent								-- % of calories from carbohydrates
FROM daily_2
ORDER BY Region, Happ_Score DESC;											-- Organize by region, then by happiness score

### PART C

-- observe the relationship between processed food intake and obesity
-- create an estimate share of calories from ultra-processed foods in a country based
-- on the percentage of calorie consumed derived from fat 
WITH processed_proxy AS 
(SELECT 
Year,
  Entity,
  (daily_calorie_fat / 
     (daily_calorie_fat + daily_calorie_carbohydrates + 
      daily_calorie_animal_protein + daily_calorie_vegetal_protein)
  ) * 100 AS percent_fat
FROM daily_intake
-- select year between 1990 and 2022 to match the obesity dataset
WHERE Year BETWEEN 1990 AND 2022)
-- join with the happiness dataset to retrieve the region of each country
-- to not miss out on any possible regional trend
SELECT p.Entity, h.Region, p.Year, p.percent_fat, o.obesity_prevalence_percentage
FROM processed_proxy p
JOIN adult_obesity o ON p.Entity = o.Entity AND p.Year = o.Year
JOIN happiness h ON h.Country = p.Entity
ORDER BY p.Entity, p.Year;


#==================================Q20==================================#

# Each menu item is labeled High-Risk if ANY 1 of the conditions is true:
SELECT 'McDonalds' AS restaurant, item, calories, totalfat, satfat, transfat, sugar, 
        sodium, cholestrol AS cholesterol, carbs,
        CASE
            WHEN calories > (2000/3)
                 OR ROUND(totalfat*9/calories*100,2) > 30
                 OR ROUND(satfat*9/calories*100,2) > 10
                 OR ROUND(transfat*9/calories*100,2) > 1
                 OR ROUND(sugar*4/calories*100,2) > 10
                 OR sodium > (5000/3)
                 OR cholestrol > 30
            THEN 'High-Risk'
            ELSE 'Lower-Risk'
        END AS health_risk
FROM mcdonaldata

UNION ALL

SELECT 'Burger King' AS restaurant, Item AS item, Calories AS calories, Fat_g AS totalfat,
        Saturated_Fat_g AS satfat, Trans_Fat_g AS transfat, Sugars_g AS sugar, 
        Sodium_mg AS sodium, Cholesterol_mg AS cholesterol, Total_Carb_g AS carbs,
        CASE
            WHEN Calories > (2000/3)
                 OR ROUND(Fat_g*9/Calories*100,2) > 30
                 OR ROUND(Saturated_Fat_g*9/Calories*100,2) > 10
                 OR ROUND(Trans_Fat_g*9/Calories*100,2) > 1
                 OR ROUND(Sugars_g*4/Calories*100,2) > 10
                 OR Sodium_mg > (5000/3)
                 OR Cholesterol_mg > 30
            THEN 'High-Risk'
            ELSE 'Lower-Risk'
        END AS health_risk
FROM burger_king_menu 

UNION ALL

SELECT "Subway" AS restaurant, Item AS item, Calories AS calories, `Total_Fat_(g)` AS totalfat,
        `Saturated_Fat_(g)` AS satfat, `Trans_Fat_(g)` AS transfat, `Sugars (g)` AS sugar,  
        `Sodium (mg)` AS sodium, `Cholesterol (mg)` AS cholesterol, `Carbohydrates (g)` AS carbs,
        CASE
            WHEN Calories > (2000/3)
                 OR ROUND(`Total_Fat_(g)`*9/Calories*100,2) > 30
                 OR ROUND(`Saturated_Fat_(g)`*9/Calories*100,2) > 10
                 OR ROUND(`Trans_Fat_(g)`*9/Calories*100,2) > 1
                 OR ROUND(`Sugars (g)` *4/Calories*100,2) > 10
                 OR `Sodium (mg)` > (5000/3)
                 OR `Cholesterol (mg)` > 30
            THEN 'High-Risk'
            ELSE 'Lower-Risk'
        END AS health_risk
		FROM subway

UNION ALL

SELECT Company AS restaurant, Product AS item, `Energy(kCal)` AS calories, `Total_Fat_(g)` AS totalfat,
        `Saturated_Fat_(g)` AS satfat, `Trans_Fat_(g)` AS transfat, `Sugar(g)` AS sugar, 
        `Sodium(mg)` AS sodium, `Cholesterol(mg)` AS cholesterol, `Carbohydrates(g)` AS carbs,
        CASE
            WHEN `Energy(kCal)` > (2000/3)
                 OR ROUND(`Total_Fat_(g)`*9/`Energy(kCal)`*100,2) > 30
                 OR ROUND(`Saturated_Fat_(g)`*9/`Energy(kCal)`*100,2) > 10
                 OR ROUND(`Trans_Fat_(g)`*9/`Energy(kCal)`*100,2) > 1
                 OR ROUND(`Sugar(g)` *4/`Energy(kCal)`*100,2) > 10
                 OR `Sodium(mg)` > (5000/3)
                 OR `Cholesterol(mg)` > 30
            THEN 'High-Risk'
            ELSE 'Lower-Risk'
        END AS health_risk
		FROM nutrition_value_fastfood
WHERE Company NOT IN ("McDonalds","Burger King")

UNION ALL

SELECT restaurant, item, calories, total_fat AS totalfat, sat_fat AS satfat, trans_fat AS transfat, sugar,
		sodium, cholesterol, total_carb AS carbs,
        CASE
            WHEN calories > (2000/3)
                 OR ROUND(total_fat*9/calories *100,2) > 30
                 OR ROUND(sat_fat *9/calories *100,2) > 10
                 OR ROUND(trans_fat *9/calories *100,2) > 1
                 OR ROUND(sugar *4/calories *100,2) > 10
                 OR sodium > (5000/3)
                 OR cholesterol > 30
            THEN 'High-Risk'
            ELSE 'Lower-Risk'
        END AS health_risk
		FROM fastfood
WHERE restaurant NOT IN ("McDonalds","Burger King","Subway")
ORDER BY health_risk desc, restaurant;

#==================================Q21==================================#
SELECT 
  Entity,                                 -- Country or region name
  Year,                                   -- Year of observation

  -- === Animal Protein ===
  Daily_calorie_animal_protein,           -- Raw daily calories from animal protein
  -- Proportion of total calories contributed by animal protein
  (Daily_calorie_animal_protein /
    (Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates)) * 100 
    AS animal_protein_proportion,
  -- Year-over-year % change in animal protein intake per entity
  ROUND(
    (Daily_calorie_animal_protein - LAG(Daily_calorie_animal_protein) OVER (PARTITION BY Entity ORDER BY Year)) 
    / LAG(Daily_calorie_animal_protein) OVER (PARTITION BY Entity ORDER BY Year) * 100, 2
  ) AS animal_protein_pct_change,

  -- === Vegetal Protein ===
  Daily_calorie_vegetal_protein,          -- Raw daily calories from plant protein
  -- Proportion of total calories contributed by plant protein
  (Daily_calorie_vegetal_protein /
    (Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates)) * 100 
    AS vegetal_protein_proportion,
  -- Year-over-year % change in vegetal protein intake per entity
  ROUND(
    (Daily_calorie_vegetal_protein - LAG(Daily_calorie_vegetal_protein) OVER (PARTITION BY Entity ORDER BY Year)) 
    / LAG(Daily_calorie_vegetal_protein) OVER (PARTITION BY Entity ORDER BY Year) * 100, 2
  ) AS vegetal_protein_pct_change,

  -- === Fat ===
  Daily_calorie_fat,                      -- Raw daily calories from fat
  -- Proportion of total calories contributed by fat
  (Daily_calorie_fat /
    (Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates)) * 100 
    AS fat_proportion,
  -- Year-over-year % change in fat intake per entity
  ROUND(
    (Daily_calorie_fat - LAG(Daily_calorie_fat) OVER (PARTITION BY Entity ORDER BY Year)) 
    / LAG(Daily_calorie_fat) OVER (PARTITION BY Entity ORDER BY Year) * 100, 2
  ) AS fat_pct_change,

  -- === Carbohydrates ===
  Daily_calorie_carbohydrates,            -- Raw daily calories from carbohydrates
  -- Proportion of total calories contributed by carbs
  (Daily_calorie_carbohydrates /
    (Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates)) * 100 
    AS carbs_proportion,
  -- Year-over-year % change in carb intake per entity
  ROUND(
    (Daily_calorie_carbohydrates - LAG(Daily_calorie_carbohydrates) OVER (PARTITION BY Entity ORDER BY Year)) 
    / LAG(Daily_calorie_carbohydrates) OVER (PARTITION BY Entity ORDER BY Year) * 100, 2
  ) AS carbs_pct_change,

  -- === Total ===
  -- Total daily calories across all four macronutrients
  (Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates) 
    AS total_calories

FROM daily_intake
WHERE Entity = 'United States'           -- Focus only on the U.S. dataset
ORDER BY Year;                           -- Sort chronologically for LAG() to work correctly


#==================================Q22==================================#

SELECT
    Entity,  -- Country name
    Year,    -- Year of the record
    Month,   -- Month of the record
    Daily_calorie_animal_protein,
    Daily_calorie_vegetal_protein,
    Daily_calorie_fat,
    Daily_calorie_carbohydrates,

    -- ===== TOTAL CALORIES =====
    -- Compute total daily calories from all nutrient sources
    (Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates) AS Total_Calories,

    -- Compute 3-month moving average (MA3) for total calories
    CASE
        WHEN COUNT(*) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) = 3 -- Only calculate MA3 if 3 months of data exist
        THEN AVG(
            Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates
        ) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        )
        ELSE NULL -- Return NULL for first two months (insufficient data)
    END AS TotalCalories_MA3,

    -- Compute difference between current total and 3-month MA
    ( (Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates)
        - CASE
            WHEN COUNT(*) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ) = 3
            THEN AVG(
                Daily_calorie_animal_protein + Daily_calorie_vegetal_protein + Daily_calorie_fat + Daily_calorie_carbohydrates
            ) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            )
            ELSE NULL
        END
    ) AS TotalCalories_Diff,

    -- ===== ANIMAL PROTEIN =====
    -- 3-month MA for animal protein
    CASE
        WHEN COUNT(*) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) = 3
        THEN AVG(Daily_calorie_animal_protein) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        )
        ELSE NULL
    END AS AnimalProtein_MA3,
    -- Difference from 3-month MA
    (Daily_calorie_animal_protein -
        CASE
            WHEN COUNT(*) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ) = 3
            THEN AVG(Daily_calorie_animal_protein) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            )
            ELSE NULL
        END
    ) AS AnimalProtein_Diff,

    -- ===== VEGETAL PROTEIN =====
    CASE
        WHEN COUNT(*) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) = 3
        THEN AVG(Daily_calorie_vegetal_protein) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        )
        ELSE NULL
    END AS VegetalProtein_MA3,
    (Daily_calorie_vegetal_protein -
        CASE
            WHEN COUNT(*) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ) = 3
            THEN AVG(Daily_calorie_vegetal_protein) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            )
            ELSE NULL
        END
    ) AS VegetalProtein_Diff,

    -- ===== FAT =====
    CASE
        WHEN COUNT(*) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) = 3
        THEN AVG(Daily_calorie_fat) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        )
        ELSE NULL
    END AS Fat_MA3,
    (Daily_calorie_fat -
        CASE
            WHEN COUNT(*) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ) = 3
            THEN AVG(Daily_calorie_fat) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            )
            ELSE NULL
        END
    ) AS Fat_Diff,

    -- ===== CARBOHYDRATES =====
    CASE
        WHEN COUNT(*) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) = 3
        THEN AVG(Daily_calorie_carbohydrates) OVER (
            PARTITION BY Entity
            ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        )
        ELSE NULL
    END AS Carbs_MA3,
    (Daily_calorie_carbohydrates -
        CASE
            WHEN COUNT(*) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ) = 3
            THEN AVG(Daily_calorie_carbohydrates) OVER (
                PARTITION BY Entity
                ORDER BY STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d')
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            )
            ELSE NULL
        END
    ) AS Carbs_Diff

FROM simulated_food_intake_2015_2020
ORDER BY 
    Entity,
    -- Order months chronologically using Year-Month combination
    STR_TO_DATE(CONCAT(Year,'-',LPAD(Month,2,'0'),'-01'),'%Y-%m-%d');

#==================================Q23==================================#

# Combines sugar intake data with fat intake data by matching each country and year
WITH daily_nutrients AS (
    SELECT s.Country, s.Year,
        AVG(s.Avg_Daily_Sugar_Intake) AS avg_sugar,
        AVG(d.Daily_calorie_fat) AS avg_fat 
    FROM sugar_consumption_dataset s
    LEFT JOIN daily_intake d 
        ON s.Country = d.Entity AND s.Year = d.Year
    GROUP BY s.Country, s.Year
),

# divides countries into 5 groups (quintiles) & assigns values 1 = lowest to 5 = highest
diet_quintiles AS (
    SELECT *,
        NTILE(5) OVER (PARTITION BY Year ORDER BY avg_sugar) AS sugar_quintile,
        NTILE(5) OVER (PARTITION BY Year ORDER BY avg_fat) AS fat_quintile
    FROM daily_nutrients
),

# Combines separate yearly happiness datasets (2015–2022)
happiness_all_years AS (
    SELECT Country, Happiness_Score, Health_Life_Expectancy AS Healthy_Life_Expectancy, Economy_GDP_per_Capita AS GDP_Per_Capita, 2015 AS Year FROM happiness
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2016 AS Year FROM happiness_2016
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2017 AS Year FROM happiness_2017
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2018 AS Year FROM happiness_2018
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2019 AS Year FROM happiness_2019
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2020 AS Year FROM happiness_2020
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2021 AS Year FROM happiness_2021
    UNION ALL
    SELECT Country, Happiness_Score, Healthy_Life_Expectancy, GDP_Per_Capita, 2022 AS Year FROM happiness_2022
),

# Translates numeric quintiles into human-readable categories: Very Low, Low, Medium, High, Very High
diet_happiness AS (
    SELECT 
        d.Country, d.Year, d.avg_sugar, d.avg_fat, h.Happiness_Score, h.Healthy_Life_Expectancy, h.GDP_Per_Capita,
        CASE d.sugar_quintile
            WHEN 1 THEN 'Very Low'
            WHEN 2 THEN 'Low'
            WHEN 3 THEN 'Medium'
            WHEN 4 THEN 'High'
            WHEN 5 THEN 'Very High'
        END AS sugar_level,
        CASE d.fat_quintile
            WHEN 1 THEN 'Very Low'
            WHEN 2 THEN 'Low'
            WHEN 3 THEN 'Medium'
            WHEN 4 THEN 'High'
            WHEN 5 THEN 'Very High'
        END AS fat_level
    FROM diet_quintiles d
    INNER JOIN happiness_all_years h 
        ON d.Country = h.Country AND d.Year = h.Year
    WHERE h.Happiness_Score IS NOT NULL
      AND h.Healthy_Life_Expectancy IS NOT NULL
      AND h.GDP_Per_Capita IS NOT NULL
)

SELECT 
    Country,
    Year, 
    sugar_level, 
    fat_level,
    ROUND(Happiness_Score,2) AS happiness_score,
    ROUND(Healthy_Life_Expectancy,2) AS health_life_expectancy,
    ROUND(GDP_Per_Capita,2) AS gdp_per_capita
FROM diet_happiness
ORDER BY Country, Year,
    CASE sugar_level
        WHEN 'Very Low' THEN 1
        WHEN 'Low' THEN 2
        WHEN 'Medium' THEN 3
        WHEN 'High' THEN 4
        WHEN 'Very High' THEN 5
    END,
    CASE fat_level
        WHEN 'Very Low' THEN 1
        WHEN 'Low' THEN 2
        WHEN 'Medium' THEN 3
        WHEN 'High' THEN 4
        WHEN 'Very High' THEN 5
    END;




