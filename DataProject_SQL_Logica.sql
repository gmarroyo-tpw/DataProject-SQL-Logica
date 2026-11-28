/*
================================================================================
  DATAPROJECT: LÓGICA. CONSULTAS DE SQL
  Módulo SQL · Bootcamp Data & Analytics (thePower)

  Base de datos : Sakila (videoclub ficticio), fichero BBDD_Proyecto_shakila_sinuser.sql
  Motor         : PostgreSQL
  Herramienta   : DBeaver

  Convenciones usadas en todo el script
  - Palabras clave de SQL en mayúsculas.
  - Tablas y columnas entre comillas dobles; textos y fechas entre comillas simples.
  - Alias cortos para las tablas ("f" = film, "a" = actor, "c" = customer/category...).
  - Cada consulta lleva su número y su enunciado como comentario.
  - Los textos de la BBDD (títulos, nombres) están guardados en MAYÚSCULAS,
    por eso se comparan con el valor exacto ('EGG IGBY', 'TAMMY'...).
================================================================================
*/


/* =============================================================================
   SECCIÓN 1 · Consultas 1 a 17
   ========================================================================== */

-- 1. Crea el esquema de la BBDD.
-- El esquema (diagrama entidad-relación con las 15 tablas y sus claves) está en
-- /esquema/esquema_bbdd_sakila.md. En DBeaver se ve con: esquema "public" > clic derecho > View Diagram.


-- 2. Muestra los nombres de todas las películas con una clasificación por edades de 'R'.
SELECT "title"
FROM "film"
WHERE "rating" = 'R';


-- 3. Encuentra los nombres de los actores que tengan un "actor_id" entre 30 y 40.
SELECT "actor_id",
       "first_name",
       "last_name"
FROM "actor"
WHERE "actor_id" BETWEEN 30 AND 40;   -- BETWEEN incluye los extremos (30 y 40)


-- 4. Obtén las películas cuyo idioma coincide con el idioma original.
SELECT "film_id",
       "title"
FROM "film"
WHERE "language_id" = "original_language_id";
-- Resultado: 0 filas. La columna "original_language_id" es NULL en las 1000 películas
-- y la comparación NULL = valor nunca es verdadera, así que ninguna fila cumple la condición.
-- Comprobación:
SELECT COUNT(*)                         AS "total_peliculas",
       COUNT("original_language_id")   AS "con_idioma_original"
FROM "film";


-- 5. Ordena las películas por duración de forma ascendente.
SELECT "title",
       "length"
FROM "film"
ORDER BY "length" ASC;


-- 6. Encuentra el nombre y apellido de los actores que tengan 'Allen' en su apellido.
SELECT "first_name",
       "last_name"
FROM "actor"
WHERE "last_name" ILIKE '%allen%';    -- ILIKE no distingue mayúsculas de minúsculas


-- 7. Encuentra la cantidad total de películas en cada clasificación de la tabla "film"
--    y muestra la clasificación junto con el recuento.
SELECT "rating",
       COUNT(*) AS "total_peliculas"
FROM "film"
GROUP BY "rating"
ORDER BY "total_peliculas" DESC;


-- 8. Encuentra el título de todas las películas que son 'PG-13' o tienen una duración
--    mayor a 3 horas en la tabla film.
SELECT "title",
       "rating",
       "length"
FROM "film"
WHERE "rating" = 'PG-13'
   OR "length" > 180;                  -- 3 horas = 180 minutos


-- 9. Encuentra la variabilidad de lo que costaría reemplazar las películas.
SELECT ROUND(VARIANCE("replacement_cost"), 2) AS "varianza_coste_reemplazo",
       ROUND(STDDEV("replacement_cost"), 2)   AS "desviacion_coste_reemplazo"
FROM "film";


-- 10. Encuentra la mayor y menor duración de una película de nuestra BBDD.
SELECT MAX("length") AS "duracion_maxima",
       MIN("length") AS "duracion_minima"
FROM "film";


-- 11. Encuentra lo que costó el antepenúltimo alquiler ordenado por día.
-- El importe del alquiler está en "payment", por eso se une con "rental".
-- 182 alquileres comparten la última fecha (2006-02-14 15:16:03), así que se desempata
-- por "rental_id" para que el resultado sea siempre el mismo.
SELECT "r"."rental_id",
       "r"."rental_date",
       "p"."amount" AS "importe"
