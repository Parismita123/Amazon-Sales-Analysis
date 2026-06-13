CREATE DATABASE sqlproject;
USE sqlproject;

SELECT * FROM amazon;

### Changing the datatype of column

ALTER TABLE amazon
MODIFY COLUMN `Invoice ID` VARCHAR(150),
MODIFY COLUMN `Branch` VARCHAR(150),
MODIFY COLUMN `City` VARCHAR(150),
MODIFY COLUMN `Customer type` VARCHAR(150),
MODIFY COLUMN `Gender` VARCHAR(150),
MODIFY COLUMN `Product line` VARCHAR(150),
MODIFY COLUMN `Unit price` DECIMAL(10,2),
MODIFY COLUMN `Quantity` INT,
MODIFY COLUMN `Tax 5%` FLOAT(6,4),
MODIFY COLUMN `Total` DECIMAL(10,2),
MODIFY COLUMN `Date` DATE,
MODIFY COLUMN `Time` TIME,
MODIFY COLUMN `Payment` VARCHAR(150),
MODIFY COLUMN `cogs` DECIMAL(10,2),
MODIFY COLUMN `gross margin percentage` FLOAT(11,9),
MODIFY COLUMN `gross income` DECIMAL(10,2),
MODIFY COLUMN `Rating` DECIMAL(4,1);

### Check for NULL VALUES in the dataset

SELECT * FROM amazon WHERE
`Invoice ID` IS NULL OR 
`Branch` IS NULL OR
`City` IS NULL OR
`Customer type` IS NULL OR
`Gender` IS NULL OR
`Product line` IS NULL OR
`Unit price` IS NULL OR
`Quantity` IS NULL OR
`Tax 5%` IS NULL OR
`Total` IS NULL OR
`Date` IS NULL OR
`Time` IS NULL OR
`Payment` IS NULL OR
`cogs` IS NULL OR
`gross margin percentage` IS NULL OR
`gross income` IS NULL OR
`Rating` IS NULL;

### Altering the table NULL to NOT NULL

ALTER TABLE amazon
MODIFY `Invoice ID` VARCHAR(150) NOT NULL,
MODIFY `Branch` VARCHAR(150) NOT NULL,
MODIFY `City` VARCHAR(150) NOT NULL,
MODIFY `Customer type` VARCHAR(150) NOT NULL,
MODIFY `Gender` VARCHAR(150) NOT NULL,
MODIFY `Product line` VARCHAR(150) NOT NULL,
MODIFY `Unit price` DECIMAL(10,2) NOT NULL,
MODIFY `Quantity` INT NOT NULL,
MODIFY `Tax 5%` FLOAT(6,4) NOT NULL,
MODIFY `Total` DECIMAL(10,2) NOT NULL,
MODIFY `Date` DATE NOT NULL,
MODIFY `Time` TIME NOT NULL,
MODIFY `Payment` VARCHAR(150) NOT NULL,
MODIFY `cogs` DECIMAL(10,2) NOT NULL,
MODIFY `gross margin percentage` FLOAT(11,9) NOT NULL,
MODIFY `gross income` DECIMAL(10,2) NOT NULL,
MODIFY `Rating` DECIMAL(4,1) NOT NULL;


DESC amazon;

# Feature Engineering - adding new columns

# Adding new column timeofday

ALTER TABLE amazon
ADD TimeofDay VARCHAR(100);

UPDATE amazon
SET TimeofDay = CASE
     WHEN HOUR(`Time`) >= 5 AND HOUR(`Time`) < 12 THEN 'Morning'
     WHEN HOUR(`Time`) >= 12 AND HOUR(`Time`) < 17 THEN 'Afternoon'
     ELSE 'Evening'
END; 

# Adding new column dayname

ALTER TABLE amazon
ADD COLUMN dayname VARCHAR(100);

UPDATE amazon
SET dayname = DAYNAME(Date);

# Adding new column monthname

ALTER TABLE amazon
ADD COLUMN monthname VARCHAR(100);

UPDATE amazon
SET monthname = MONTHNAME(Date);

# Exploratory Data Analysis

### 1. To find the count of distinct cities in the dataset

SELECT COUNT(DISTINCT(City)) AS Frequency FROM amazon;

--- There are 3 distinct cities  

### 2. To find the corresponding city for each branch

SELECT DISTINCT(Branch), City FROM amazon;

--- Branch A - Yangon,
--- Branch B - Naypyitaw,
--- Branch C - Mandalay

