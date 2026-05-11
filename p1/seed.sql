USE showhub;

-- Usuarios y clientes
INSERT INTO usuarios (nombre, apellido, mail, contrasenia) VALUES
('Juan', 'Pérez', 'juan@mail.com', 'pass123'),
('Ana', 'García', 'ana@mail.com', 'pass456');

INSERT INTO clientes (usuario_id, plan_type, username, gender, phone_number) VALUES
(1, 'A', 'juanp', 1, '123456789'),
(2, 'B', 'anag', 0, '987654321');

-- Planes
INSERT INTO plan (plan_type) VALUES
('Básico'),
('Premium');

-- Subscripciones de clientes
INSERT INTO client_subscription (client_id, plan_id, startdate) VALUES
(1, 1, '2024-01-01'),
(2, 2, '2024-02-01');

-- Personas (actores)
INSERT INTO persona (nombre, apellido, nacimiento, sexo, sitioweb) VALUES
('Carlos', 'Lopez', '1980-05-10', 'masculino', 'carlos.com'),
('Maria', 'Suarez', '1990-07-20', 'femenino', 'maria.com');

-- Directores
INSERT INTO director (nombre, apellido, nacimiento, sexo, sitioweb) VALUES
('Pedro', 'Martinez', '1975-03-15', 'masculino', 'pedro.com');

-- Productoras
INSERT INTO productora (nombre_prod) VALUES
('CineMax'),
('FilmStudio');

-- Películas
INSERT INTO pelicula (title, duration, descripcion, lanzamiento) VALUES
('La Gran Aventura', 120, 'Una aventura épica.', '2022-06-15'),
('El Misterio', 90, 'Un misterio intrigante.', '2023-01-10');

-- Series
INSERT INTO programa (title, descripcion, temporada, anio_temp) VALUES
('Serie Uno', 'Primera temporada', 1, 2022),
('Serie Dos', 'Segunda temporada', 2, 2023);

-- Géneros
INSERT INTO genero (genero) VALUES
('Acción'),
('Drama');

-- Subtítulos
INSERT INTO subtitulos (idioma) VALUES
('Español'),
('Inglés');

-- Cadenas de TV
INSERT INTO cadena_tv (nombre) VALUES
('Canal 1'),
('Canal 2');

-- Capítulos
INSERT INTO capitulos (serie_id, title, descripcion, duration, lanzamiento) VALUES
(1, 'Capítulo 1', 'Inicio de la serie', 45, '2022-07-01'),
(2, 'Capítulo 2', 'Continuación', 50, '2023-02-01');

-- Relaciones de películas
INSERT INTO pelicula_actor (movie_id, person_id, rol) VALUES
(1, 1, 'Protagonista'),
(2, 2, 'Secundario');

INSERT INTO pelicula_directores (movie_id, director_id) VALUES
(1, 1),
(2, 1);

INSERT INTO pelicula_genero (movie_id, genero_id) VALUES
(1, 1),
(2, 2);

INSERT INTO pelicula_productora (movie_id, productora_id) VALUES
(1, 1),
(2, 2);

INSERT INTO subtitulos_peli (movie_id, idioma_id) VALUES
(1, 1),
(2, 2);

-- Relaciones de series
INSERT INTO programa_actor (serie_id, person_id, rol) VALUES
(1, 2, 'Principal');

INSERT INTO programa_director (serie_id, director_id) VALUES
(1, 1);

INSERT INTO programa_genero (serie_id, genero_id) VALUES
(1, 2);

INSERT INTO programa_productora (serie_id, productora_id) VALUES
(1, 1);

INSERT INTO programa_subtitulos (serie_id, idioma_id) VALUES
(1, 1);

INSERT INTO programa_cadena_tv (serie_id, cadena_id) VALUES
(1, 1);

-- Reviews
INSERT INTO review (titulo, descripcion, fecha, calificacion) VALUES
('Excelente', 'Muy buena película', '2024-03-01', 5),
('Regular', 'Podría mejorar', '2024-03-02', 3);

INSERT INTO review_peli (review_id, movie_id) VALUES
(1, 1);

INSERT INTO review_serie (review_id, serie_id) VALUES
(2, 1);
