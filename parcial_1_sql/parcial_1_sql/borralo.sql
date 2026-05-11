-- 1) Listar los 5 clientes que más ingresos han generado a lo largo del tiempo.

SELECT c.CustomerID, SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS ingresos
FROM Customers c 
JOIN Orders o ON o.CustomerID = c.CustomerID
JOIN `Order Details` od ON od.OrderID = o.order_id
GROUP BY c.CustomerID
ORDER BY ingresos DESC
LIMIT 5;

-- 2) Listar cada producto con sus ventas totales, agrupados por categoría.

SELECT p.ProductName, ca.CategoryName, SUM(od.Quantity) AS ventas_tot_cat
FROM Categories ca
JOIN Products p ON p.CategoryID = ca.CategoryID
JOIN `Order Details` od ON od.ProductID = p.ProductID
JOIN  Orders o ON o.OrderID = od.OrderID
GROUP BY p.ProductName, ca.CategoryName
ORDER BY ventas_tot_cat DESC;
 
-- 3) Calcular el total de ventas para cada categoría.

SELECT ca.CategoryName, SUM(od.Quantity) AS ventas_tot_cat2
FROM Categories ca
JOIN Products p ON p.CategoryID = ca.CategoryID
JOIN `Order Details` od ON od.ProductID = p.ProductID
JOIN  Orders o ON o.OrderID = od.OrderID
GROUP BY ca.CategoryName
ORDER BY ventas_tot_cat2 DESC;
 
-- 4)​ Crear una vista que liste los empleados con más ventas por cada año, mostrando
-- empleado, año y total de ventas. Ordenar el resultado por año ascendente.

CREATE VIEW empl_mas_vent2 AS
SELECT v.EmployeeID, v.anio, v.ventas_empl
FROM(
    SELECT e.EmployeeID, SUM(od.Quantity) AS ventas_empl, YEAR(o.OrderDate) AS anio
    FROM Employees e 
    JOIN Orders o ON o.EmployeeID = e.EmployeeID
    JOIN `Order Details` od ON od.OrderID = o.OrderID
    GROUP BY e.EmployeeID, anio
) AS v
JOIN (
    SELECT anio, MAX(ventas_empl) AS max_ventas
    FROM (
        SELECT YEAR(o.OrderDate) AS anio, SUM(od.Quantity) AS ventas_empl
        FROM Orders o 
        JOIN `Order Details` od ON od.OrderID = o.OrderID
        GROUP BY YEAR(o.OrderDate), o.EmployeeID
    ) AS t 
    GROUP BY anio
) AS m
ON v.anio = m.anio 
AND v.ventas_empl = m.max_ventas
ORDER BY v.anio;

