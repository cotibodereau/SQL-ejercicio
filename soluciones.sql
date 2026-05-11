-- Constanza Fernandez Bodereau

USE northwind;

-- 1. Listar los 10 productos más vendidos (por cantidad total).
SELECT p.ProductName, SUM(od.Quantity) AS cantidad_vendida
FROM Products p 
JOIN `Order Details` od ON od.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY cantidad_vendida DESC
LIMIT 10;

-- 2. Listar los empleados junto a la cantidad total de órdenes que gestionaron (ordenado)

SELECT e.EmployeeID, e.FirstName, e.LastName, COUNT(o.OrderID) AS ordenes_gestionadas
FROM Employees e 
JOIN Orders o ON o.EmployeeID = e.EmployeeID
GROUP BY e.EmployeeID, e.FirstName, e.LastName
ORDER BY ordenes_gestionadas DESC;

-- 3. Monto total facturado por cada cliente

SELECT c.CustomerID, c.ContactName, (SUM(od.UnitPrice * od.Quantity * (1 - od.Discount))) AS total_facturado
FROM `Order Details` od 
JOIN Orders o ON o.OrderID = od.OrderID
JOIN Customers c ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.ContactName
ORDER BY total_facturado DESC;

/* 4. Crear un trigger que registre automáticamente el país en Orders (ShipCountry) según
el cliente, en otras palabras, cuando se crea una orden, copiar el país del cliente
antes de de insertar la orden. */

DELIMITER $$

CREATE TRIGGER register_country
BEFORE INSERT 
ON Orders FOR EACH ROW
BEGIN 
    UPDATE Orders 
    SET ShipCountry = NEW.ShipCountry
    WHERE OrderID = NEW.OrderID;
END$$

DELIMITER ;

/* 5. Crear un rol llamado analyst y otorgarle los siguientes permisos:
● Select en todas las tablas
● Permiso para crear vistas */

CREATE ROLE `analyst`;

USE northwind;
GRANT SELECT ON Shippers TO `analyst`;
GRANT SELECT ON Employees TO `analyst`;
GRANT SELECT ON Orders TO `analyst`;
GRANT SELECT ON Customers TO `analyst`;
GRANT SELECT ON CustomerDemographics TO `analyst`;
GRANT SELECT ON CustomerCustomerDemo TO `analyst`;
GRANT SELECT ON `Order Details` TO `analyst`;
GRANT SELECT ON EmployeeTerritories TO `analyst`;
GRANT SELECT ON Products TO `analyst`;
GRANT SELECT ON Territories TO `analyst`;
GRANT SELECT ON Region TO `analyst`;
GRANT SELECT ON Categories TO `analyst`;
GRANT SELECT ON Suppliers TO `analyst`;

GRANT CREATE ON northwind TO `analyst`; -- para crear vistas, tablas..

