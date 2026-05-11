-- 1)

USE classicmodels

SELECT off.officeCode, COUNT(e.employeeNumber) AS cant_empl
FROM offices off
JOIN employees e ON off.officeCode = e.officeCode
GROUP BY off.officeCode
ORDER BY cant_empl DESC
LIMIT 1;

-- 2) 

SELECT off.officeCode, COUNT(ord.orderNumber) AS total_ordenes
FROM offices off
JOIN employees e ON off.officeCode = e.officeCode
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
JOIN orders ord ON c.customerNumber = ord.customerNumber
GROUP BY off.officeCode
ORDER BY total_ordenes DESC
LIMIT 1;


SELECT AVG(total_ordenes) AS prom_ord_xofi
FROM (
  SELECT off.officeCode, COUNT(ord.orderNumber) AS total_ordenes
  FROM offices off
  JOIN employees e ON off.officeCode = e.officeCode
  JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
  JOIN orders ord ON c.customerNumber = ord.customerNumber
  GROUP BY off.officeCode
) t;

-- 3)

SELECT YEAR(paymentDate) AS anio,
       MONTH(paymentDate) AS mes,
       AVG(amount) AS prom_pago,
       MAX(amount) AS max_pago,
       MIN(amount) AS min_pago
FROM payments
GROUP BY anio, mes
ORDER BY anio, mes;

-- 4)

DELIMITER $$

CREATE PROCEDURE UpdateCredit (
    IN p_customerNumber INT, -- id del cliente
    IN p_newCreditLimit DECIMAL(10,2) -- nuevo limite
)
BEGIN
 UPDATE customers
 SET creditLimit = p_newCreditLimit
 WHERE customerNumber = p_customerNumber;
END$$

DELIMITER ;

-- 5)

CREATE VIEW premium_customers AS 
SELECT c.customerName, c.city, SUM(py.amount) AS total_gastado
FROM customers c 
JOIN payments py ON c.customerNumber = py.customerNumber
GROUP BY c.customerName
ORDER BY total_gastado DESC
LIMIT 10;

-- para usarla SELECT * FROM premium_customers;

-- 6) 

DELIMITER $$

CREATE FUNCTION employeeOfTheMonth(p_year INT, p_month INT)
RETURNS varchar(100)
DETERMINISTIC
BEGIN
  DECLARE v_fullname VARCHAR(100);
  SELECT CONCAT(e.firstName, ' ', e.lastName)
  INTO v_fullname FROM employees e 
  JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
  JOIN orders ord ON c.customerNumber = ord.customerNumber
  WHERE YEAR(ord.orderDate) = p_year AND MONTH(ord.orderDate) = p_month
  GROUP BY e.employeeNumber
  ORDER BY COUNT(ord.orderNumber) DESC
  LIMIT 1;
  RETURN v_fullname;
END$$

DELIMITER ;

-- 7) 

CREATE TABLE IF NOT EXISTS ProductRefillment (
    refillmentID INT AUTO_INCREMENT PRIMARY KEY,
    productCode VARCHAR(15) NOT NULL,
    orderDate DATE NOT NULL,
    quantity INT NOT NULL,
    CONSTRAINT fk_prod_refill 
    FOREIGN KEY (productCode) REFERENCES products(productCode)
);

-- 8) 

DELIMITER $$

CREATE TRIGGER RestockProduct 
AFTER INSERT ON orderdetails FOR EACH ROW
BEGIN
  DECLARE v_stock INT;
  -- obtengo stock actual del producto
  SELECT quantityInStock INTO v_stock FROM products
  WHERE productCode = new.productCode;

  -- verificamos si el stock baja de 10
  IF (v_stock - new.quantityOrdered) < 10 THEN 
      INSERT INTO ProductRefillment (productCode, orderDate, quantity)
      VALUES (new.productCode, CURDATE(), 10);
  END IF;
END$$

DELIMITER ;

-- 9)

CREATE ROLE Empleado;
GRANT SELECT ON classicmodels.* TO Empleado; -- permiso lectura
GRANT CREATE VIEW ON classicmodels.* TO Empleado; -- permiso vistas

/* 
1) Devuelva la oficina con mayor número de empleados.
2) ¿Cuál es el promedio de órdenes hechas por oficina?, 
   ¿Qué oficina vendió la mayor cantidad de productos?
3) Devolver el valor promedio, máximo y mínimo de pagos que se hacen por mes.
4) Crear un procedimiento "Update Credit" en donde se modifique el límite 
   de crédito de un cliente con un valor pasado por parámetro.
5) Cree una vista "Premium Customers" que devuelva el top 10 de clientes que 
   más dinero han gastado en la plataforma. La vista deberá devolver el nombre 
   del cliente, la ciudad y el total gastado por ese cliente en la plataforma.
6) Cree una función "employee of the month" que tome un mes y un año y devuelve
   el empleado (nombre y apellido) cuyos clientes hayan efectuado la mayor 
   cantidad de órdenes en ese mes.
7) Crear una nueva tabla "Product Refillment".Deberá tener relación varios-uno 
   con "products" y campos: `refillmentID`, `productCode`, `orderDate`, `quantity`.
8) Definir un trigger "Restock Product" que esté pendiente de los cambios 
   efectuados en `orderdetails` y cada vez que se agregue una nueva orden 
   revise la cantidad de productos pedidos (`quantityOrdered`) y compare con la 
   cantidad en stock (`quantityInStock`) y si es menor a 10 genere un pedido en 
   la tabla "Product Refillment" por 10 nuevos productos.
9) Crear un rol "Empleado" en la BD que establezca accesos de lectura a todas 
   las tablas y accesos de creación de vistas.
*/
