
USE SQL_ADVANCE;

--1. List all customers.
SELECT DISTINCT * FROM Customer          -- DISTINCT use for duplicate value and it's not mandatory coz it's a primary key --


-- 2. List the first name, last name, and city of all customers.
SELECT FirstName,LastName,City         -- IT is called SUBSETTING when we fetch few coloumns from Dataset--
FROM Customer


-- 3.List the customers in Sweden. Remember it is "Sweden" and NOT "sweden" 
--   because filtering value is case sensitive in Redshift.
SELECT * FROM Customer
WHERE Country = 'Sweden'         -- We can also use Where country like'Swe%'--

-- 4. Create a copy of Supplier table. Update the city to Sydney for supplier 
--    starting with letter P.
SELECT * INTO Supplier_Copy FROM Supplier        --SELECT * INTO NEW_TABLE_NAME FROM TABLE_NAME--

SELECT *  FROM Supplier_Copy
UPDATE Supplier_Copy SET City = 'Sydney'
WHERE CompanyName like 'P%'

-- 5. Create a copy of Products table and Delete all products with unit price 
--     higher than $50.
SELECT * INTO Product_Copy FROM Product          --SELECT * INTO NEW_TABLE_NAME FROM TABLE_NAME--

SELECT * FROM Product_Copy
DELETE FROM Product_Copy WHERE UnitPrice > 50

-- 6. List the number of customers in each country.
SELECT Country, COUNT(Id) AS CUST_COUNT
FROM Customer
GROUP BY Country

-- 7. List the number of customers in each country sorted high to low.
SELECT Country, COUNT(ID) AS CUST_COUNT
FROM Customer
GROUP BY Country 
ORDER BY CUST_COUNT DESC

-- 8. List the total amount for items ordered by each customer.
SELECT C.ID ,CONCAT(FirstName, ' ', LastName), SUM(TotalAmount) AS SALES
FROM Customer AS  C
INNER JOIN Orders AS O
ON C.Id = O.CustomerId
GROUP BY C.ID ,CONCAT(FirstName, ' ', LastName)

-- 9. List the number of customers in each country. Only include countries with
--    more than 10 customers.
SELECT Country, COUNT(ID) AS CUST_COUNT
FROM Customer
GROUP BY Country 
HAVING COUNT(ID) > 10

-- 10. List the number of customers in each country, except the USA, sorted 
--    high to low. Only include countries with 9 or more customers.
SELECT Country, COUNT(ID) AS CUST_COUNT
FROM Customer
 WHERE Country != 'USA'
GROUP BY Country 
HAVING COUNT(ID) >=9
ORDER BY COUNT(ID) DESC

-- 11. List all customers whose first name or last name contains "ill".
SELECT *
FROM Customer
WHERE FirstName LIKE '%ill%'
          or
       LastName like '%ill%'

 -- 12. List all customers whose average of their total order amount is 
--    between $1000 and $1200.Limit your output to 5 results.
SELECT C.Id, FirstName + '' + LastName AS CUST_NAME, AVG(TotalAmount) AS SALES
FROM Customer AS C
INNER JOIN Orders AS O
ON C.Id = O.CustomerId
GROUP BY C.Id, FirstName + '' + LastName
HAVING AVG(TotalAmount) BETWEEN 1000 AND 1200
                --OR--
SELECT *FROM
(
     SELECT C.Id, FirstName + '' + LastName AS CUST_NAME, AVG(TotalAmount) AS SALES
     FROM Customer AS C
     INNER JOIN Orders AS O
     ON C.Id = O.CustomerId
     GROUP BY C.Id, FirstName + '' + LastName
) AS X
WHERE SALES BETWEEN 1000 AND 1200

-- 13. List all suppliers in the 'USA', 'Japan', and 'Germany', ordered by
--   country from A-Z, and then by company name in reverse order.
SELECT *
FROM Supplier_Copy
WHERE Country IN ('USA', 'Japan', 'Germany')
ORDER BY Country ASC, CompanyName DESC

