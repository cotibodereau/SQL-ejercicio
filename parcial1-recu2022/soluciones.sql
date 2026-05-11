USE bicyclestores;

/* 1. Crear la tabla `stocks` que almacena la información de inventario, es decir, la
cantidad de un producto en particular en una store específica, deberá constar
con los siguientes campos:
a. `quantity`: representa la cantidad de un producto
Tener en cuenta a la hora de elegir los tipos de datos que sean lo más eficientes
posibles. Además, deberán coordinar con los valores que se definen en el
archivo `data_stocks.sql` */

CREATE TABLE IF NOT EXISTS stocks(
    store_id INT NOT NULL PRIMARY KEY,
    product_id INT NOT NULL,
    quantity INT UNSIGNED DEFAULT 0,
    FOREIGN KEY (store_id) REFERENCES stores (store_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

/* 2. Listar los precios de lista máximos y mínimos en cada categoría retornando
solamente aquellas categorías que tiene el precio de lista máximo superior a
5000 o el precio de lista mínimo inferior a 400. */

SELECT c.category_name, c.category_id, MAX(p.list_price) AS max_list_price, MIN(p.list_price) AS min_list_price
FROM categories c
JOIN products p ON p.category_id = c.category_id
GROUP BY c.category_name, c.category_id
HAVING max_list_price > 5000 OR min_list_price < 400;

/* 3. Crear un procedimiento `add_product_stock_to_store2` que tomará un
nombre de store, un nombre de producto y una cantidad entera donde
actualizará la cantidad del producto en la store especificada (i.e., solo sumará el
valor de entrada al valor corriente en la tabla `stocks`). */

DELIMITER $$

CREATE PROCEDURE add_product_stock_to_store2 (
    IN p_store_name VARCHAR(50),
    IN p_product_name VARCHAR(50),
    IN p_cant_prod INT
)
BEGIN
    DECLARE v_store_id INT;
    DECLARE v_product_id INT;

    -- Obtener los IDs a partir de los nombres
    SELECT store_id INTO v_store_id 
    FROM stores 
    WHERE store_name = p_store_name
    LIMIT 1;

    SELECT product_id INTO v_product_id 
    FROM products 
    WHERE product_name = p_product_name
    LIMIT 1;

    -- Verificar si ya existe el registro en stocks
    IF EXISTS (
        SELECT 1 FROM stocks 
        WHERE store_id = v_store_id AND product_id = v_product_id
    ) THEN
        -- Si existe, actualiza sumando la cantidad
        UPDATE stocks
        SET quantity = quantity + p_cant_prod
        WHERE store_id = v_store_id AND product_id = v_product_id;
    ELSE
        -- Si no existe, inserta nuevo registro
        INSERT INTO stocks (store_id, product_id, quantity)
        VALUES (v_store_id, v_product_id, p_cant_prod);
    END IF;
END$$

DELIMITER ;

/* para probar: 
SELECT store_id, store_name
FROM stores;

CALL add_product_stock_to_store2('Santa Cruz Bikes', 'Trek 820 - 2016', 10);

SELECT s.store_id, st.store_name, s.product_id, p.product_name, s.quantity
FROM stocks s
JOIN stores st ON s.store_id = st.store_id
JOIN products p ON s.product_id = p.product_id
WHERE st.store_name = 'Santa Cruz Bikes'
  AND p.product_name = 'Trek 820 - 2016'; */

/* 4. Crear un trigger llamado `decrease_product_stock_on_store2` que
decrementará el valor del campo `quantity` de la tabla `stocks` con el valor
del campo `quantity` de la tabla `order_items`.
El trigger se ejecutará luego de un `INSERT` en la tabla `order_items` y deberá
actualizar el valor en la tabla `stocks` de acuerdo al valor correspondiente.*/

DELIMITER $$

CREATE TRIGGER `decrease_product_stock_on_store2`
AFTER INSERT
ON `order_items`
FOR EACH ROW
BEGIN
    DECLARE v_store_id INT;

    -- Buscar la tienda asociada al pedido
    SELECT store_id INTO v_store_id
    FROM orders
    WHERE order_id = NEW.order_id;

    -- Actualizar el stock del producto en esa tienda
    UPDATE `stocks`
    SET quantity = quantity - NEW.quantity
    WHERE store_id = v_store_id
      AND product_id = NEW.product_id;
END$$

DELIMITER ;

/* 5. Devuelva el precio de lista promedio por brand para todos los productos con
modelo de año (`model_year`) entre 2016 y 2018.*/

SELECT b.brand_name, AVG(p.list_price) AS prom_list_price
FROM brands b 
JOIN products p ON p.brand_id = b.brand_id
WHERE p.model_year BETWEEN 2016 AND 2018
GROUP BY b.brand_name
ORDER BY prom_list_price;

/* 6. Liste el número de productos y ventas para cada categoría de producto.
Tener en cuenta que una venta (`orders` table) es completada cuando la
columna `order_status` = 4. */

SELECT c.category_name, COUNT(DISTINCT p.product_id) AS num_prod, COUNT(DISTINCT oi.order_id) AS num_vent
FROM categories c
JOIN products p ON p.category_id = c.category_id
JOIN order_items oi ON oi.product_id = p.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status = 4
GROUP BY c.category_name;

/* 7. Crear el rol `human_care_dept` y asignarle permisos de creación sobre la tabla
`staffs` y permiso de actualización sobre la columna `active` de la tabla
`staffs`.*/

CREATE ROLE `human_care_dept`;

GRANT INSERT ON bicyclestores.staffs
TO `human_care_dept`;

GRANT UPDATE (`active`) ON bicyclestores.staffs
TO `human_care_dept`;
