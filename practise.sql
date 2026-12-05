-- First check that the data loaded
SELECT COUNT(*) AS Number_Of_Sales
FROM SweetShopSales;

-- Then try Challenge 1
SELECT *
FROM SweetShopSales
ORDER BY Sale_Date
LIMIT 20;

--Challenge 2
Select Distinct Product, Category
FROM SweetShopSales

-- Challenge 3
Select *
from SweetShopSales
Where Units_Sold >= 5
AND shop_location = 'Brixton'

-- Challenge 4
Select count (*) As Number_Of_Sales
from SweetShopSales

-- Challenge 5
Select *
from SweetShopSales
Where customer_rating IS NULL

-- Challenge 6
select *,Units_Sold * Unit_Price as Gross_Sale
from SweetShopSales

-- Challenge 7
select *,(1-Discount_Pct)*Units_Sold * Unit_Price as Net_Sale
from SweetShopSales

--Challenge 8
Select
    Shop_Location,
    SUM((1-Discount_Pct)*Units_Sold * Unit_Price) AS Net_Sale
FROM SweetShopSales
GROUP BY Shop_Location
Order BY Net_Sale DESC;

-- Challenge 9
Select
    Category,
    SUM(units_sold) AS Total_Units
From SweetShopSales
Group By Category
Order by Total_Units DESC;

--Challenge 10
Select
    Category,
    AVG(Customer_Rating) AS Average_CUtomer_Rating
From SweetShopSales
Group By Category

--Challenge 11
Select
    Strftime( '%y-%m' ,Sale_Date) As Monthly_Sales,
    Count (*) AS Number_Of_Sales
From SweetShopSales
Group BY Monthly_Sales
Order BY Monthly_Sales

-- Challenge 11
SELECT
    Sale_Date
From SweetShopSales
Limit 10

--Challenge 11 (Converting dates)
Select 
    Sale_Date,
    Substr(Sale_Date, 8,4) || '-'||
    CASE substr(Sale_Date, 4,3)
        WHEN 'Jan' THEN '01'
        WHEN 'Feb' THEN '02'
        WHEN 'Mar' THEN '03'
        WHEN 'Apr' THEN '04'
        WHEN 'May' THEN '05'
        WHEN 'Jun' THEN '06'
        WHEN 'Jul' THEN '07'
        WHEN 'Aug' THEN '08'
        WHEN 'Sep' THEN '09'
        WHEN 'Oct' THEN '10'
        WHEN 'Nov' THEN '11'
        WHEN 'Dec' THEN '12'
    END || '-'||
    Substr(Sale_Date, 1,2) AS converted_Sales_Date
From SweetShopSales
limit 10

--Challenge 11 (calculate monthly sales)
Select 
    strftime('%Y-%m',
    Substr(Sale_Date, 8,4) || '-'||
    CASE substr(Sale_Date, 4,3)
        WHEN 'Jan' THEN '01'
        WHEN 'Feb' THEN '02'
        WHEN 'Mar' THEN '03'
        WHEN 'Apr' THEN '04'
        WHEN 'May' THEN '05'
        WHEN 'Jun' THEN '06'
        WHEN 'Jul' THEN '07'
        WHEN 'Aug' THEN '08'
        WHEN 'Sep' THEN '09'
        WHEN 'Oct' THEN '10'
        WHEN 'Nov' THEN '11'
        WHEN 'Dec' THEN '12'
    END || '-'||
    Substr(Sale_Date, 1,2)
    )AS Sale_Month,
Count (*) AS number_Of_Sales
From SweetShopSales
Group by Sale_Month
order by sale_month

--Challenge 12
Select
    category,
    case
        when units_sold < 3 then 'Small'
        when units_sold > 2 AND units_sold < 6 then 'Medium'
        else 'High'
    end as Sales_Category
From SweetShopSales

--Challenge 13(Calculating Average Net Sale)
Select
    Avg((1-Discount_Pct)*Units_Sold * Unit_Price) AS Average_Net_Sale
From SweetShopSales

--Challenge 13 (Netsale above Average)
Select*
From SweetShopSales
Where ((1-Discount_Pct)*Units_Sold * Unit_Price)>
    (Select Avg((1-Discount_Pct)*Units_Sold * Unit_Price)
    From SweetShopSales)

--Challenge 14
Select
    category,
    Product,
    Sum((1-Discount_Pct)*Units_Sold * Unit_Price) AS Total_Net_Sale,
    Dense_Rank () Over (
    Partition By category
    order by Sum((1-Discount_Pct)*Units_Sold * Unit_Price)
    DESC) AS Product_Rank