### 3. To find the count of distinct product lines in the dataset

SELECT COUNT(DISTINCT(`Product line`)) AS Product_line FROM amazon;

--- There are 6 distinct product lines

### 4. To find payment method occurs most frequently

SELECT COUNT(*), Payment AS Payment_Method FROM amazon
GROUP BY Payment
ORDER BY Payment_Method DESC
LIMIT 1;

--- Ewallet is the most frequently occurring payment method

### 5. To find which product line has the highest sales

SELECT `Product line`, COUNT(*) AS Frequency FROM amazon
GROUP BY `Product line`
ORDER BY Frequency DESC
LIMIT 1;

--- Product line - Fashion accessories has the highest sales

### 6. To find how much revenue is generated each month

SELECT monthname, SUM(`Total`) AS Revenue FROM amazon
GROUP BY monthname
ORDER BY Revenue DESC;

--- January generates the highest revenue

### 7. To find in which month the cost of goods sold reach its peak

SELECT monthname, SUM(cogs) AS Cost_of_Goods FROM amazon
GROUP BY monthname
ORDER BY Cost_of_Goods DESC;

--- Cost of Goods sold has reached its peak in the month of January

### 8. To find which product line generated the highest revenue

SELECT `Product line`, SUM(Total) AS Product_Revenue FROM amazon
GROUP BY `Product line`
ORDER BY Product_Revenue DESC;

---  Product line - Food and beverages has generated the highest revenue

### 9. To find in which city was the highest revenue recorded

SELECT City, SUM(Total) AS Revenue FROM amazon
GROUP BY City
ORDER BY Revenue DESC;

--- The highest revenue was recorded in the city of Naypyitaw

### 10. To find which product line incurred the highest Value Added Tax

SELECT `Product line`, SUM(`Tax 5%`) AS VAT FROM amazon
GROUP BY `Product line`
ORDER BY VAT DESC
limit 1;

--- Product line - Food and beverages incurred the highest Value Added Tax

### 11. To add a column indicating "Good" if its sales are above average, otherwise "Bad" for each product line

SELECT `Product line`, COUNT(*) AS Sales,
     CASE
         WHEN COUNT(*) > (SELECT AVG(Sales) FROM (SELECT `Product line`, COUNT(*) AS Sales FROM amazon GROUP BY `Product line`) AS sub) THEN 'Good'
         ELSE 'Bad'
     END AS amazon_sales    
FROM amazon
GROUP BY `Product line`
ORDER BY Sales DESC;

--- Good sales - Fashion accessories, Food and beverages, Electronic accessories
--- Bad sales - Sports and travel, Home and lifestyle, Health and beauty

### 12. To identify the branch that exceeded the average number of products sold

SELECT Branch, AVG(Quantity) AS Products_Sold FROM amazon
GROUP BY Branch
HAVING COUNT(Quantity) > (SELECT AVG(Quantity) FROM amazon)
ORDER BY Products_Sold DESC
LIMIT 1;

--- Branch C excceded the average number of products sold

### 13. To find which product line is most frequently associated with each gender

SELECT * FROM (
SELECT Gender, `Product line`, COUNT(*) AS Frequency FROM amazon 
WHERE Gender = 'Male'
GROUP BY Gender, `Product line`
ORDER BY Frequency DESC
LIMIT 1) male_count
UNION
SELECT * FROM (
SELECT Gender, `Product line`, COUNT(*) AS Frequency FROM amazon 
WHERE Gender = 'Female'
GROUP BY Gender, `Product line`
ORDER BY Frequency DESC
LIMIT 1) female_count
; 

--- Gender Male ---> Health and Beauty
--- Gender Female ---> Fashion accessories

### 14. To calculate the average rating for each product line

SELECT `Product line`, AVG(Rating) AS Rating FROM amazon
GROUP BY `Product line`
ORDER BY Rating DESC;

--- Food and beverages has the highest average rating

### 15. To count the sales occurrences for each time of day on every weekday

SELECT dayname, TimeofDay, COUNT(*) AS Sales_Frequency FROM amazon
GROUP BY dayname, TimeofDay
ORDER BY TimeofDay, Sales_Frequency DESC;

--- Sales occurrences are the highest during the Afternoon of every weekday, then Evening and then Morning

### 16. To identify the customer type contributing the highest revenue

SELECT `Customer type`, SUM(Total) AS Revenue FROM amazon
GROUP BY `Customer type`
ORDER BY Revenue DESC;