FROM "rental" AS "r"
INNER JOIN "payment" AS "p"
        ON "r"."rental_id" = "p"."rental_id"
ORDER BY "r"."rental_date" DESC,
         "r"."rental_id" DESC
LIMIT 1 OFFSET 2;                      -- salta los 2 últimos y devuelve el tercero


-- 12. Encuentra el título de las películas en la tabla "film" que no sean ni 'NC17' ni 'G'
--     en cuanto a su clasificación.
-- En la BBDD el valor es 'NC-17' (con guion). 'NC17' daría error porque "rating"
-- es de tipo mpaa_rating y no admite ese valor.
SELECT "title",
       "rating"
FROM "film"
WHERE "rating" NOT IN ('NC-17', 'G');


-- 13. Encuentra el promedio de duración de las películas para cada clasificación de la
--     tabla film y muestra la clasificación junto con el promedio de duración.
SELECT "rating",
       ROUND(AVG("length"), 2) AS "duracion_media"
FROM "film"
GROUP BY "rating"
ORDER BY "duracion_media" DESC;


-- 14. Encuentra el título de todas las películas que tengan una duración mayor a 180 minutos.
SELECT "title",
       "length"
FROM "film"
WHERE "length" > 180;


-- 15. ¿Cuánto dinero ha generado en total la empresa?
SELECT SUM("amount") AS "ingresos_totales"
FROM "payment";


-- 16. Muestra los 10 clientes con mayor valor de id.
SELECT "customer_id",
       "first_name",
       "last_name"
FROM "customer"
ORDER BY "customer_id" DESC
LIMIT 10;


-- 17. Encuentra el nombre y apellido de los actores que aparecen en la película con título 'Egg Igby'.
-- actor -> film_actor -> film
SELECT "a"."first_name",
       "a"."last_name"
FROM "actor" AS "a"
INNER JOIN "film_actor" AS "fa"
        ON "a"."actor_id" = "fa"."actor_id"
INNER JOIN "film" AS "f"
        ON "fa"."film_id" = "f"."film_id"
WHERE "f"."title" = 'EGG IGBY';


/* =============================================================================
   SECCIÓN 2 · Consultas 18 a 36
   ========================================================================== */

-- 18. Selecciona todos los nombres de las películas únicos.
SELECT DISTINCT "title"
FROM "film"
ORDER BY "title";


-- 19. Encuentra el título de las películas que son comedias y tienen una duración mayor
--     a 180 minutos en la tabla "film".
SELECT "f"."title",
       "f"."length"
FROM "film" AS "f"
INNER JOIN "film_category" AS "fc"
        ON "f"."film_id" = "fc"."film_id"
INNER JOIN "category" AS "c"
        ON "fc"."category_id" = "c"."category_id"
WHERE "c"."name" = 'Comedy'
  AND "f"."length" > 180;


-- 20. Encuentra las categorías de películas que tienen un promedio de duración superior
--     a 110 minutos y muestra el nombre de la categoría junto con el promedio de duración.
SELECT "c"."name"                  AS "categoria",
       ROUND(AVG("f"."length"), 2) AS "duracion_media"
FROM "category" AS "c"
INNER JOIN "film_category" AS "fc"
        ON "c"."category_id" = "fc"."category_id"
INNER JOIN "film" AS "f"
        ON "fc"."film_id" = "f"."film_id"
GROUP BY "c"."name"
HAVING AVG("f"."length") > 110        -- condición sobre una agregación: HAVING
ORDER BY "duracion_media" DESC;


-- 21. ¿Cuál es la media de duración del alquiler de las películas?
-- Lectura 1: días de alquiler que permite cada película (columna "rental_duration").
SELECT ROUND(AVG("rental_duration"), 2) AS "media_dias_alquiler"
FROM "film";

-- Lectura 2: duración real de los alquileres (devolución - fecha de alquiler).
-- Los alquileres sin devolver (return_date NULL) quedan fuera de la media.
SELECT AVG("return_date" - "rental_date") AS "duracion_media_real"
FROM "rental";


-- 22. Crea una columna con el nombre y apellidos de todos los actores y actrices.
SELECT CONCAT("first_name", ' ', "last_name") AS "nombre_completo"
FROM "actor";


-- 23. Números de alquiler por día, ordenados por cantidad de alquiler de forma descendente.
SELECT DATE("rental_date") AS "dia",            -- quita la hora para agrupar por día
       COUNT(*)            AS "num_alquileres"
