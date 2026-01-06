# Query of Question 6
create database ECommerceDB;
use ECommerceDB;

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Products (
	ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL UNIQUE,
    CategoryID INT ,
    Price DECIMAL(10,2) NOT NULL,
    StockQuantity INT,
    CONSTRAINT fk_product_category
			FOREIGN KEY (CategoryID)
			REFERENCES Categories(CategoryID)
);

CREATE TABLE Customers (
	CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    JoinDate date
);

CREATE TABLE Orders (
	OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE NOT NULL,
    TotalAmount DECIMAL(10,2),
    CONSTRAINT fk_order_category
		FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID)
);

INSERT INTO Categories (CategoryID, CategoryName)
VALUES
(1, 'Electronics'),
(2, 'Books'),
(3, 'Home Goods'),
(4, 'Apparel');

INSERT INTO Products (ProductID, ProductName, CategoryID, Price, StockQuantity)
VALUES
(101, 'Laptop Pro', 1, 1200, 50),
(102, 'SQL Handbook', 2, 45, 200),
(103, 'Smart Speaker', 1, 99, 150),
(104, 'Coffee Maker', 3, 75, 80),
(105, 'Navel : The Great SQL', 2, 25, 120),
(106, 'Wireless Earbuds', 1, 150, 100),
(107, 'Blender X', 3, 120, 60),
(108, 'T-Shirt Casual', 4, 20, 300);

INSERT INTO Customers (CustomerID, CustomerName, Email, JoinDate)
VALUES
(1, 'Alice Wonderland', 'alice@example.com', '2023-01-10'),
(2, 'Bob the Builder', 'bob@example.com', '2022-11-25'),
(3, 'Charlie Chaplin', 'charlie@example.com', '2023-03-01'),
(4, 'Diana Prince', 'diana@example.com', '2021-04-26');

INSERT INTO Orders (OrderID, CustomerID, OrderDate, TotalAmount)
VALUES
(1001, 1, '2023-04-26', 1245.50),
(1002, 2, '2023-10-12', 99.99),
(1003, 1, '2023-07-01', 145.00),
(1004, 3, '2023-01-14', 150.00),
(1005, 2, '2023-09-24', 120.00),
(1006, 1, '2023-06-19', 20.00);

#7. Generate a report showing CustomerName, Email, and thevTotalNumberofOrders for each customer. Include customers who have not placed
#any orders, in which case their TotalNumberofOrders should be 0. Order the results by CustomerName.
SELECT c.CustomerName, c.Email, COUNT(o.OrderID)
FROM Customers c
LEFT JOIN Orders o
	ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Email
ORDER BY c.CustomerName;

#8.  Retrieve Product Information with Category: Write a SQL query to display the ProductName, Price, StockQuantity, and CategoryName for all
#products. Order the results by CategoryName and then ProductName alphabetically.
SELECT p.ProductName, p.Price, p.StockQuantity, c.CategoryName
FROM Products p
INNER JOIN Categories c
	ON c.CategoryID = p.CategoryID
ORDER BY c.CategoryName ASC, p.ProductName ASC;

#9. Write a SQL query that uses a Common Table Expression (CTE) and a Window Function (specifically ROW_NUMBER() or RANK()) to display the
#CategoryName, ProductName, and Price for the top 2 most expensive products in each CategoryName.
WITH RankedProducts AS (
    SELECT
        c.CategoryName,
        p.ProductName,
        p.Price,
        ROW_NUMBER() OVER (
            PARTITION BY c.CategoryName
            ORDER BY p.Price DESC
        ) AS price_rank
    FROM Products p
    INNER JOIN Categories c
        ON p.CategoryID = c.CategoryID
)
SELECT
    CategoryName,
    ProductName,
    Price
FROM RankedProducts
WHERE price_rank <= 2
ORDER BY CategoryName, Price DESC;

#QUESTION 10
#1
SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    SUM(p.amount) AS total_amount_spent
FROM customer c
JOIN payment p
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY total_amount_spent DESC
LIMIT 5;
#2.
SELECT
    cat.name AS category_name,
    COUNT(r.rental_id) AS rental_count
FROM category cat
JOIN film_category fc
    ON cat.category_id = fc.category_id
JOIN inventory i
    ON fc.film_id = i.film_id
JOIN rental r
    ON i.inventory_id = r.inventory_id
GROUP BY cat.name
ORDER BY rental_count DESC
LIMIT 3;
#3.
SELECT
    s.store_id,
    COUNT(DISTINCT i.film_id) AS total_films,
    COUNT(DISTINCT CASE 
        WHEN r.rental_id IS NULL THEN i.film_id 
    END) AS never_rented_films
FROM store s
JOIN inventory i
    ON s.store_id = i.store_id
LEFT JOIN rental r
    ON i.inventory_id = r.inventory_id
GROUP BY s.store_id;
#4
SELECT
    MONTH(p.payment_date) AS month,
    SUM(p.amount) AS total_revenue
FROM payment p
WHERE YEAR(p.payment_date) = 2023
GROUP BY MONTH(p.payment_date)
ORDER BY month;
#5
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(r.rental_id) AS total_rentals
FROM customer c
JOIN rental r
    ON c.customer_id = r.customer_id
WHERE r.rental_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(r.rental_id) > 10;
