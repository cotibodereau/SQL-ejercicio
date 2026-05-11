-- a)
CREATE DATABASE IF NOT EXISTS showhub;
USE showhub;

CREATE TABLE IF NOT EXISTS usuarios (
  usuario_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50),
  lastname VARCHAR(50),
  mail VARCHAR(100) UNIQUE,
  contrasenia VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS clientes (
  client_id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  plan_type VARCHAR(1),
  username VARCHAR(50),
  gender BIT,
  phone_number CHAR(50),
  FOREIGN KEY (usuario_id) REFERENCES usuarios(usuario_id)
);

CREATE TABLE IF NOT EXISTS planes (
  plan_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(20) NOT NULL UNIQUE
);


CREATE TABLE IF NOT EXISTS client_subscription (
  client_id  int NOT NULL,
  plan_id    int NOT NULL,
  startdate date NOT NULL,
  PRIMARY KEY (client_id, plan_id, startdate),
  FOREIGN KEY (client_id) REFERENCES clientes(client_id),
  FOREIGN KEY (plan_id)   REFERENCES planes(plan_id)
);

-- b) y c)

CREATE TABLE IF NOT EXISTS persona (
  person_id int AUTO_INCREMENT PRIMARY KEY,
  nombre    varchar(50) NOT NULL,
  apellido  varchar(50) NOT NULL,
  nacimiento date,
  sexo varchar(9) NOT NULL,
  sitioweb varchar(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS pelicula (
  movie_id int AUTO_INCREMENT PRIMARY KEY,
  title    varchar(50) NOT NULL,
  duration int NOT NULL,
  descripcion varchar(200) NOT NULL,
  lanzamiento date
);

CREATE TABLE IF NOT EXISTS pelicula_actor (
  movie_id  int NOT NULL,
  person_id int NOT NULL,
  rol       varchar(20) NOT NULL,
  PRIMARY KEY (movie_id, person_id),
  FOREIGN KEY (movie_id)  REFERENCES pelicula(movie_id),
  FOREIGN KEY (person_id) REFERENCES persona(person_id)
);

CREATE TABLE IF NOT EXISTS programa (
  serie_id int AUTO_INCREMENT PRIMARY KEY,
  title varchar(50) NOT NULL,
  descripcion varchar (100) NOT NULL,
  temporada int NOT NULL,
  anio_temp int NOT NULL
);

CREATE TABLE IF NOT EXISTS subtitulos (
  idioma_id int AUTO_INCREMENT PRIMARY KEY,
  idioma varchar (19)
);

CREATE TABLE IF NOT EXISTS genero (
  genero_id int AUTO_INCREMENT PRIMARY KEY,
  genero varchar (20)
);

CREATE TABLE IF NOT EXISTS pelicula_genero (
  movie_id  INT NOT NULL,
  genero_id INT NOT NULL,
  PRIMARY KEY (movie_id, genero_id),
  FOREIGN KEY (movie_id)  REFERENCES pelicula(movie_id),
  FOREIGN KEY (genero_id) REFERENCES genero(genero_id)
);

CREATE TABLE IF NOT EXISTS programa_genero (
  serie_id  INT NOT NULL,
  genero_id INT NOT NULL,
  PRIMARY KEY (serie_id, genero_id),
  FOREIGN KEY (serie_id)  REFERENCES programa(serie_id),
  FOREIGN KEY (genero_id) REFERENCES genero(genero_id)
);

CREATE TABLE IF NOT EXISTS subtitulos_peli(
  movie_id int NOT NULL,
  idioma_id int NOT NULL,
  PRIMARY KEY (movie_id, idioma_id),
  FOREIGN KEY (movie_id) REFERENCES pelicula(movie_id),
  FOREIGN KEY (idioma_id) REFERENCES subtitulos(idioma_id)
);

CREATE TABLE IF NOT EXISTS capitulos (
  capitulo_id int AUTO_INCREMENT PRIMARY KEY,
  serie_id int,
  title varchar(50) NOT NULL,
  descripcion varchar (100) NOT NULL,
  duration int NOT NULL,
  lanzamiento date,
  FOREIGN KEY (serie_id) REFERENCES programa(serie_id)
);

CREATE TABLE IF NOT EXISTS productora (
  produc_id int AUTO_INCREMENT PRIMARY KEY,
  nombre_prod varchar(50)
);

CREATE TABLE IF NOT EXISTS director (
  director_id int AUTO_INCREMENT PRIMARY KEY,
  nombre    varchar(50) NOT NULL,
  apellido  varchar(50) NOT NULL,
  nacimiento date,
  sexo varchar(9) NOT NULL,
  sitioweb varchar(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS pelicula_directores (
  movie_id  int NOT NULL,
  director_id int NOT NULL,
  PRIMARY KEY (movie_id, director_id),
  FOREIGN KEY (movie_id)  REFERENCES pelicula(movie_id),
  FOREIGN KEY (director_id) REFERENCES director(director_id)
);


CREATE TABLE IF NOT EXISTS cadena_tv (
  cadena_id int AUTO_INCREMENT PRIMARY KEY,
  nombre varchar(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS programa_cadena_tv (
  serie_id int NOT NULL,
  cadena_id int NOT NULL,
  PRIMARY KEY (serie_id, cadena_id),
  FOREIGN KEY (serie_id) REFERENCES programa(serie_id),
  FOREIGN KEY (cadena_id) REFERENCES cadena_tv(cadena_id)
);

CREATE TABLE IF NOT EXISTS pelicula_productora (
  movie_id int NOT NULL,
  produc_id int NOT NULL,
  PRIMARY KEY (movie_id, produc_id),
  FOREIGN KEY (movie_id) REFERENCES pelicula(movie_id),
  FOREIGN KEY (produc_id) REFERENCES productora(produc_id)
);

CREATE TABLE IF NOT EXISTS programa_productora (
  serie_id int NOT NULL,
  produc_id int NOT NULL,
  PRIMARY KEY (serie_id, produc_id),
  FOREIGN KEY (serie_id) REFERENCES programa(serie_id),
  FOREIGN KEY (produc_id) REFERENCES productora(produc_id)
);

CREATE TABLE IF NOT EXISTS programa_actor (
  serie_id int NOT NULL,
  person_id int NOT NULL,
  rol varchar(20) NOT NULL,
  PRIMARY KEY (serie_id, person_id),
  FOREIGN KEY (serie_id) REFERENCES programa(serie_id),
  FOREIGN KEY (person_id) REFERENCES persona(person_id)
);

CREATE TABLE IF NOT EXISTS programa_director (
  serie_id int NOT NULL,
  director_id int NOT NULL,
  PRIMARY KEY (serie_id, director_id),
  FOREIGN KEY (serie_id) REFERENCES programa(serie_id),
  FOREIGN KEY (director_id) REFERENCES director(director_id)
);

CREATE TABLE IF NOT EXISTS programa_subtitulos (
  serie_id int NOT NULL,
  idioma_id int NOT NULL,
  PRIMARY KEY (serie_id, idioma_id),
  FOREIGN KEY (serie_id) REFERENCES programa(serie_id),
  FOREIGN KEY (idioma_id) REFERENCES subtitulos(idioma_id)
);

-- d)

CREATE TABLE IF NOT EXISTS review (
  review_id int AUTO_INCREMENT PRIMARY KEY,
  titulo varchar(20),
  descripcion varchar (50),
  fecha date,
  calificacion int NOT NULL
);

CREATE TABLE IF NOT EXISTS review_peli (
  review_id int NOT NULL,
  movie_id int NOT NULL,
  PRIMARY KEY (movie_id, review_id),
  FOREIGN KEY (movie_id) REFERENCES pelicula(movie_id),
  FOREIGN KEY (review_id) REFERENCES review(review_id)
);

CREATE TABLE IF NOT EXISTS review_serie(
  review_id int NOT NULL,
  serie_id int NOT NULL,
  PRIMARY KEY (serie_id, review_id),
  FOREIGN KEY (serie_id) REFERENCES programa(serie_id),
  FOREIGN KEY (review_id) REFERENCES review(review_id)
);