use northwind;
-- 0.5, 1, 1, 1, 1, 1
-- EJERCICIO 1
SELECT o.CustomerID, c.ContactName, SUM(od.UnitPrice * od.Discount * od.Quantity) AS IngresosTotales 
FROM `Orders` o
JOIN `Order Details` od ON o.OrderID = od.OrderID
JOIN `Customers` c ON c.CustomerID = o.CustomerID 
GROUP BY o.CustomerID
ORDER BY IngresosTotales DESC
LIMIT 5;

-- EJERCICIO 2
SELECT c.CategoryName, p.ProductName, COUNT(o.OrderID) AS CantidadDeVentas
FROM `Products` p
JOIN `Order Details` od ON od.ProductID= p.ProductID
JOIN `Orders` o ON o.OrderID = od.OrderID
JOIN `Categories` c ON c.CategoryID = p.CategoryID 
GROUP BY c.CategoryName, p.ProductName ;

-- EJERCICIO 3
SELECT c.CategoryName, SUM(od.UnitPrice * od.Discount * od.Quantity) AS VentasTotales
FROM `Products` p
JOIN `Order Details` od ON od.ProductID= p.ProductID
JOIN `Orders` o ON o.OrderID = od.OrderID
JOIN `Categories` c ON c.CategoryID = p.CategoryID 
GROUP BY c.CategoryName;


DROP VIEW IF EXISTS SalesForEmployeeYear;

-- EJERCICIO 4 
-- 4)​ Crear una vista que liste los empleados con más ventas por cada año, mostrando
-- empleado, año y total de ventas. Ordenar el resultado por año ascendente.

CREATE VIEW SalesForEmployeeYearNegro AS 
WITH MaxSaleForYear AS (
    SELECT COUNT(o.OrderID) AS Cantidad, YEAR(o.OrderDate) AS anio
    FROM Orders o
    JOIN Employees e ON e.EmployeeID = o.EmployeeID 
    GROUP BY anio
)
SELECT MAX(Cantidad) as Cantidad, anio
FROM MaxSaleForYear
GROUP BY anio;

-- EJERCICIO 5
DROP TRIGGER IF EXISTS `after_insert_order_details`
DELIMITER //

CREATE TRIGGER `after_insert_order_details`
AFTER INSERT ON `Order Details`
FOR EACH ROW
BEGIN
		UPDATE `Products` 
		SET UnitsInStock = UnitsInStock - 1
		WHERE Products.ProductID = NEW.ProductID;
END;

DELIMITER ;

-- PRUEBA DEL TRIGGER
INSERT INTO `Order Details` (OrderID, ProductID, UnitPrice, Quantity, Discount) VALUES (10249, 12, 19.4, 2, 0.0);


-- EJERCICIO 6
CREATE ROLE `adminT`;
GRANT CREATE ON `Customers` TO `adminT`;
GRANT UPDATE (`Phone`) ON `Customers` TO `adminT`; 







