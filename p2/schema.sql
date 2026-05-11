USE world;

CREATE TABLE IF NOT EXISTS country (
    Code varchar(50) PRIMARY KEY NOT NULL,
    Name varchar(50) NOT NULL,
    Continent varchar(50) NOT NULL,
    Region varchar(50) NOT NULL,
    SurfaceArea decimal(10,2) NOT NULL,
    IndepYear int,
    Population int NOT NULL,
    LifeExpectancy decimal(10,2) NOT NULL, 
    GNP decimal(10,2) NOT NULL,
    GNPOld decimal(10,2) NOT NULL,
    LocalName varchar(50) NOT NULL,
    GovernmentForm varchar(50) NOT NULL,
    HeadOfState varchar (60) NOT NULL,
    Capital int NOT NULL,
    Code2 varchar(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS city (
    ID int NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Name varchar(50) NOT NULL,
    CountryCode varchar(50) NOT NULL,
    District varchar(50) NOT NULL,
    Population int NOT NULL,
    FOREIGN KEY (Code) REFERENCES country(Code) -- puede estar mal
);

CREATE TABLE IF NOT EXISTS countrylanguage(
    CountryCode varchar(50) NOT NULL,
    Language varchar(50) NOT NULL,
    IsOfficial varchar(50) NOT NULL,
    Percentage decimal(10,2) NOT NULL,
    PRIMARY KEY (CountryCode, Language),
    FOREIGN KEY (CountryCode) REFERENCES country (Code)
);

CREATE TABLE IF NOT EXISTS Continent (
    Name varchar (50) NOT NULL,
    Area int NOT NULL,
    PercentTotalMass decimal(10,2) NOT NULL,
    MostPopulousCity varchar(60) NOT NULL,
    PRIMARY KEY (Name)
);

INSERT INTO Continent VALUES ('Africa', 30370000, 20.4, 'Cairo, Egypt');
INSERT INTO Continent VALUES ('Antarctica', 14000000, 9.2, 'McMurdo Station');
INSERT INTO Continent VALUES ('Asia', 44579000, 29.5, 'Mumbai, India');
INSERT INTO Continent VALUES ('Europe', 10180000, 6.8, 'Instanbul, Turquia');
INSERT INTO Continent VALUES ('North America', 24709000, 16.5, 'Ciudad de México, Mexico');
INSERT INTO Continent VALUES ('Oceania', 8600000, 5.9, 'Sydney, Australia');
INSERT INTO Continent VALUES ('South America', 17840000, 12.0, 'São Paulo, Brazil');

ALTER TABLE country
ADD CONSTRAINT fk_country_continent
FOREIGN KEY (Continent) REFERENCES Continent (Name);

SELECT Name,Region FROM country
ORDER BY Name ASC;

SELECT Name, Population FROM city
ORDER BY Population DESC
LIMIT 10;

SELECT Name, Region, SurfaceArea, GovernmentForm FROM country
ORDER BY SurfaceArea ASC
LIMIT 10;

SELECT IndepYear FROM country 
WHERE IndepYear is NULL;

SELECT Language, Percentage FROM countrylanguage
WHERE IsOfficial = 'T';

------------------------------------ P3 ------------------------------------ 

SELECT c.Name, p.Name, p.Region, p.GovernmentForm FROM city c
INNER JOIN country p ON c.CountryCode = p.Code 
ORDER BY c.Population  DESC
LIMIT 10;

SELECT p.Name, c.Name FROM country p 
LEFT JOIN city c ON c.ID = p.Capital
ORDER BY p.Population  ASC
LIMIT 10;

SELECT p.Name, p.Continent, cl.Language FROM country p
INNER JOIN countrylanguage cl ON p.Code = cl.CountryCode
AND cl.IsOfficial = 'T';

SELECT p.Name, c.Name FROM country p
LEFT JOIN city c ON c.ID = p.Capital
ORDER BY p.SurfaceArea DESC
LIMIT 20;

SELECT c.Name, cl.Language, cl.Percentage FROM city c
LEFT JOIN countrylanguage cl ON c.CountryCode = cl.CountryCode
AND cl.IsOfficial = 'T'
ORDER BY c.Population DESC;

(
    SELECT p.Name, p.Population FROM country p
    WHERE p.Population >= 100
    ORDER BY p.Population ASC
    LIMIT 10
)
UNION ALL
(
    SELECT p.Name, p.Population FROM country p
    ORDER BY p.Population DESC
    LIMIT 10
);

(
    SELECT p.Name FROM country p
    INNER JOIN countrylanguage cl ON p.Code = cl.CountryCode
    WHERE cl.IsOfficial = 'T'
    AND cl.Language = 'English'
)
INTERSECT
(
    SELECT p.Name FROM country p
    INNER JOIN countrylanguage cl ON p.Code = cl.CountryCode
    WHERE cl.IsOfficial = 'T'
    AND cl.Language = 'French'
);

(
    SELECT p.Name FROM country p 
    INNER JOIN countrylanguage cl ON p.Code = cl.CountryCode
    WHERE cl.Language = 'English'
    AND cl.Percentage > 0
)
EXCEPT
(
    SELECT p.Name FROM country p 
    INNER JOIN countrylanguage cl ON p.Code = cl.CountryCode
    WHERE cl.Language = 'Spanish'
    AND cl.Percentage > 0
);

------------------------------------ P4 ------------------------------------ 

-- Listar el nombre de la ciudad y el nombre del país de todas las
-- ciudades que pertenezcan a países con una población menor a x habitantes.

SELECT c.Name, p.Name FROM city c 
INNER JOIN country p ON c.CountryCode = p.Code
WHERE p.Population < 100000; 

-- 2)Listar todas aquellas ciudades cuya población sea mayor 
-- que la población promedio entre todas las ciudades.

WITH prom_ciud (promedio) AS (
    SELECT AVG(c2.`Population`) AS promedio
    FROM city AS c2
)
SELECT c1.`Name`, c1.`Population` FROM city AS c1
WHERE c1.`Population` > (SELECT promedio FROM prom_ciud)
ORDER BY c1.`Population` ASC;

-- 3)Listar todas aquellas ciudades no asiáticas cuya población
-- sea igual o mayor a la población total de algún país de Asia.