FROM "rental"
GROUP BY DATE("rental_date")
ORDER BY "num_alquileres" DESC;


-- 24. Encuentra las películas con una duración superior al promedio.
SELECT "title",
       "length"
FROM "film"
WHERE "length" > (
    SELECT AVG("length")                        -- subconsulta escalar: un solo valor
    FROM "film"
)
ORDER BY "length" DESC;


-- 25. Averigua el número de alquileres registrados por mes.
SELECT DATE_TRUNC('month', "rental_date") AS "mes",
       COUNT(*)                          AS "num_alquileres"
FROM "rental"
GROUP BY DATE_TRUNC('month', "rental_date")
ORDER BY "mes";


-- 26. Encuentra el promedio, la desviación estándar y varianza del total pagado.
SELECT ROUND(AVG("amount"), 2)      AS "media",
       ROUND(STDDEV("amount"), 2)   AS "desviacion_estandar",
       ROUND(VARIANCE("amount"), 2) AS "varianza"
FROM "payment";


-- 27. ¿Qué películas se alquilan por encima del precio medio?
SELECT "title",
       "rental_rate"
FROM "film"
WHERE "rental_rate" > (
    SELECT AVG("rental_rate")
    FROM "film"
)
ORDER BY "rental_rate" DESC, "title";


-- 28. Muestra el id de los actores que hayan participado en más de 40 películas.
SELECT "actor_id",
       COUNT("film_id") AS "num_peliculas"
FROM "film_actor"
GROUP BY "actor_id"
HAVING COUNT("film_id") > 40
ORDER BY "num_peliculas" DESC;


-- 29. Obtener todas las películas y, si están disponibles en el inventario, mostrar la
--     cantidad disponible.
-- LEFT JOIN para no perder las películas sin copias. COUNT("inventory_id") devuelve 0
-- en esos casos (COUNT(*) devolvería 1 por la fila con NULL).
SELECT "f"."film_id",
       "f"."title",
       COUNT("i"."inventory_id") AS "copias_en_inventario"
FROM "film" AS "f"
LEFT JOIN "inventory" AS "i"
       ON "f"."film_id" = "i"."film_id"
GROUP BY "f"."film_id", "f"."title"
ORDER BY "f"."title";


-- 30. Obtener los actores y el número de películas en las que ha actuado.
SELECT "a"."actor_id",
       "a"."first_name",
       "a"."last_name",
       COUNT("fa"."film_id") AS "num_peliculas"
FROM "actor" AS "a"
LEFT JOIN "film_actor" AS "fa"
       ON "a"."actor_id" = "fa"."actor_id"
GROUP BY "a"."actor_id", "a"."first_name", "a"."last_name"
ORDER BY "num_peliculas" DESC;


-- 31. Obtener todas las películas y mostrar los actores que han actuado en ellas, incluso
--     si algunas películas no tienen actores asociados.
-- LEFT JOIN desde "film": las películas sin actores aparecen con NULL en el actor.
SELECT "f"."title",
       "a"."first_name",
       "a"."last_name"
FROM "film" AS "f"
LEFT JOIN "film_actor" AS "fa"
       ON "f"."film_id" = "fa"."film_id"
LEFT JOIN "actor" AS "a"
       ON "fa"."actor_id" = "a"."actor_id"
ORDER BY "f"."title";


-- 32. Obtener todos los actores y mostrar las películas en las que han actuado, incluso si
--     algunos actores no han actuado en ninguna película.
SELECT "a"."first_name",
       "a"."last_name",
       "f"."title"
FROM "actor" AS "a"
LEFT JOIN "film_actor" AS "fa"
       ON "a"."actor_id" = "fa"."actor_id"
LEFT JOIN "film" AS "f"
       ON "fa"."film_id" = "f"."film_id"
ORDER BY "a"."last_name", "a"."first_name";


-- 33. Obtener todas las películas que tenemos y todos los registros de alquiler.
-- "Todas... y todos..." = FULL JOIN. Película y alquiler se relacionan a través de "inventory".
SELECT "f"."title",
       "r"."rental_id",
       "r"."rental_date"
FROM "film" AS "f"
LEFT JOIN "inventory" AS "i"
       ON "f"."film_id" = "i"."film_id"
FULL JOIN "rental" AS "r"
       ON "i"."inventory_id" = "r"."inventory_id";


