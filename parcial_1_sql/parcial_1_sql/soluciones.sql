-- Constanza Fernandez Bodereau
-- corregido 10 noviembre 2025

USE northwind;

-- 1) Listar los 5 clientes que más ingresos han generado a lo largo del tiempo.

SELECT c.CustomerID, c.ContactName, SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS suma_ingresos
FROM `Order Details` od 
JOIN Orders o ON o.OrderID = od.OrderID
JOIN Customers c ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.ContactName
ORDER BY suma_ingresos DESC
LIMIT 5;

-- 2) Listar cada producto con sus ventas totales, agrupados por categoría.

SELECT p.ProductName, c.CategoryName, SUM(od.Quantity) AS ventas_totales
FROM Products p 
JOIN `Order Details` od ON od.ProductID = p.ProductID
JOIN Categories c ON c.CategoryID = p.CategoryID
GROUP BY p.ProductName, c.CategoryName
ORDER BY c.CategoryName, ventas_totales DESC;

-- 3) Calcular el total de ventas para cada categoría.

SELECT p.CategoryID, c.CategoryName, SUM(od.Quantity) AS ventas_totales_categoria
FROM Categories c 
JOIN Products p ON p.CategoryID = c.CategoryID
JOIN `Order Details` od ON od.ProductID = p.ProductID
GROUP BY p.CategoryID, c.CategoryName
ORDER BY c.CategoryName, ventas_totales_categoria DESC;

-- 4)​ Crear una vista que liste los empleados con más ventas por cada año, mostrando
-- empleado, año y total de ventas. Ordenar el resultado por año ascendente.

-- por chat

CREATE VIEW SalesForEmployeeYear AS
SELECT v.EmployeeID, v.FirstName, v.LastName, v.anio, v.ventas
FROM (
    -- ventas por empleado por año
    SELECT e.EmployeeID, e.FirstName, e.LastName, YEAR(o.OrderDate) AS anio, SUM(od.Quantity) AS ventas
    FROM Employees e
    JOIN Orders o ON o.EmployeeID = e.EmployeeID
    JOIN `Order Details` od ON od.OrderID = o.OrderID
    GROUP BY e.EmployeeID, anio
) AS v
JOIN (
    -- máximo por año
    SELECT anio, MAX(ventas) AS max_ventas
    FROM (
        SELECT YEAR(o.OrderDate) AS anio, SUM(od.Quantity) AS ventas
        FROM Orders o
        JOIN `Order Details` od ON od.OrderID = o.OrderID
        GROUP BY YEAR(o.OrderDate), o.EmployeeID
    ) AS t
    GROUP BY anio
) AS m
ON v.anio = m.anio AND v.ventas = m.max_ventas
ORDER BY v.anio;

SELECT * FROM SalesForEmployeeYear ORDER BY anio; 

-- 5) Crear un trigger que se ejecute después de insertar un nuevo registro en la tabla
-- Order Details. Este trigger debe actualizar la tabla Products para disminuir la
-- cantidad en stock (UnitsInStock) del producto correspondiente, restando la
-- cantidad (Quantity) que se acaba de insertar en el detalle del pedido.

DELIMITER $$

CREATE TRIGGER stock_prod 
AFTER INSERT
ON `Order Details` FOR EACH ROW
BEGIN 
  UPDATE Products 
  SET UnitsInStock = UnitsInStock - NEW.Quantity
  WHERE ProductID = NEW.ProductID;
END$$

DELIMITER ;

-- 6) Crear un rol llamado admint y otorgarle los siguientes permisos:
-- crear registros en la tabla Customers.
-- actualizar solamente la columna Phone de Customers.

CREATE ROLE `admint`;

GRANT INSERT ON northwind.Customers
TO `admint`;

GRANT UPDATE (`Phone`) ON northwind.Customers
TO `admint`;

/* 
Select: leer registros
Insert: Agregar registros nuevos a una tabla
Update: Modificar datos existentes (puede limitarse a columnas)
Delete: Borrar registros existentes
Create: Crear tablas, vistas u otros objetos dentro de la BD
Drop: Eliminar tablas, vistas u objetos
Alter: Cambiar la estructura de tablas (agregar columnas, modificar tipos)
Trigger: Crear o eliminar triggers sobre una tabla */