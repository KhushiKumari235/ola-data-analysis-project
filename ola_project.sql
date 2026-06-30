-- ============================================================
-- OLA RIDE BOOKING DATA ANALYSIS — CONSOLIDATED SQL SCRIPT
-- Combines & deduplicates: project_on_ola.sql + ola_project_sql_query.sql
-- ============================================================

-- ---------- 0. SETUP ----------
CREATE DATABASE  ola_data_sql;
USE ola_data_sql;

SET SQL_SAFE_UPDATES = 0;

ALTER TABLE ola_data_sql
ADD COLUMN hr INT;

UPDATE ola_data_sql
SET hr = HOUR(Time);

-- Quick data check
SELECT * FROM ola_data_sql;
SELECT COUNT(*) AS total_rows FROM ola_data_sql;


-- ============================================================
-- 1. BOOKING STATUS OVERVIEW
-- ============================================================

-- Count of bookings by status (Success, Cancelled, Incomplete, Driver Not Found, etc.)
SELECT Booking_Status, COUNT(*) AS Total_Rides
FROM ola_data_sql
GROUP BY Booking_Status
ORDER BY Total_Rides DESC;

-- All successful bookings
SELECT * FROM ola_data_sql
WHERE Booking_Status = 'Success';

-- Cancellation rate (% of all bookings cancelled by driver/customer or driver not found)
SELECT
    ROUND(
        COUNT(CASE WHEN Booking_Status IN
            ('Canceled by Driver', 'Canceled by Customer', 'Driver Not Found')
            THEN 1 END) * 100.0 / COUNT(*), 2
    ) AS Cancellation_Rate
FROM ola_data_sql;

-- Completion rate
SELECT
    ROUND(
        COUNT(CASE WHEN Booking_Status = 'Success' THEN 1 END) * 100.0 / COUNT(*), 2
    ) AS Completion_Rate
FROM ola_data_sql;

-- Rides cancelled by customers vs drivers (counts)
SELECT COUNT(Canceled_Rides_by_Customer) AS Cancelled_By_Customer FROM ola_data_sql;
SELECT COUNT(Canceled_Rides_by_Driver) AS Cancelled_By_Driver FROM ola_data_sql;

-- Most common reason for incomplete rides
SELECT Incomplete_Rides_Reason, COUNT(*) AS Total
FROM ola_data_sql
GROUP BY Incomplete_Rides_Reason
ORDER BY Total DESC
LIMIT 1;

-- Count of incomplete rides
SELECT COUNT(Incomplete_Rides) AS Total_Incomplete_Rides
FROM ola_data_sql
WHERE Incomplete_Rides = 'Yes';


-- ============================================================
-- 2. REVENUE & BOOKING VALUE
-- ============================================================

-- Total revenue
SELECT SUM(Revenue_made) AS Total_Revenue FROM ola_data_sql;

-- Average booking value
SELECT AVG(Booking_Value) AS Avg_Booking_Value FROM ola_data_sql;

-- Daily revenue
SELECT Date, SUM(Revenue_made) AS Daily_Revenue
FROM ola_data_sql
GROUP BY Date
ORDER BY Date ASC;

-- Monthly revenue
SELECT MONTH(Date) AS Month, SUM(Revenue_made) AS Monthly_Revenue
FROM ola_data_sql
GROUP BY MONTH(Date)
ORDER BY Month ASC;

-- Day with highest revenue
SELECT Date, SUM(Revenue_made) AS Revenue
FROM ola_data_sql
GROUP BY Date
ORDER BY Revenue DESC
LIMIT 1;

-- Day with lowest revenue
SELECT Date, SUM(Revenue_made) AS Revenue
FROM ola_data_sql
GROUP BY Date
ORDER BY Revenue ASC
LIMIT 1;

-- Top 10 highest-value bookings
SELECT Booking_ID, Customer_ID, Booking_Value
FROM ola_data_sql
ORDER BY Booking_Value DESC
LIMIT 10;

-- Revenue & ride count by payment method
SELECT Payment_Method,
       COUNT(*) AS Total_Rides,
       SUM(Revenue_made) AS Total_Revenue
FROM ola_data_sql
GROUP BY Payment_Method;

-- All UPI bookings
SELECT * FROM ola_data_sql WHERE Payment_Method = 'UPI';

-- All Cash bookings
SELECT * FROM ola_data_sql WHERE Payment_Method = 'Cash';


-- ============================================================
-- 3. VEHICLE TYPE ANALYSIS
-- ============================================================

-- Most frequently used vehicle type
SELECT Vehicle_Type, COUNT(*) AS No_of_Bookings
FROM ola_data_sql
GROUP BY Vehicle_Type
ORDER BY No_of_Bookings DESC
LIMIT 1;

-- Total revenue by vehicle type (highest & lowest both visible)
SELECT Vehicle_Type, SUM(Revenue_made) AS Total_Revenue
FROM ola_data_sql
GROUP BY Vehicle_Type
ORDER BY Total_Revenue DESC;

-- Highest booking value per vehicle type
SELECT Vehicle_Type, MAX(Booking_Value) AS Max_Booking_Value
FROM ola_data_sql
GROUP BY Vehicle_Type;

-- Average ride distance per vehicle type
SELECT Vehicle_Type, AVG(Ride_Distance) AS Avg_Distance
FROM ola_data_sql
GROUP BY Vehicle_Type;