-- 34. Encuentra los 5 clientes que más dinero se hayan gastado con nosotros.
SELECT "c"."customer_id",
       "c"."first_name",
       "c"."last_name",
       SUM("p"."amount") AS "total_gastado"
FROM "customer" AS "c"
INNER JOIN "payment" AS "p"
        ON "c"."customer_id" = "p"."customer_id"
GROUP BY "c"."customer_id", "c"."first_name", "c"."last_name"
ORDER BY "total_gastado" DESC
LIMIT 5;


-- 35. Selecciona todos los actores cuyo primer nombre es 'Johnny'.
SELECT "actor_id",
       "first_name",
       "last_name"
FROM "actor"
WHERE "first_name" = 'JOHNNY';


-- 36. Renombra la columna "first_name" como Nombre y "last_name" como Apellido.
SELECT "first_name" AS "Nombre",
       "last_name"  AS "Apellido"
FROM "actor";


/* =============================================================================
   SECCIÓN 3 · Consultas 37 a 54
   ========================================================================== */

-- 37. Encuentra el ID del actor más bajo y más alto en la tabla actor.
SELECT MIN("actor_id") AS "id_mas_bajo",
       MAX("actor_id") AS "id_mas_alto"
FROM "actor";


-- 38. Cuenta cuántos actores hay en la tabla "actor".
SELECT COUNT(*) AS "total_actores"
FROM "actor";


-- 39. Selecciona todos los actores y ordénalos por apellido en orden ascendente.
SELECT "actor_id",
       "first_name",
       "last_name"
FROM "actor"
ORDER BY "last_name" ASC, "first_name" ASC;


-- 40. Selecciona las primeras 5 películas de la tabla "film".
SELECT "film_id",
       "title"
FROM "film"
ORDER BY "film_id"                     -- sin ORDER BY el orden no está garantizado
LIMIT 5;


-- 41. Agrupa los actores por su nombre y cuenta cuántos actores tienen el mismo nombre.
--     ¿Cuál es el nombre más repetido?
SELECT "first_name",
       COUNT(*) AS "num_actores"
FROM "actor"
GROUP BY "first_name"
ORDER BY "num_actores" DESC, "first_name";
-- Respuesta: hay un empate. JULIA, KENNETH y PENELOPE se repiten 4 veces cada uno.
-- Consulta que devuelve todos los nombres empatados en el máximo:
SELECT "first_name",
       COUNT(*) AS "num_actores"
FROM "actor"
GROUP BY "first_name"
HAVING COUNT(*) = (
    SELECT MAX("conteo")
    FROM (
        SELECT COUNT(*) AS "conteo"
        FROM "actor"
        GROUP BY "first_name"
    ) AS "conteos_por_nombre"
);


-- 42. Encuentra todos los alquileres y los nombres de los clientes que los realizaron.
SELECT "r"."rental_id",
       "r"."rental_date",
       "c"."first_name",
       "c"."last_name"
FROM "rental" AS "r"
INNER JOIN "customer" AS "c"
        ON "r"."customer_id" = "c"."customer_id"
ORDER BY "r"."rental_date";


-- 43. Muestra todos los clientes y sus alquileres si existen, incluyendo aquellos que no
--     tienen alquileres.
SELECT "c"."customer_id",
       "c"."first_name",
       "c"."last_name",
       "r"."rental_id",
       "r"."rental_date"
FROM "customer" AS "c"
LEFT JOIN "rental" AS "r"
       ON "c"."customer_id" = "r"."customer_id"
ORDER BY "c"."customer_id", "r"."rental_date";


-- 44. Realiza un CROSS JOIN entre las tablas film y category. ¿Aporta valor esta consulta?
--     ¿Por qué? Deja después de la consulta la contestación.
SELECT "f"."title",
       "c"."name" AS "categoria"
FROM "film" AS "f"
CROSS JOIN "category" AS "c";
-- Respuesta: no aporta valor. Devuelve 16.000 filas (1.000 películas x 16 categorías)
-- emparejando cada película con todas las categorías, aunque no pertenezca a ellas.
-- La relación real entre películas y categorías está en "film_category"; para saber la
-- categoría de cada película hay que unir film -> film_category -> category.


-- 45. Encuentra los actores que han participado en películas de la categoría 'Action'.
SELECT DISTINCT "a"."actor_id",
                "a"."first_name",
                "a"."last_name"
