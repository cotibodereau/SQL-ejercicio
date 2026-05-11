USE airbnb_like_db

-- 1)

SELECT p.id, p.name, COUNT(r.id) AS reviews_2024 FROM properties p
JOIN reviews r ON r.property_id = p.id
AND YEAR(r.created_at) = 2024
GROUP BY p.id, p.name
ORDER By reviews_2024 DESC
LIMIT 7;

-- 2)

SELECT p.id, p.name,
       SUM(DATEDIFF(b.check_out,b.check_in) * p.price_per_night) AS total_ingreso
FROM bookings b 
JOIN properties p ON p.id = b.property_id
GROUP BY p.id, p.name
ORDER BY total_ingreso DESC;

-- 3) 

SELECT u.* , SUM(py.amount) AS pagos_totales FROM users u
JOIN payments py ON py.user_id = u.id
GROUP BY u.id
ORDER BY pagos_totales DESC
LIMIT 10;

-- 4) 

DELIMITER $$

CREATE TRIGGER notify_host_after_booking 
AFTER INSERT ON bookings 
FOR EACH ROW 
BEGIN 
     INSERT INTO messages (sender_id, receiver_id, property_id, content, sent_at)
     SELECT new.user_id, p.owner_id, new.property_id,
            'Este usuario creo una reserva',
            NOW()
     FROM properties p 
     WHERE p.id = new.property_id;
END $$
DELIMITER ;

-- 5)

DELIMITER $$

CREATE PROCEDURE add_new_booking (
    IN prop_id INT,
    IN usu_id INT,
    IN chk_in DATE,
    IN chk_out DATE
)
BEGIN
  IF (EXISTS
            (SELECT 1
            FROM property_availability pa
            WHERE pa.property_id = prop_id
            AND pa.`status` = 'available'
            AND chk_in BETWEEN pa.available_from AND pa.available_to
            AND chk_out BETWEEN pa.available_from AND pa.available_to)
  ) THEN
        INSERT INTO bookings (
            property_id, user_id, check_in, check_out, total_price, created_at)
        VALUES (prop_id, usu_id, chk_in, chk_out, 0, NOW());
  END IF;
END $$

DELIMITER ;

-- 6) 

CREATE ROLE `admin`;
GRANT CREATE ON airbnb_like_db.properties TO `admin`;
GRANT UPDATE (`status`) ON airbnb_like_db.property_availability TO `admin`;

-- 7) 

START TRANSACTION;
 UPDATE reviews
 SET comment = 'bad'
 WHERE rating = 1;
COMMIT;

-- La propiedad de Durabilidad de ACID no se contradice porque
-- no significa que los datos originales sean inmutables,
-- sino que los efectos de una transacción confirmada (COMMIT)
-- son permanentes y no se pierden ante fallos del sistema.

/* 
1. Listar las 7 propiedades con la mayor cantidad de reviews en el año 2024.
2. Obtener los ingresos por reservas de cada propiedad.
Esta consulta debe calcular los ingresos totales generados por cada propiedad.
Ayuda: hay un campo price_per_night en la tabla de properties donde los
ingresos totales se computan sumando la cantidad de noches reservadas para cada
reserva multiplicado por el precio por noche.
3. Listar los principales usuarios según los pagos totales.
Esta consulta calcula los pagos totales realizados por cada usuario y enumera los
principales 10 usuarios según la suma de sus pagos.
4. Crear un trigger notify_host_after_booking que notifica al anfitrión sobre una nueva
reserva. Es decir, cuando se realiza una reserva, notifique al anfitrión de la propiedad
mediante un mensaje.
5. Crear un procedimiento add_new_booking para agregar una nueva reserva.
Este procedimiento agrega una nueva reserva para un usuario, según el ID de la
propiedad, el ID del usuario y las fechas de entrada y salida. Verifica si la propiedad
está disponible durante las fechas especificadas antes de insertar la reserva.
6. Crear el rol admin y asignarle permisos de creación sobre la tabla properties y
permiso de actualización sobre la columna status de la tabla
property_availability .
7. Si ejecuto eso, Se va a asignar como comentario "bad" a todos los reviews con rating=1.
¿Por qué esto no contradice la propiedad de Durabilidad de ACID en las transacciones,
ya que modifico los datos contenidos en la tabla reviews, cuando ya fueron cargados al
comienzo del parcial?
*/ 

