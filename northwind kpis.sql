-- 1. Total number of customers.
SELECT COUNT(*) AS Total_Customers
FROM Customers;

-- 2. Total number of orders.
SELECT COUNT(*) AS Total_Orders
FROM Orders;

-- 3. Total number of products.
SELECT COUNT(*) AS Total_Products
FROM Products;

-- 4. Total number of categories.
SELECT COUNT(*) AS Total_Categories
FROM Categories;

-- 5. Total revenue from all orders.
SELECT SUM(UnitPrice * Quantity * (1 - Discount)) AS Total_Revenue
FROM [Order Details];

-- 6. List all orders with customer company name and order date.
SELECT 
    c.CompanyName,
    o.OrderDate
FROM Orders o
INNER JOIN Customers c
    ON o.CustomerID = c.CustomerID;

-- 7. Show order details with product name, quantity, and unit price.
SELECT 
    p.ProductName,
    od.Quantity,
    od.UnitPrice
FROM [Order Details] od
INNER JOIN Products p
    ON od.ProductID = p.ProductID;

-- 8. Show customer company name, order id, and total order amount.
SELECT 
    c.CompanyName,
    o.OrderID,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Amount
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
INNER JOIN [Order Details] od
    ON o.OrderID = od.OrderID
GROUP BY 
    c.CompanyName,
    o.OrderID;

-- 9. Show all products with their category names.
SELECT 
    p.ProductName,
    c.CategoryName
FROM Products p
INNER JOIN Categories c
    ON p.CategoryID = c.CategoryID;

-- 10. Show orders with shipper company name.
SELECT 
    o.OrderID,
    s.CompanyName AS Shipper_Company
FROM Orders o
INNER JOIN Shippers s
    ON o.ShipVia = s.ShipperID;

-- 11. Show employees and the orders they handled.
SELECT 
    e.FirstName,
    e.LastName,
    o.OrderID
FROM Employees e
INNER JOIN Orders o
    ON e.EmployeeID = o.EmployeeID;

-- 12. Show customers who did not place any orders.
SELECT 
    c.CustomerID,
    c.CompanyName
FROM Customers c
LEFT JOIN Orders o
    ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL;

-- 13. Total revenue per category.
SELECT 
    c.CategoryName,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Revenue
FROM Categories c
INNER JOIN Products p
    ON c.CategoryID = p.CategoryID
INNER JOIN [Order Details] od
    ON p.ProductID = od.ProductID
GROUP BY 
    c.CategoryName;

-- 14. Total revenue per customer.
SELECT 
    c.CompanyName,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Revenue
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
INNER JOIN [Order Details] od
    ON o.OrderID = od.OrderID
GROUP BY 
    c.CompanyName;

-- 15. Number of orders per country.
SELECT 
    c.Country,
    COUNT(o.OrderID) AS Orders_Count
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
GROUP BY 
    c.Country
ORDER BY 
    Orders_Count DESC;

-- 16. Top 5 customers by total spending.
SELECT TOP 5
    c.CompanyName,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Spending
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
INNER JOIN [Order Details] od
    ON o.OrderID = od.OrderID
GROUP BY 
    c.CompanyName
ORDER BY 
    Total_Spending DESC;

-- 17. Top 5 products by revenue.
SELECT TOP 5
    p.ProductName,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Revenue
FROM Products p
INNER JOIN [Order Details] od
    ON p.ProductID = od.ProductID
GROUP BY 
    p.ProductName
ORDER BY 
    Total_Revenue DESC;

-- 18. Customers who spent more than the average customer spending.
SELECT 
    c.CompanyName,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Spending
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
INNER JOIN [Order Details] od
    ON o.OrderID = od.OrderID
GROUP BY 
    c.CompanyName
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) >
(
    SELECT AVG(CustomerSpend)
    FROM (
        SELECT 
            SUM(od2.UnitPrice * od2.Quantity * (1 - od2.Discount)) AS CustomerSpend
        FROM Customers c2
        INNER JOIN Orders o2
            ON c2.CustomerID = o2.CustomerID
        INNER JOIN [Order Details] od2
            ON o2.OrderID = od2.OrderID
        GROUP BY c2.CustomerID
    ) AS T
);

-- 19. Products with unit price higher than average product price.
SELECT 
    ProductName,
    UnitPrice
FROM Products
WHERE UnitPrice > (
    SELECT AVG(UnitPrice)
    FROM Products
);

-- 20. Orders with total amount greater than the average order amount.
SELECT
    o.OrderID,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Amount
FROM Orders o
INNER JOIN [Order Details] od
    ON o.OrderID = od.OrderID
GROUP BY 
    o.OrderID
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) >
(
    SELECT AVG(OrderTotal)
    FROM (
        SELECT 
            SUM(od2.UnitPrice * od2.Quantity * (1 - od2.Discount)) AS OrderTotal
        FROM Orders o2
        INNER JOIN [Order Details] od2
            ON o2.OrderID = od2.OrderID
        GROUP BY o2.OrderID
    ) AS X
);

-- 21. Use a common table expression to calculate total order amount per order, then select orders above average order value.
WITH Order_Summary AS (
    SELECT 
        o.OrderID,
        SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS TotalAmount
    FROM Orders o
    INNER JOIN [Order Details] od
        ON o.OrderID = od.OrderID
    GROUP BY o.OrderID
)
SELECT 
    OrderID,
    TotalAmount
FROM Order_Summary
WHERE TotalAmount > (
    SELECT AVG(TotalAmount)
    FROM Order_Summary
);

-- 22. Create a view called customer_total_spending.
CREATE VIEW customer_total_spending AS
SELECT 
    c.CustomerID,
    c.CompanyName,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Spending
FROM Customers c
INNER JOIN Orders o
    ON c.CustomerID = o.CustomerID
INNER JOIN [Order Details] od
    ON o.OrderID = od.OrderID
GROUP BY 
    c.CustomerID,
    c.CompanyName;

SELECT * FROM customer_total_spending;

-- 23. Create a view called product_revenue.
CREATE VIEW product_revenue AS
SELECT 
    p.ProductID,
    p.ProductName,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Revenue
FROM Products p
INNER JOIN [Order Details] od
    ON p.ProductID = od.ProductID
GROUP BY 
    p.ProductID,
    p.ProductName;

SELECT * FROM product_revenue;

-- 24. Create a stored procedure that returns all orders for a given customer id, and use it.
CREATE PROCEDURE GetCustomerOrders
    @CustomerID NVARCHAR(10)
AS
BEGIN
    SELECT 
        OrderID,
        CustomerID,
        OrderDate,
        ShipCountry
    FROM Orders
    WHERE CustomerID = @CustomerID;
END;

-- 25. Create a stored procedure that returns total revenue for a given year, and use it.
CREATE PROCEDURE GetRevenueByYear
    @Year INT
AS
BEGIN
    SELECT 
        SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS Total_Revenue
    FROM Orders o
    INNER JOIN [Order Details] od
        ON o.OrderID = od.OrderID
    WHERE YEAR(o.OrderDate) = @Year;
END;