--- Customer type - Member contributes towards the highest revenue and then Normal

### 17. To determine the city with the highest VAT percentage

SELECT City, SUM(`Tax 5%`) AS VAT FROM amazon
GROUP BY City
ORDER BY VAT DESC;

--- The city - Naypyitaw has the highest VAT percentage

### 18. To identify the customer type with the highest VAT payments

SELECT `Customer type`, SUM(Total) AS VAT_Payment FROM amazon
GROUP BY `Customer type`
ORDER BY VAT_Payment DESC;

--- Customer type - Member has the highest VAT payments

### 19. To find the count of distinct customer types in the dataset

SELECT COUNT(DISTINCT(`Customer type`)) AS Customer_Type FROM amazon;

--- There are 2 distinct customer types in the dataset

### 20. To find the count of distinct payment methods in the dataset

SELECT COUNT(DISTINCT(Payment)) AS Payment_Method FROM amazon;

--- There are 3 distinct payment methods in the dataset

### 21. To find which customer type occurs most frequently

SELECT `Customer type`, COUNT(`Customer type`) AS Frequency FROM amazon
GROUP BY `Customer type`
ORDER BY Frequency DESC;

--- Customer type - Member occurs most frequently

### 22. To identify the customer type with the highest purchase frequency

SELECT `Customer type`, MAX(`gross income`) AS Purchase_Frequency FROM amazon
GROUP BY `Customer type`
ORDER BY Purchase_Frequency DESC;

--- Customer type - Member has the highest purchase frequency

### 23. To determine the predominant gender among customers

SELECT Gender, COUNT(*) AS Frequency FROM amazon
GROUP BY Gender
ORDER BY Frequency DESC;

--- Gender - Female is the predominant one among customers

### 24. To examine the distribution of genders within each branch

SELECT Branch, Gender, COUNT(*) AS Frequency FROM amazon
GROUP BY Branch, Gender
ORDER BY Branch, Frequency DESC;

--- Branch A, Gender - Male has the highest distribution

### 25. To identify the time of day when customers provide the most ratings

SELECT TimeofDay, COUNT(Rating) AS Ratings FROM amazon
GROUP BY TimeofDay
ORDER BY Ratings DESC;

--- Customers provide the most ratings during the Afternoon

### 26. To determine the time of day with the highest customer ratings for each branch

SELECT Branch, TimeofDay, COUNT(Rating) AS Customer_Rating FROM amazon
GROUP BY Branch, TimeofDay
ORDER BY Branch, Customer_Rating DESC;

--- The highest customer ratings is in the Afternoon for Branch A

### 27. To identify the day of the week with the highest average ratings

SELECT dayname, AVG(Rating) AS Ratings FROM amazon
GROUP BY dayname
ORDER BY Ratings DESC;

--- Monday has the highest average ratings

### 28. To determine the day of the week with the highest average ratings for each branch

SELECT Branch, dayname, AVG(Rating) AS Ratings FROM amazon
GROUP BY Branch, dayname
ORDER BY Branch, Ratings DESC;

--- Branch A has the highest average ratings on Friday


--- Final Conclusion :

---> Amazon sales data analysis has been conducted for 3 cities corresponding to 3 branches, i.e., Branch A - Yangon,
---> Branch B - Naypyitaw, Branch C - Mandalay
---> Branch C of Mandalay city has exceeded the average number of products sold
---> There are 6 product lines being sold, i.e., Fashion accessories, Food and beverages, Electronic accessories making Good sales and 
---> Sports and travel, Home and lifestyle, Health and beauty making Bad sales
---> Fashion Accessories has the highest sales and Health and beauty has the lowest sales
---> Member customers are contributing the highest revenue due to higher average income and VAT
---> Female customers are the most predominant ones
---> Ewallet is the most frequently occurring payment method
---> Health and Beauty products are more associated with Male customers
---> Fashion accessories are more associated with Female customers
---> Cost of Goods sold reaches its peak in the month of January therefore, January generates the highest revenue
---> Food and beverages product line has the highest ratings and Home and lifestyle product line has the lowest ratings
---> The highest customer ratings is in the Afternoon for Branch A - Yangon city
---> Branch A also has the highest average ratings on Friday
---> Monday has the highest average ratings
---> Sales occurrences are the highest during the Afternoon of every weekday, moderate in the Evening and lowest in the Morning