From SweetShopSales
Group By category, Product

--Challenge 14 (Alternative using CTE)
With Product_Sales AS(
Select
    category,
    Product,
    Sum((1-Discount_Pct)*Units_Sold * Unit_Price) AS Total_Net_Sale
From SweetShopSales
Group By category, Product
)

Select
    category,
    Product,
    Total_Net_Sale,
    Dense_Rank () Over (
    Partition By category
    order by Total_Net_Sale DESC) AS Product_Rank
From Product_Sales
Order By category, Product

--Challenge 15
With Product_Sales AS(
Select 
    Shop_Location,
    Sum ((1-Discount_PCT) * Units_Sold * Unit_Price) AS Total_Net_Sale
From SweetShopSales
Group By Shop_Location
)

Select
    Shop_Location,
    Total_Net_Sale,
    Sum (Total_Net_Sale) Over () AS Overall_Net_Sale,
    (Total_Net_Sale/Sum (Total_Net_Sale) Over ()) * 100 AS Percent_Of_Total
From Product_Sales
Order By Shop_Location

--Challenge 15 (Sum () vs Sum() Over())
SELECT
    Shop_Location,
    Sum ((1-Discount_PCT)*Units_Sold * Unit_Price) AS Total_Net_Sale
From SweetShopSales
Group By Shop_Location
--VS
Select
    Shop_Location,
    Sum ((1-Discount_PCT)*Units_Sold * Unit_Price) As Total_Net_Sale,
    Sum (Sum ((1-Discount_PCT)*Units_Sold * Unit_Price)) Over () AS Overall_Net_Sale
From SweetShopSales
Group By Shop_Location

--Challenge 16
With Product_Sales AS(
Select 
    strftime('%Y-%m',
        substr (Sale_Date, 8,4) ||'-'||
        CASE Substr (Sale_Date, 4, 3)
            WHEN 'Jan' THEN '01'
            WHEN 'Feb' THEN '02'
            WHEN 'Mar' THEN '03'
            WHEN 'Apr' THEN '04'
            WHEN 'May' THEN '05'
            WHEN 'Jun' THEN '06'
            WHEN 'Jul' THEN '07'
            WHEN 'Aug' THEN '08'
            WHEN 'Sep' THEN '09'
            WHEN 'Oct' THEN '10'
            WHEN 'Nov' THEN '11'
            WHEN 'Dec' THEN '12'
        END ||'-'||
        substr (Sale_Date, 1, 2)
    ) AS Sale_Month,
    Product,
    Sum ((1-Discount_PCT) * Units_Sold * Unit_Price) AS Total_Net_Sale
From SweetShopSales
Group By Sale_Month, Product
),

Ranked_Sales As (
Select
    Sale_Month,
    Product,
    Total_Net_Sale,
    Dense_Rank () Over (
    Partition By Sale_Month
    Order By Total_Net_Sale DESC) AS Product_Rank
From Product_Sales
)

Select 
    Sale_Month,
    Product,
    Total_Net_Sale,
    Product_Rank
From Ranked_Sales
Where Product_Rank = 1
Order By Sale_Month

--challenge 17
With Recursive Daily_Sale AS(
    Select
        strftime('%Y-%m-%d',
            substr (Sale_Date, 8,4) ||'-'||
            CASE Substr (Sale_Date, 4, 3)
                WHEN 'Jan' THEN '01'
                WHEN 'Feb' THEN '02'
                WHEN 'Mar' THEN '03'
                WHEN 'Apr' THEN '04'
                WHEN 'May' THEN '05'
                WHEN 'Jun' THEN '06'
                WHEN 'Jul' THEN '07'
                WHEN 'Aug' THEN '08'
                WHEN 'Sep' THEN '09'
                WHEN 'Oct' THEN '10'
                WHEN 'Nov' THEN '11'
                WHEN 'Dec' THEN '12'
            END ||'-'||
            substr (Sale_Date, 1, 2)
        ) AS Sale_Day,
        Sum ((1-Discount_PCT) * Units_Sold * Unit_Price) AS Daily_Net_Sale
    From SweetShopSales
    Group By Sale_Day
),

Date_Range As (
    Select
        Min (Sale_Day) AS Earliest_Day,
        Max (Sale_Day) AS Latest_Day
    From Daily_Sale
),

Calendar AS (
    Select Earliest_Day AS Sale_Day
    From Date_Range

    Union All

    Select Date(Calendar.Sale_Day, '+1 day')
    From Calendar
    Cross Join Date_Range
    Where Calendar.Sale_Day < Date_Range.Latest_Day
),