-- Total distance covered per vehicle type (most & least)
SELECT Vehicle_Type, SUM(Ride_Distance) AS Total_Distance
FROM ola_data_sql
GROUP BY Vehicle_Type
ORDER BY Total_Distance DESC;

-- Vehicle type with most / least successful rides
SELECT Vehicle_Type, COUNT(*) AS Successful_Rides
FROM ola_data_sql
WHERE Booking_Status = 'Success'
GROUP BY Vehicle_Type
ORDER BY Successful_Rides DESC;

-- Vehicle type with most rides cancelled due to "Driver Not Found"
SELECT Vehicle_Type, COUNT(*) AS Driver_Not_Found_Count
FROM ola_data_sql
WHERE Booking_Status = 'Driver Not Found'
GROUP BY Vehicle_Type
ORDER BY Driver_Not_Found_Count DESC;

-- Vehicle type with most rides cancelled by driver
SELECT Vehicle_Type, COUNT(*) AS Cancelled_By_Driver
FROM ola_data_sql
WHERE Booking_Status = 'Canceled by Driver'
GROUP BY Vehicle_Type
ORDER BY Cancelled_By_Driver DESC;

-- Vehicle type with most rides cancelled by customer
SELECT Vehicle_Type, COUNT(*) AS Cancelled_By_Customer
FROM ola_data_sql
WHERE Booking_Status = 'Canceled by Customer'
GROUP BY Vehicle_Type
ORDER BY Cancelled_By_Customer DESC;

-- Average customer rating per vehicle type
SELECT Vehicle_Type, ROUND(AVG(Customer_Rating), 2) AS Avg_Customer_Rating
FROM ola_data_sql
GROUP BY Vehicle_Type;


-- ============================================================
-- 4. CUSTOMER ANALYSIS
-- ============================================================

-- Top 5 customers by total spending (with ranking)
SELECT Customer_ID,
       SUM(Booking_Value) AS Total_Spending,
       RANK() OVER (ORDER BY SUM(Booking_Value) DESC) AS Customer_Rank
FROM ola_data_sql
GROUP BY Customer_ID
LIMIT 5;

-- Total bookings made by each customer
SELECT Customer_ID, COUNT(*) AS Booking_Total
FROM ola_data_sql
GROUP BY Customer_ID
ORDER BY Booking_Total DESC;

-- Customers who made more than 4 bookings
SELECT Customer_ID, COUNT(*) AS Booking_Total
FROM ola_data_sql
GROUP BY Customer_ID
HAVING COUNT(*) > 4
ORDER BY Booking_Total DESC;

-- Customer who travelled the maximum total distance
SELECT Customer_ID, SUM(Ride_Distance) AS Total_Distance
FROM ola_data_sql
GROUP BY Customer_ID
ORDER BY Total_Distance DESC
LIMIT 1;


-- ============================================================
-- 5. LOCATION ANALYSIS
-- ============================================================

-- Pickup locations ranked by number of bookings
SELECT Pickup_Location, COUNT(*) AS Total_Bookings
FROM ola_data_sql
GROUP BY Pickup_Location
ORDER BY Total_Bookings DESC;

-- Drop location with highest number of bookings
SELECT Drop_Location, COUNT(*) AS Total_Bookings
FROM ola_data_sql
GROUP BY Drop_Location
ORDER BY Total_Bookings DESC
LIMIT 1;

-- Top 5 pickup–drop location pairs by ride count
SELECT Pickup_Location, Drop_Location, COUNT(*) AS Total_Rides
FROM ola_data_sql
GROUP BY Pickup_Location, Drop_Location
ORDER BY Total_Rides DESC
LIMIT 5;


-- ============================================================
-- 6. RIDE DISTANCE & TAT (Turnaround Time)
-- ============================================================

-- Overall average ride distance
SELECT AVG(Ride_Distance) AS Average_Ride_Distance FROM ola_data_sql;

-- Total ride distance covered (all rides)
SELECT SUM(Ride_Distance) AS Total_Distance FROM ola_data_sql;

-- Bookings with ride distance greater than 20 km
SELECT Booking_ID, Ride_Distance
FROM ola_data_sql
WHERE Ride_Distance > 20;

-- Average Customer TAT (Turnaround Time)
SELECT ROUND(AVG(CAST(C_TAT AS DECIMAL(10,2))), 2) AS Average_Customer_TAT
FROM ola_data_sql;

-- Average Vehicle TAT
SELECT ROUND(AVG(CAST(V_TAT AS DECIMAL(10,2))), 2) AS Average_Vehicle_TAT
FROM ola_data_sql;


-- ============================================================
-- 7. RATINGS
-- ============================================================

-- Average driver rating
SELECT ROUND(AVG(CAST(Driver_Ratings AS DECIMAL(3,2))), 2) AS Average_Driver_Rating
FROM ola_data_sql;

-- Average customer rating
SELECT ROUND(AVG(Customer_Rating), 2) AS Average_Customer_Rating
FROM ola_data_sql;

-- Bookings with driver rating below 3
SELECT *
FROM ola_data_sql
WHERE Driver_Ratings  < 3;

-- Bookings with customer rating below 3
SELECT *
FROM ola_data_sql
WHERE Customer_Rating < 3;