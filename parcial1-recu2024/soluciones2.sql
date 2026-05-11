USE airbnb_like;

-- 1) Obtener los usuarios que han gastado más en reservas

SELECT u.id, u.name, SUM(pay.amount) AS gasto_reservas
FROM users u 
JOIN payments pay ON pay.user_id = u.id
GROUP BY u.id, u.name
ORDER BY gasto_reservas DESC
LIMIT 10;

-- 2) Obtener las 10 propiedades con el mayor ingreso total por reservas

SELECT pro.id, pro.name, SUM(b.total_price) AS suma_totales
FROM properties pro
JOIN bookings b ON b.property_id = pro.id
WHERE b.status = 'confirmed'
GROUP BY pro.id, pro.name
ORDER BY suma_totales DESC
LIMIT 10;

-- 3) Crear un trigger para registrar automáticamente reseñas negativas en la tabla de
-- mensajes. Es decir, el owner recibe un mensaje al obtener un review menor o igual a 2.

DELIMITER $$

CREATE TRIGGER `notify_negative_review`
AFTER INSERT
ON `reviews`
FOR EACH ROW
BEGIN
    DECLARE v_owner_id INT;

    -- Obtener el dueño de la propiedad
    SELECT owner_id INTO v_owner_id
    FROM properties
    WHERE id = NEW.property_id;

    -- Si la reseña es negativa (rating <= 2), enviar mensaje al owner
    IF NEW.rating <= 2 THEN
        INSERT INTO messages (sender_id, receiver_id, property_id, content)
        VALUES (NEW.user_id, v_owner_id, NEW.property_id, 'reseña negativa');
    END IF;
END$$

DELIMITER ;

/* 4) Crear un proc llamado process_payment que reciba los prox parámetros:
input_booking_id (INT): El ID de la reserva.
input_user_id (INT): El ID del usuario que realiza el pago.
input_amount (NUMERIC): El monto del pago.
input_payment_method (VARCHAR): El método de pago utilizado (ejemplo,"creditcard")
Requisitos: verificar si la reserva asociada existe y está en estado confirmed. Insertar
un nuevo registro en la tabla payments. Actualizar el estado de la reserva a paid.
No es necesario manejar errores ni transacciones en este procedimiento. */

DELIMITER $$

CREATE PROCEDURE process_payment (
    IN input_booking_id INT,
    IN input_user_id INT,
    IN input_amount DECIMAL(10,2),
    IN input_payment_method VARCHAR(50)
)
BEGIN
    DECLARE v_status VARCHAR(50);
    
    SELECT status INTO v_status
    FROM payments
    WHERE id = input_booking_id
    LIMIT 1;

    IF v_status = 'confirmed' THEN
        -- Insertar el pago
        INSERT INTO payments (booking_id, user_id, amount, payment_method, payment_date, status)
        VALUES (input_booking_id, input_user_id, input_amount, input_payment_method, NOW(), 'completed');

        -- Actualizar estado de la reserva a "paid"
        UPDATE bookings
        SET status = 'paid'
        WHERE id = input_booking_id;
    END IF;
END$$

DELIMITER ;

/* para probar:
CALL process_payment(1302, 1737, 1200.00, 'credit_card');

SELECT * FROM payments WHERE booking_id = 1302;
+------+------------+---------+--------+----------------+---------------------+-----------+
| id   | booking_id | user_id | amount | payment_method | payment_date        | status    |
+------+------------+---------+--------+----------------+---------------------+-----------+
| 1091 |       1302 |    1824 | 976.00 | credit_card    | 2024-10-02 16:24:46 | completed |
+------+------------+---------+--------+----------------+---------------------+-----------+

SELECT id, status FROM bookings WHERE id = 1302;
+------+-----------+
| id   | status    |
+------+-----------+
| 1302 | confirmed |
+------+-----------+ */ 