FROM "actor" AS "a"
INNER JOIN "film_actor" AS "fa"
        ON "a"."actor_id" = "fa"."actor_id"
INNER JOIN "film_category" AS "fc"
        ON "fa"."film_id" = "fc"."film_id"
INNER JOIN "category" AS "c"
        ON "fc"."category_id" = "c"."category_id"
WHERE "c"."name" = 'Action'
ORDER BY "a"."last_name";


-- 46. Encuentra todos los actores que no han participado en películas.
SELECT "a"."actor_id",
       "a"."first_name",
       "a"."last_name"
FROM "actor" AS "a"
WHERE NOT EXISTS (
    SELECT 1
    FROM "film_actor" AS "fa"
    WHERE "fa"."actor_id" = "a"."actor_id"   -- subconsulta correlacionada
);
-- Resultado: 0 filas. Todos los actores de la BBDD tienen al menos una película.


-- 47. Selecciona el nombre de los actores y la cantidad de películas en las que han participado.
SELECT "a"."first_name",
       "a"."last_name",
       COUNT("fa"."film_id") AS "num_peliculas"
FROM "actor" AS "a"
LEFT JOIN "film_actor" AS "fa"
       ON "a"."actor_id" = "fa"."actor_id"
GROUP BY "a"."actor_id", "a"."first_name", "a"."last_name"
ORDER BY "num_peliculas" DESC;


-- 48. Crea una vista llamada "actor_num_peliculas" que muestre los nombres de los actores
--     y el número de películas en las que han participado.
DROP VIEW IF EXISTS "actor_num_peliculas";      -- permite volver a ejecutar el script

CREATE VIEW "actor_num_peliculas" AS
SELECT "a"."actor_id",
       "a"."first_name",
       "a"."last_name",
       COUNT("fa"."film_id") AS "num_peliculas"
FROM "actor" AS "a"
LEFT JOIN "film_actor" AS "fa"
       ON "a"."actor_id" = "fa"."actor_id"
GROUP BY "a"."actor_id", "a"."first_name", "a"."last_name";

-- Consulta de la vista
SELECT *
FROM "actor_num_peliculas"
ORDER BY "num_peliculas" DESC;


-- 49. Calcula el número total de alquileres realizados por cada cliente.
SELECT "c"."customer_id",
       "c"."first_name",
       "c"."last_name",
       COUNT("r"."rental_id") AS "total_alquileres"
FROM "customer" AS "c"
LEFT JOIN "rental" AS "r"
       ON "c"."customer_id" = "r"."customer_id"
GROUP BY "c"."customer_id", "c"."first_name", "c"."last_name"
ORDER BY "total_alquileres" DESC;


-- 50. Calcula la duración total de las películas en la categoría 'Action'.
SELECT SUM("f"."length") AS "duracion_total_minutos"
FROM "film" AS "f"
INNER JOIN "film_category" AS "fc"
        ON "f"."film_id" = "fc"."film_id"
INNER JOIN "category" AS "c"
        ON "fc"."category_id" = "c"."category_id"
WHERE "c"."name" = 'Action';


-- 51. Crea una tabla temporal llamada "cliente_rentas_temporal" para almacenar el total de
--     alquileres por cliente.
DROP TABLE IF EXISTS "cliente_rentas_temporal";   -- permite volver a ejecutar el script

CREATE TEMPORARY TABLE "cliente_rentas_temporal" AS
SELECT "c"."customer_id",
       "c"."first_name",
       "c"."last_name",
       COUNT("r"."rental_id") AS "total_alquileres"
FROM "customer" AS "c"
LEFT JOIN "rental" AS "r"
       ON "c"."customer_id" = "r"."customer_id"
GROUP BY "c"."customer_id", "c"."first_name", "c"."last_name";

SELECT *
FROM "cliente_rentas_temporal"
ORDER BY "total_alquileres" DESC;


-- 52. Crea una tabla temporal llamada "peliculas_alquiladas" que almacene las películas que
--     han sido alquiladas al menos 10 veces.
DROP TABLE IF EXISTS "peliculas_alquiladas";

CREATE TEMPORARY TABLE "peliculas_alquiladas" AS
SELECT "f"."film_id",
       "f"."title",
       COUNT("r"."rental_id") AS "veces_alquilada"