Complete_Daily_Sales AS (
Select
    Calendar.Sale_Day,
    Coalesce (Daily_Sale.Daily_Net_Sale, 0) AS Daily_Net_Sale
From Calendar
Left Join Daily_Sale
    ON Calendar.Sale_Day = Daily_Sale.Sale_Day
)

Select
    Sale_Day,
    Daily_Net_Sale,
    Sum (Daily_Net_Sale) Over (
    Order by Sale_Day
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS Rolling_Total
From Complete_Daily_Sales
Order By Sale_Day

--Challenge 18 (to count how many shop Location)
Select
    Count (Distinct  Shop_Location)
From SweetShopSales

--Challenge 18 (Finding the products sold in all shop locations)
Select
    Product,
    Count (Distinct Shop_Location) AS Number_Of_Shop_Location
From SweetShopSales
Group By Product

--Challenge 18 (Best approach to find the products sold in all shop locations)
Select
    Product,
    Count (Distinct Shop_Location) AS Number_Of_Shop_Location
From SweetShopSales
Group By Product
Having Count (Distinct Shop_Location) = 5

--Challenge 19 
With Monthly_Sales AS (
    Select
    strftime('%Y-%m',
        substr (Sale_Date, 8,4) ||'-'||
        CASE Substr (Sale_Date, 4, 3)
            WHEN 'Jan' THEN '01'
            WHEN 'Feb' THEN '02'
            WHEN 'Mar' THEN '03'
            WHEN 'Apr' THEN '04'
            WHEN 'May' THEN '05'
            WHEN 'Jun' THEN '06'
            WHEN 'Jul' THEN '07'
            WHEN 'Aug' THEN '08'
            WHEN 'Sep' THEN '09'
            WHEN 'Oct' THEN '10'
            WHEN 'Nov' THEN '11'
            WHEN 'Dec' THEN '12'
        END ||'-'||
        substr (Sale_Date, 1, 2)
    ) AS Sale_Month,
    Sum((1-Discount_PCT) * Units_Sold * Unit_Price) AS Monthly_Net_Sale
From SweetShopSales
Group By Sale_Month
),

Previous_Month_Sales AS (
    Select
        Sale_Month,
        Monthly_Net_Sale,
        LAG (Monthly_Net_Sale) Over (
        Order By Sale_Month) AS Previous_Month_Net_Sale
    From Monthly_Sales
)

Select
    Sale_Month,
    Monthly_Net_Sale,
    Previous_Month_Net_Sale,
    ((Monthly_Net_Sale - Previous_Month_Net_Sale)/Previous_Month_Net_Sale * 100) AS Month_Over_Month_Change
From Previous_Month_Sales

--Challenge 20
With Monthly_Shop_sales AS (
    Select
        strftime ('%Y-%m',
            substr (Sale_Date, 8,4) ||'-'||
            CASE Substr (Sale_Date, 4, 3)
                WHEN 'Jan' THEN '01'
                WHEN 'Feb' THEN '02'
                WHEN 'Mar' THEN '03'
                WHEN 'Apr' THEN '04'
                WHEN 'May' THEN '05'
                WHEN 'Jun' THEN '06'
                WHEN 'Jul' THEN '07'
                WHEN 'Aug' THEN '08'
                WHEN 'Sep' THEN '09'
                WHEN 'Oct' THEN '10'
                WHEN 'Nov' THEN '11'
                WHEN 'Dec' THEN '12'
            END ||'-'||
            substr (Sale_Date, 1, 2)
        ) AS Sale_Month,
        Shop_Location,
        sum ((1-Discount_PCT) * Units_Sold * Unit_Price) AS Monthly_Net_Sale
    From SweetShopSales
    Group By Sale_Month, Shop_Location
),

Previous_Month_Shop_Sales AS (
    Select
        Sale_Month,
        Shop_Location,
        Lag (Monthly_Net_Sale) Over (
        Partition By Shop_Location
        Order By Sale_Month) AS Previous_Month_Net_Sale,
        Monthly_Net_Sale
    From Monthly_Shop_sales
)

Select
    Sale_Month,
    Shop_Location,
    Monthly_Net_Sale,
    Previous_Month_Net_Sale,
    ((Monthly_Net_sale-Previous_Month_Net_Sale)/Previous_Month_Net_Sale * 100.0
    ) AS Percentage_Growth,
    Dense_Rank () Over (
    Partition By Sale_Month
    Order By Monthly_Net_Sale DESC
    ) AS Monthly_Rank
From Previous_Month_Shop_Sales