WITH asia_stats AS (
    SELECT MIN(Population) min_pop
    FROM country 
    WHERE Continent = 'Asia'
)
SELECT c.Name, c.Population, p.Name FROM city c
INNER JOIN country p ON c.CountryCode = p.Code
WHERE p.Continent <> 'Asia'
AND c.Population >= (SELECT min_pop FROM asia_stats)
ORDER BY c.Population DESC;

-- 4)Listar aquellos países junto a sus idiomas no oficiales, 
-- que superen en porcentaje de hablantes a cada uno de los 
-- idiomas oficiales del país.

SELECT p.Name, cl.Language, cl.Percentage FROM country p
INNER JOIN countrylanguage cl ON cl.CountryCode = p.Code
WHERE cl.IsOfficial <> 'T'
AND cl.Percentage > ALL (
    SELECT cl2.Percentage FROM countrylanguage cl2
    WHERE cl2.CountryCode = p.Code
    AND cl2.IsOfficial = 'T'
)
ORDER BY p.Name, cl.Percentage DESC;

-- 5)Listar aquellas regiones que tengan países con una
-- superficie menor a 1000 km2 y exista (en el país) al 
-- menos una ciudad con más de 100000 habitantes.

SELECT DISTINCT p.Region FROM country p
INNER JOIN city c ON c.CountryCode = p.Code
WHERE p.SurfaceArea < 1000
AND c.Population > 100000
ORDER BY p.Region;

-- 6)Listar el nombre de cada país con la cantidad de 
-- habitantes de su ciudad más poblada. subquery escalar: 

SELECT p.Name,
       (SELECT MAX(c.Population) FROM city c
        WHERE c.CountryCode = p.Code) AS MaxCityPop
FROM country p
ORDER BY MaxCityPop DESC, p.Name;

-- con agregacion (group by)

SELECT p.Name, MAX(c.Population) AS MaxCityPop
FROM country p
JOIN city c ON c.CountryCode = p.Code
GROUP BY p.Code, p.Name
ORDER BY MaxCityPop DESC, p.Name;

-- 7)Listar aquellos países y sus lenguajes no oficiales 
-- cuyo porcentaje de hablantes sea mayor al promedio de 
-- hablantes de los lenguajes oficiales.

SELECT p.Name, cl.Language, cl.Percentage FROM country p
JOIN countrylanguage cl ON cl.CountryCode = p.Code
WHERE cl.IsOfficial <> 'T'
AND cl.Percentage > (SELECT AVG(cl2.Percentage)
                     FROM countrylanguage cl2
                     WHERE cl2.CountryCode = p.Code
                     AND cl2.IsOfficial = 'T')
ORDER BY p.Name, cl.Percentage DESC;  

-- 8)Listar la cantidad de habitantes por continente 
-- ordenado en forma descendente.

SELECT p.Continent, SUM(p.Population) AS Habitantes FROM country p
GROUP BY p.Continent
ORDER BY Habitantes DESC;

-- 9) Listar el promedio de esperanza de vida por 
-- continente con una esperanza de vida entre 40 y 70 años.

SELECT p.Continent, AVG(p.LifeExpectancy) AS PromVida FROM country p
GROUP BY Continent
HAVING AVG(p.LifeExpectancy) BETWEEN 40 AND 70
ORDER BY PromVida DESC;

-- 10) Listar la cantidad máxima, mínima, promedio y suma 
-- de habitantes por continente.

SELECT p.Continent,
       MAX(p.Population)   AS MaxHabitantes,
       MIN(p.Population)   AS MinHabitantes,
       AVG(p.Population)   AS PromHabitantes,
       SUM(p.Population)   AS TotalHabitantes
FROM country p
GROUP BY p.Continent
ORDER BY p.Continent;