-- 14. Show all orders, sorted by total amount (the largest amount first), 
--    within each year.
SELECT YEAR(OrderDate) AS YEAR ,ID ,SUM(TotalAmount) AS TOTAL_AMT
FROM Orders
GROUP BY YEAR(OrderDate) , Id
ORDER BY YEAR,TOTAL_AMT DESC

-- 15. Products with UnitPrice greater than 50 are not selling despite 
--  promotions. You are asked to discontinue products over $25. Write a query 
--  to relfelct this. Do this in the copy of the Product table. 
--   DO NOT perform the update operation in the Product table.
SELECT* FROM Product_Copy
DELETE FROM Product_Copy
WHERE UnitPrice > 25

-- 16. List top 10 most expensive products.
SELECT TOP 10 *
FROM Product_Copy
ORDER BY UnitPrice DESC

-- 17. Get all but the 10 most expensive products sorted by price.
-- 1st way: using ranks:-
SELECT *
FROM (
SELECT * , DENSE_RANK() OVER (ORDER BY UNITPRICE DESC) AS RANK
FROM Product_Copy
) AS X
WHERE RANK > 10

            -- 2nd way: using OFFSET
SELECT * 
FROM Product_Copy
ORDER  BY UnitPrice DESC
OFFSET 10 ROWS

-- 18. Get the 10th to 15th most expensive products sorted by price
-- 1st way: using ranks:
SELECT * FROM(
SELECT * , DENSE_RANK () OVER (ORDER BY UNITPRICE DESC) AS RANK
FROM Product_Copy
) AS X
WHERE RANK BETWEEN 10 AND 15
                      -- 2nd way: using offset
             
SELECT * 
FROM Product_Copy
ORDER  BY UnitPrice DESC
OFFSET 9 ROWS
FETCH NEXT 6 ROWS ONLY

-- 19. Write a query to get the number of supplier countries. 
--     Do not count duplicate values.
SELECT COUNT(DISTINCT Country) AS SUPPLIERS
FROM Supplier_Copy

-- 20. Find the total sales cost in each month of the year 2013.
select month(OrderDate) as Months, format(OrderDate, 'MMMM') as MonthNames,
ROUND( sum(TotalAmount), 2) as Sales
from Orders
where year(OrderDate) = 2013
group by month(OrderDate), format(OrderDate, 'MMMM')
ORDER BY Months 

-- 21. List all products with names that start with 'Ca'.
SELECT *
FROM Product_Copy
WHERE ProductName LIKE 'Ca%'

-- 22.List all products that start with 'Cha' or 'Chan' and have one more 
--    character.
  SELECT * FROM Product_Copy
WHERE ProductName LIKE 'CHA_' 
		OR
	ProductName LIKE 'CHAN_'

    -- 23. Your manager notices there are some suppliers without fax numbers. 
--    He seeks your help to get a list of suppliers with remark as 
--   "No fax number" for suppliers who do not have fax numbers 
--    (fax numbers might be null or blank).Also, Fax number should be 
--    displayed for customer with fax numbers.
SELECT * FROM Supplier_Copy
UPDATE Supplier_Copy SET Fax = 'No fax number'
WHERE FAX IS NULL 


-- 24. List all orders, their orderDates with product names, quantities, 
--    and prices.

SELECT O.Id AS OrderID,OrderDate,ProductName,Quantity,O.ID UnitPrice
FROM Orders AS O
INNER JOIN OrderItem AS OI
ON O.Id = OI.OrderId
INNER JOIN Product AS P
ON OI.ProductId = P.Id

-- 25. List all customers who have not placed any Orders.
SELECT C.*
FROM Customer AS C
LEFT JOIN Orders AS O
ON C.Id = O.CustomerId
WHERE O.Id IS NULL

-- 26. List suppliers that have no customers in their country,
-- and customers that have no suppliers in their country,      --**[DIVIDE QUESTION IN 3 PARTS]**--
-- and customers and suppliers that are from the same country.
SELECT FirstName, LastName, C.COUNTRY AS CustomerCountry, 
S.Country AS SupplierCountry, CompanyName
FROM Customer AS C
RIGHT JOIN Supplier_Copy AS S
ON C.Country = S.Country
WHERE FirstName is NULL