FROM "film" AS "f"
INNER JOIN "inventory" AS "i"
        ON "f"."film_id" = "i"."film_id"
INNER JOIN "rental" AS "r"
        ON "i"."inventory_id" = "r"."inventory_id"
GROUP BY "f"."film_id", "f"."title"
HAVING COUNT("r"."rental_id") >= 10;              -- "al menos 10" incluye el 10

SELECT *
FROM "peliculas_alquiladas"
ORDER BY "veces_alquilada" DESC;


-- 53. Encuentra el título de las películas que han sido alquiladas por el cliente con el
--     nombre 'Tammy Sanders' y que aún no se han devuelto. Ordena los resultados
--     alfabéticamente por título de película.
SELECT "f"."title"
FROM "rental" AS "r"
INNER JOIN "customer" AS "c"
        ON "r"."customer_id" = "c"."customer_id"
INNER JOIN "inventory" AS "i"
        ON "r"."inventory_id" = "i"."inventory_id"
INNER JOIN "film" AS "f"
        ON "i"."film_id" = "f"."film_id"
WHERE "c"."first_name" = 'TAMMY'
  AND "c"."last_name"  = 'SANDERS'
  AND "r"."return_date" IS NULL                    -- sin fecha de devolución = no devuelta
ORDER BY "f"."title";


-- 54. Encuentra los nombres de los actores que han actuado en al menos una película que
--     pertenece a la categoría 'Sci-Fi'. Ordena los resultados alfabéticamente por apellido.
SELECT DISTINCT "a"."first_name",
                "a"."last_name"
FROM "actor" AS "a"
INNER JOIN "film_actor" AS "fa"
        ON "a"."actor_id" = "fa"."actor_id"
INNER JOIN "film_category" AS "fc"
        ON "fa"."film_id" = "fc"."film_id"
INNER JOIN "category" AS "c"
        ON "fc"."category_id" = "c"."category_id"
WHERE "c"."name" = 'Sci-Fi'
ORDER BY "a"."last_name", "a"."first_name";


/* =============================================================================
   SECCIÓN 4 · Consultas 55 a 64
   ========================================================================== */

-- 55. Encuentra el nombre y apellido de los actores que han actuado en películas que se
--     alquilaron después de que la película 'Spartacus Cheaper' se alquilara por primera vez.
--     Ordena los resultados alfabéticamente por apellido.
-- La CTE calcula una sola vez la fecha del primer alquiler de 'SPARTACUS CHEAPER'.
WITH "primer_alquiler_spartacus" AS (
    SELECT MIN("r"."rental_date") AS "fecha"
    FROM "rental" AS "r"
    INNER JOIN "inventory" AS "i"
            ON "r"."inventory_id" = "i"."inventory_id"
    INNER JOIN "film" AS "f"
            ON "i"."film_id" = "f"."film_id"
    WHERE "f"."title" = 'SPARTACUS CHEAPER'
)
SELECT DISTINCT "a"."first_name",
                "a"."last_name"
FROM "actor" AS "a"
INNER JOIN "film_actor" AS "fa"
        ON "a"."actor_id" = "fa"."actor_id"
INNER JOIN "inventory" AS "i"
        ON "fa"."film_id" = "i"."film_id"
INNER JOIN "rental" AS "r"
        ON "i"."inventory_id" = "r"."inventory_id"
WHERE "r"."rental_date" > (SELECT "fecha" FROM "primer_alquiler_spartacus")
ORDER BY "a"."last_name", "a"."first_name";


-- 56. Encuentra el nombre y apellido de los actores que no han actuado en ninguna película
--     de la categoría 'Music'.
SELECT "a"."first_name",
       "a"."last_name"
FROM "actor" AS "a"
WHERE NOT EXISTS (
    SELECT 1
    FROM "film_actor" AS "fa"
    INNER JOIN "film_category" AS "fc"
            ON "fa"."film_id" = "fc"."film_id"
    INNER JOIN "category" AS "c"
            ON "fc"."category_id" = "c"."category_id"
    WHERE "c"."name" = 'Music'
      AND "fa"."actor_id" = "a"."actor_id"
)
ORDER BY "a"."last_name", "a"."first_name";


-- 57. Encuentra el título de todas las películas que fueron alquiladas por más de 8 días.
SELECT DISTINCT "f"."title"
FROM "rental" AS "r"
INNER JOIN "inventory" AS "i"
        ON "r"."inventory_id" = "i"."inventory_id"
