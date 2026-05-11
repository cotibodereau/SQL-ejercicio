USE `videogames`;

-- 1)

CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user INT NOT NULL,
    game INT NOT NULL,
    rating DECIMAL(2,1) NOT NULL,
    comment VARCHAR(250),
    CONSTRAINT fk_review_user FOREIGN KEY (user) REFERENCES user(id),
    CONSTRAINT fk_review_game FOREIGN KEY (game) REFERENCES game(id),
    UNIQUE KEY (user,game)
);

-- 2)

DELETE FROM reviews r
WHERE r.comment IS NULL;

ALTER TABLE reviews 
MODIFY comment VARCHAR(250) NOT NULL;

-- 3) 

WITH avg_rating_genre AS (
    SELECT ge.name, ge.id , AVG(r.rating) AS avg_rating FROM reviews r
    JOIN game ga ON r.game = ga.id 
    JOIN game_genres gg ON ga.id = gg.game
    JOIN genre ge ON gg.game = ge.id 
    GROUP BY ge.id, ge.name
)
SELECT name, avg_rating FROM avg_rating_genre
WHERE avg_rating = (SELECT MAX(avg_rating) FROM avg_rating_genre)
   OR avg_rating = (SELECT MIN(avg_rating) FROM avg_rating_genre);

-- 4)

ALTER TABLE user
ADD COLUMN number_of_reviews INT NOT NULL DEFAULT 0;

-- 5)

DELIMITER $$

CREATE PROCEDURE set_user_number_of_reviews(IN p_user VARCHAR(100))
BEGIN 
  DECLARE v_user_id INT;
  DECLARE v_review_count INT;

  SELECT id INTO v_user_id FROM user
  WHERE username = p_user;

  SELECT COUNT(*) INTO v_review_count FROM reviews
  WHERE id = v_user_id;
END$$

DELIMITER ;

-- 6) 

-- a) 

DELIMITER $$

CREATE TRIGGER increase_number_of_reviews
AFTER INSERT ON reviews 
FOR EACH ROW
BEGIN 
 UPDATE user
 SET number_of_reviews = number_of_reviews + 1
 WHERE id = NEW.user;
END$$

DELIMITER ;

-- b)

DELIMITER $$

CREATE TRIGGER decrease_number_of_reviews
AFTER DELETE ON reviews 
FOR EACH ROW
BEGIN 
 UPDATE user
 SET number_of_reviews = number_of_reviews - 1
 WHERE id = OLD.user;
END$$

DELIMITER ;

-- 7)

SELECT co.name, AVG(r.rating) AS avg_rating FROM reviews r
JOIN game g ON r.game = g.id
JOIN developers d ON g.id = d.game
JOIN company co ON d.developer = co.id
GROUP BY co.name, co.id
HAVING COUNT(DISTINCT g.id) >= 50
ORDER BY avg_rating DESC
LIMIT 5;

-- 8) 

DROP ROLE IF EXISTS moderator;
CREATE ROLE `moderator`;
GRANT DELETE ON videogames.reviews TO `moderator`;
GRANT UPDATE (comment) ON videogames.reviews TO `moderator`;

/*
1. Crear la tabla `reviews` que tendrá los reviews hechos por los usuarios de distintos
juegos, deberá constar con los siguientes campos:
    a. `user`: Usuario que hizo la review. Debe estar asociado a un usuario
existente.
    b. `game`: Juego al que corresponde la review. Debe estar asociado a un juego
existente.
    c. `rating`: Rating asignado. Es un valor de punto fijo asignado al rating de la
review. El valor puede estar entre 0 y 5 y puede tener 1 valor decimal. No
debe ser nulo.
    d. `comment`: Es un texto, que puede ser nulo, de un máximo de 250 caracteres.
Un usuario sólo puede hacer 1 review por juego, por lo que deberán asegurar
unicidad. Tener en cuenta a la hora de elegir los tipos de datos que sean lo más
eficientes posibles. Además, deberán coordinar con los valores que se definen en el
archivo `reviews.sql`, que deberán cargar mediante el siguiente comando:
mysql -h <host> -u <user> -p<password> < reviews.sql
2. Eliminar de la tabla `reviews` todas aquellas filas cuyo campo `comment` sea nulo y
modificar la tabla `reviews` de manera que no acepte valores nulos en el campo
`comment`.
3. Devolver el nombre y el rating promedio del género con mayor rating promedio y
del género con menor rating promedio de acuerdo a los ratings de los reviews de
juegos de cada género. Deberán realizar una sóla consulta para dicha tarea.
4. Agregar una columna a la tabla `user` llamada `number_of_reviews` que deberá
ser un entero. La columna deberá tener por defecto el valor 0 y no podrá ser nula.
5. Crear un procedimiento `set_user_number_of_reviews` que tomará un nombre
de usuario y actualizará el valor `number_of_reviews` de acuerdo a la cantidad de
reviews hechos por dicho usuario.
6. Crear dos triggers:
a. Un trigger llamado `increase_number_of_reviews` que incrementará en 1
el valor del campo `number_of_reviews` de la tabla `user`.
b. Un trigger llamado `decrease_number_of_reviews` que decrementará en
1 el valor del campo `number_of_reviews` de la tabla `user`.
El primer trigger se ejecutará luego de un `INSERT` en la tabla `reviews` y deberá
actualizar el valor en la tabla `user` de acuerdo al valor introducido (i.e. sólo
aumentará en 1 el valor de `number_of_reviews` para el usuario que hizo la
review). Análogamente, el segundo trigger se ejecutará luego de un `DELETE` en la
tabla `reviews` y sólo actualizará el valor en `user` correspondiente.
7. Devolver el nombre y el rating promedio de las 5 compañías desarrolladoras (i.e.
pertenecientes a la tabla `developers`) con mayor rating promedio, entre aquellas
compañías que hayan desarrollado un mínimo de 50 juegos.
8. Crear el rol `moderator` y asignarle permisos de eliminación sobre la tabla
`reviews` y permiso de actualización sobre la columna `comment` de la tabla
`reviews`.
*/