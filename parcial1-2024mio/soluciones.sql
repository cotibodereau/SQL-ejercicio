USE airbnb_like_db;

-- 1) Listar las 7 propiedades con la mayor cantidad de reviews en el anio 2024.

SELECT p.id, p.name, COUNT(r.id) AS suma_rev
FROM reviews r
JOIN properties p ON r.property_id = p.id
AND YEAR(r.created_at) = 2024
GROUP BY p.id, p.name
ORDER BY suma_rev DESC
LIMIT 7;

-- 2) Obtener los ingresos por reservas de cada propiedad.
-- Ayuda: hay un campo ‘price per night’ en la tabla de ‘properties’ donde los
-- ingresos totales se computan sumando la cantidad de noches reservadas para cada
-- reserva multiplicado por el precio por noche.

SELECT p.id, p.name, SUM(DATEDIFF(b.check_out, b.check_in) * p.price_per_night) AS ingresos_reser
FROM bookings b 
JOIN properties p ON b.property_id = p.id
GROUP BY p.id, p.name
ORDER BY ingresos_reser DESC;

-- 3) Listar los principales usuarios segun los pagos totales.
-- Esta consulta calcula los pagos (otales realizado por cada usuario y enumera los
-- principales 10 usuarios segn la suma de sus pagos.

SELECT u.id, u.name, SUM(py.amount) AS suma_pagos
FROM payments py 
JOIN users u ON py.user_id = u.id 
GROUP BY u.id, u.name
ORDER BY suma_pagos DESC
LIMIT 10;

-- 4) Crear un trigger notity_host_after_booking que notifica al anfitrion sobre una nueva
-- reserva. Es decir, cuando se realiza una reserva, notifique al anfitrion de la propiedad
-- mediante un mensaje.

DELIMITER $$

CREATE TRIGGER notity_host_after_booking 
AFTER INSERT
ON bookings FOR EACH ROW
BEGIN 
     INSERT INTO messages (sender_id, receiver_id, property_id, content, sent_at)
     SELECT (NEW.user_id, p.owner_id, NEW.property_id, 'nueva reserva', NOW())
     FROM properties p 
     WHERE p.id = NEW.property_id;
END$$

DELIMITER ;

-- 5) Crear un procedimiento add_new_book para agregar una nueva reserva.
-- Este procedimiento agrega una nueva reserva para un usuario, segun el 1D de la
-- propiedad, el ID del usuario y las fechas de entrada y salida. Verifica si la propiedad
-- esta disponible durante las fechas especificadas antes de insertar la reserva

DELIMITER $$

CREATE PROCEDURE add_new_book (IN p_user_id INT,
                               IN p_prop_id INT,
                               IN p_chk_in DATE,
                               IN p_chk_out DATE)
BEGIN
  IF(EXISTS
          (SELECT 1 FROM property_availability pa
           WHERE pa.property_id = p_prop_id
           AND pa.status = 'available'
           AND p_chk_in BETWEEN pa.available_from AND pa.available_to
           AND p_chk_out BETWEEN pa.available_from AND pa.available_to)
  )THEN
        INSERT INTO bookings (property_id, user_id, check_in, check_out, total_price, created_at)
        VALUES (p_prop_id, p_user_id, p_chk_in, p_chk_out, 0, NOW());
  END IF;
END$$

DELIMITER ;

-- 6) Crear el rol “admin” y asignarle permisos de creacion sobre Ia tabla ‘properties’ y
-- permiso de actualizacion sobre la columna ‘status de la tabla
-- “property availability"

CREATE ROLE 'admin';
GRANT CREATE ON airbnb_like_db.properties TO 'admin';
GRANT UPDATE ('status') ON airbnb_like_db.property_availability TO 'admin'; 