INNER JOIN "film" AS "f"
        ON "i"."film_id" = "f"."film_id"
WHERE "r"."return_date" - "r"."rental_date" > INTERVAL '8 days'
ORDER BY "f"."title";


-- 58. Encuentra el título de todas las películas que son de la misma categoría que 'Animation'.
SELECT "f"."title"
FROM "film" AS "f"
INNER JOIN "film_category" AS "fc"
        ON "f"."film_id" = "fc"."film_id"
WHERE "fc"."category_id" = (
    SELECT "category_id"
    FROM "category"
    WHERE "name" = 'Animation'
)
ORDER BY "f"."title";


-- 59. Encuentra los nombres de las películas que tienen la misma duración que la película con
--     el título 'Dancing Fever'. Ordena los resultados alfabéticamente por título de película.
SELECT "title",
       "length"
FROM "film"
WHERE "length" = (
    SELECT "length"
    FROM "film"
    WHERE "title" = 'DANCING FEVER'
)
ORDER BY "title";
-- Incluye la propia 'DANCING FEVER'. Para excluirla: AND "title" <> 'DANCING FEVER'.


-- 60. Encuentra los nombres de los clientes que han alquilado al menos 7 películas distintas.
--     Ordena los resultados alfabéticamente por apellido.
SELECT "c"."first_name",
       "c"."last_name",
       COUNT(DISTINCT "i"."film_id") AS "peliculas_distintas"
FROM "customer" AS "c"
INNER JOIN "rental" AS "r"
        ON "c"."customer_id" = "r"."customer_id"
INNER JOIN "inventory" AS "i"
        ON "r"."inventory_id" = "i"."inventory_id"
GROUP BY "c"."customer_id", "c"."first_name", "c"."last_name"
HAVING COUNT(DISTINCT "i"."film_id") >= 7
ORDER BY "c"."last_name", "c"."first_name";
-- Resultado: los 599 clientes cumplen la condición (el que menos tiene alquiló 12 películas distintas).


-- 61. Encuentra la cantidad total de películas alquiladas por categoría y muestra el nombre de
--     la categoría junto con el recuento de alquileres.
SELECT "c"."name"              AS "categoria",
       COUNT("r"."rental_id")  AS "total_alquileres"
FROM "category" AS "c"
INNER JOIN "film_category" AS "fc"
        ON "c"."category_id" = "fc"."category_id"
INNER JOIN "inventory" AS "i"
        ON "fc"."film_id" = "i"."film_id"
INNER JOIN "rental" AS "r"
        ON "i"."inventory_id" = "r"."inventory_id"
GROUP BY "c"."name"
ORDER BY "total_alquileres" DESC;


-- 62. Encuentra el número de películas por categoría estrenadas en 2006.
SELECT "c"."name"             AS "categoria",
       COUNT("f"."film_id")   AS "num_peliculas"
FROM "category" AS "c"
INNER JOIN "film_category" AS "fc"
        ON "c"."category_id" = "fc"."category_id"
INNER JOIN "film" AS "f"
        ON "fc"."film_id" = "f"."film_id"
WHERE "f"."release_year" = 2006
GROUP BY "c"."name"
ORDER BY "num_peliculas" DESC;
-- Todas las películas de la BBDD tienen "release_year" = 2006, por eso salen las 1.000.


-- 63. Obtén todas las combinaciones posibles de trabajadores con las tiendas que tenemos.
-- Aquí el CROSS JOIN sí tiene sentido: se piden explícitamente todas las combinaciones.
SELECT "s"."staff_id",
       "s"."first_name",
       "s"."last_name",
       "st"."store_id"
FROM "staff" AS "s"
CROSS JOIN "store" AS "st"
ORDER BY "s"."staff_id", "st"."store_id";


-- 64. Encuentra la cantidad total de películas alquiladas por cada cliente y muestra el ID del
--     cliente, su nombre y apellido junto con la cantidad de películas alquiladas.
SELECT "c"."customer_id",
       "c"."first_name",
       "c"."last_name",
       COUNT("r"."rental_id") AS "peliculas_alquiladas"
FROM "customer" AS "c"
INNER JOIN "rental" AS "r"
        ON "c"."customer_id" = "r"."customer_id"
GROUP BY "c"."customer_id", "c"."first_name", "c"."last_name"
ORDER BY "peliculas_alquiladas" DESC;
