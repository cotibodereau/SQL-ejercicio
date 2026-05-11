USE olympics;

/* 1. Listar todas las ciudades sede de los juegos olímpicos de verano junto con su año,
de más reciente a menos reciente (1p)*/

SELECT cy.city_name, g.id, g.games_year, g.season
FROM city cy
JOIN games_city gcy ON gcy.city_id = cy.id
JOIN games g ON g.id = gcy.games_id
WHERE g.season = 'summer'
GROUP BY cy.city_name, g.id, g.games_year, g.season
ORDER BY g.games_year DESC;

/* 2. Obtener el ranking de los 10 países con más medallas de oro en fútbol (1.5p)*/

SELECT n.region_name, COUNT(*) AS oro_futbol
FROM noc_region n
JOIN person_region pr ON pr.region_id = n.id
JOIN person p ON p.id = pr.person_id
JOIN games_competitor gc ON gc.person_id = p.id
JOIN competitor_event ce ON ce.competitor_id = gc.id
JOIN medal m ON m.id = ce.medal_id
JOIN `event` e ON e.id = ce.event_id
JOIN sport s ON s.id = e.sport_id
WHERE LOWER(s.sport_name) = 'football' -- compara en minusculas
  AND LOWER(m.medal_name) = 'gold'
GROUP BY n.region_name
ORDER BY oro_futbol DESC
LIMIT 10;

/* 3. Listar con la misma query el país con más participaciones y el país con menos
participaciones en los juegos olímpicos (2p)*/ 

(
  SELECT 
    n.region_name,
    COUNT(gc.id) AS total_participaciones
  FROM noc_region n
  JOIN person_region pr ON pr.region_id = n.id
  JOIN person p ON p.id = pr.person_id
  JOIN games_competitor gc ON gc.person_id = p.id
  GROUP BY n.region_name
  ORDER BY total_participaciones DESC
  LIMIT 1
)
UNION
( SELECT 
    n.region_name,
    COUNT(gc.id) AS total_participaciones
  FROM noc_region n
  JOIN person_region pr ON pr.region_id = n.id
  JOIN person p ON p.id = pr.person_id
  JOIN games_competitor gc ON gc.person_id = p.id
  GROUP BY n.region_name
  ORDER BY total_participaciones ASC
  LIMIT 1
);

/*4. Crear una vista en la que se muestren entradas del tipo (país, deporte, medallas de
oro, medallas de plata, medallas de bronce, participaciones sin medallas) para cada
país y deporte (2.5p)*/

CREATE VIEW v_pais_deporte_medallas2 AS
SELECT n.region_name AS pais ,s.sport_name AS deporte ,
  SUM(m.medal_name = 'Gold')   AS oro,
  SUM(m.medal_name = 'Silver') AS plata,
  SUM(m.medal_name = 'Bronze') AS bronce,
  SUM(m.medal_name IS NULL)    AS sin_medalla
FROM noc_region n
JOIN person_region pr ON pr.region_id = n.id
JOIN person p ON p.id = pr.person_id
JOIN games_competitor gc ON gc.person_id = p.id
JOIN competitor_event ce ON ce.competitor_id = gc.id
JOIN `event` e ON e.id = ce.event_id
JOIN sport s ON s.id = e.sport_id
LEFT JOIN medal m ON m.id = ce.medal_id
GROUP BY pais, deporte;

/* probar:
SHOW FULL TABLES IN olympics WHERE TABLE_TYPE = 'VIEW';

SELECT * FROM v_pais_deporte_medallas2 ORDER BY pais, deporte; */

/*5. Crear un procedimiento que reciba como parámetro el nombre de un país y
devuelva la cantidad total (sumando todos los deportes) de medallas de oro, plata y
bronce ganadas por ese país. Puede usar la vista creada en el punto anterior, va a
ser mucho más fácil. (1.5p)*/

DELIMITER //

CREATE PROCEDURE obtener_medallas_pais(
    IN nombre_pais VARCHAR(100)
)
BEGIN
  SELECT pais, SUM(oro + plata + bronce) AS total_medallas
  FROM v_pais_deporte_medallas2
  WHERE pais = nombre_pais
  GROUP BY pais;
END //

DELIMITER ;

-- CALL obtener_medallas_pais('Afghanistan');

/*6. OJO, este ejercicio, dejenlo para el final, porque cambia el schema y les puede
invalidar los ejercicios anteriores. La tabla sport solo se usa para contener el
nombre del deporte. Vamos a simplificar el modelo y eliminarla. Para ello, debemos:
a. Actualizar la tabla `event` para que tenga una columna `sport_name` con el
nombre del deporte. Además introducir el nombre de deporte
correspondiente (1p)
b. Eliminar la columna `sport_id` de la tabla `event` (0.25p)
c. Eliminar la tabla `sport` (0.25p)*/

-- agregamos a la tabla event una nueva columna
ALTER TABLE event 
ADD COLUMN sport_name VARCHAR(200);
-- Copiar los nombres desde la tabla sport
UPDATE event e
JOIN sport s ON e.sport_id = s.id
SET e.sport_name = s.sport_name;

-- Antes de borrar la columna, hay que eliminar la foreign key que la usa.
/* SHOW CREATE TABLE event\G */
ALTER TABLE event DROP FOREIGN KEY fk_ev_sp;
ALTER TABLE event DROP COLUMN sport_id;

-- Eliminar la tabla sport
DROP TABLE sport;
