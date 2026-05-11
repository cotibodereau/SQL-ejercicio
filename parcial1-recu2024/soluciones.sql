USE airbnb_like_db;

-- 1) Obtener los usuarios que han gastado más en reservas

SELECT u.name, py.user_id, SUM(py.amount) AS sum_reservas FROM payments py 
JOIN users u ON py.user_id = u.id
GROUP BY py.user_id
ORDER BY sum_reservas DESC
LIMIT 10;

-- 2) Obtener las 10 propiedades con el mayor ingreso total por reservas

SELECT p.id, p.name, SUM(b.total_price) AS ingreso_reservas FROM properties p
JOIN bookings b ON b.property_id = p.id
GROUP BY p.id, p.name 
ORDER BY ingreso_reservas DESC
LIMIT 10;

-- 3) Crear un trigger para registrar automáticamente reseñas negativas en la tabla de
-- mensajes. Es decir, el owner recibe un mensaje al obtener un review menor o igual a 2.

DELIMITER $$

CREATE TRIGGER resenias_negat 
AFTER INSERT ON reviews 
FOR EACH ROW
BEGIN 
  IF NEW.rating <= 2 THEN
     INSERT INTO messages (sender_id, receiver_id, property_id, content, sent_at)
     SELECT NEW.user_id, p.owner_id , NEW.property_id , 'review menor a 3', NOW()
     FROM properties p
     WHERE p.id = NEW.property_id;
  END IF;
END$$

DELIMITER ;

-- 4)
DROP PROCEDURE IF EXISTS process_payment;

DELIMITER $$

CREATE PROCEDURE process_payment (
    IN input_booking_id INT,
    IN input_user_id INT,
    IN input_amount DECIMAL(10,2),
    IN input_payment_method VARCHAR(50)
)
BEGIN 
  IF (EXISTS
            (SELECT 1
            FROM bookings b
            WHERE b.id = input_booking_id
            AND b.user_id = input_user_id
            AND b.status = 'confirmed')
  ) THEN 
        INSERT INTO payments (
            booking_id, user_id, amount, payment_method, payment_date, status)
        VALUES (input_booking_id, input_user_id, input_amount, input_payment_method, NOW(), 'paid');
        UPDATE bookings
        SET status = 'paid'
        WHERE id = input_booking_id;
  END IF;
END$$

DELIMITER ;

/* Crear un procedimiento Crear un procedimiento llamado process_payment que:
Reciba los siguientes parámetros:
input_booking_id (INT): El ID de la reserva.
input_user_id (INT): El ID del usuario que realiza el pago.
input_amount (NUMERIC): El monto del pago.
input_payment_method (VARCHAR): El método de pago utilizado (por ejemplo,"creditcard")
Requisitos: verificar si la reserva asociada existe y está en estado confirmed. Insertar
un nuevo registro en la tabla payments. Actualizar el estado de la reserva a paid.
No es necesario manejar errores ni transacciones en este procedimiento. */