UNION

SELECT FirstName, LastName, C.COUNTRY AS CustomerCountry, 
S.Country AS SupplierCountry, CompanyName
FROM Customer AS C
LEFT JOIN Supplier_Copy AS S
ON C.Country = S.Country
 WHERE CompanyName is NULL

 UNION

 SELECT FirstName, LastName, C.COUNTRY AS CustomerCountry, 
S.Country AS SupplierCountry, CompanyName
FROM Customer AS C
INNER JOIN Supplier_Copy AS S
ON C.Country = S.Country

-- 27. Match customers that are from the same city and country. That is you 
--  are asked to give a list of customers that are from same country and city. 
-- Display firstname, lastname, city and country of such customers.
SELECT  C.FirstName AS FirstName1, C.LastName AS LastName1,
        C1.FirstName AS FirstName2, C1.LastName AS LastName2,
        C1.City,C1.Country          --**[YOU CAN TAKE CITY,COUNTRY FROM C/C1 BCOZ IT IS IN SAME TABLE]**--
FROM Customer AS C
INNER JOIN Customer AS C1
ON C.Country = C1.Country
          AND
   C.City = C1.City
 WHERE C.FirstName != C1.FirstName
          AND
       C.LastName != C1.LastName

 -- 28. List all Suppliers and Customers. Give a Label in a separate column as 
--    'Suppliers' if he is a supplier and 'Customer' if he is a customer 
--  accordingly. Also, do not display firstname and lastname as two fields;
--   Display Full name of customer or supplier.
select 
CASE
	WHEN ContactName IN  (SELECT CONCAT(FirstName, ' ', LastName) FROM Customer)
	-- when ContactName in (select ContactName from Supplier_Copy)
		THEN 'Customer'
	ELSE 'Supplier'
END as [Type], *
from (
  select concat(FirstName,  ' ', LastName) as ContactName, City, Country, Phone
  from Customer
  union
  select ContactName, City, Country, Phone
  from Supplier_Copy
)as x


-- 31.Find those customer countries who do not have suppliers. This might help 
--  you provide better delivery time to customers by adding suppliers to these
--  countires. Use SubQueries.

-- 1st way: using joins:
SELECT DISTINCT C.COUNTRY AS CUST_COUNTRY
FROM Customer AS C
LEFT JOIN Supplier_Copy AS S
ON C.Country = S.Country
WHERE CompanyName IS NULL
-- 2nd way: using subqueries(Right method):
SELECT  distinct Country 
FROM Customer
 WHERE Country NOT IN (SELECT Country FROM Supplier_Copy)

 -- 32. Suppose a company would like to do some targeted marketing where it 
--   would contact customers in the country with the fewest number of orders. 
-- It is hoped that this targeted marketing will increase the overall sales in 
--  the targeted country. You are asked to write a query to get all details of 
-- such customers from top 5 countries with fewest numbers of orders. 
--  UseSubqueries.
SELECT *
FROM Customer
WHERE COUNTRY IN(
                SELECT TOP 5 COUNTRY
                FROM Customer AS C
                INNER JOIN Orders AS O
                ON C.Id = O.CustomerId
                GROUP BY Country
                ORDER BY COUNT(O.Id) ASC
                )

-- 34. Display the top two customers, based on the total dollar amount associated with their
--orders, per country. The dollar amount is calculated as OI.unitprice * OI.Quantity * (1 -
--OI.Discount). You might want to perform a query like this so you can reward these customers,
--since they buy the most per country.
select Id, FirstName, LastName, Country
from (
	select c.Id, FirstName, LastName, Country,
	SUM(Quantity * UnitPrice * (1-Discount)) as Total_Amt,
	dense_rank() over(partition by country 
				order by SUM(Quantity * UnitPrice * (1-Discount)) desc) as Ranks
	from Customer as C
	inner join Orders as O
	on  C.Id = O.CustomerId
	inner join OrderItem as OI
	on O.Id = OI.OrderId
	group by Country, c.Id, FirstName, LastName
) as X
where Ranks <= 2


















































































































































