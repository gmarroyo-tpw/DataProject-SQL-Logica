# DataProject: Lógica. Consultas de SQL

Proyecto del módulo **SQL** del Bootcamp de Data & Analytics (thePower). Se resuelven 64 consultas sobre **Sakila**, la base de datos de un videoclub ficticio, con **PostgreSQL** y **DBeaver**, y se analizan los resultados.

## Contenido del repositorio

```
DataProject-SQL-Logica/
├── README.md                      ← este documento: pasos seguidos e informe de análisis
├── DataProject_SQL_Logica.sql     ← las 64 consultas, cada una con su número y enunciado
└── esquema/
    └── esquema_bbdd_sakila.md     ← esquema de la BBDD (consulta 1)
```

## Herramientas

- **PostgreSQL** como motor de base de datos.
- **DBeaver** como cliente para crear la BBDD, ejecutar el script de carga, ver el diagrama y escribir las consultas.
- **GitHub** para la entrega.

## La base de datos

Sakila tiene 15 tablas que se agrupan en cuatro bloques:

| Bloque | Tablas | Para qué sirven |
|---|---|---|
| Películas | `film`, `language`, `actor`, `film_actor`, `category`, `film_category` | Catálogo: 1.000 películas, 200 actores y 16 categorías |
| Alquiler | `inventory`, `rental`, `payment` | 4.581 copias físicas, 16.044 alquileres y 16.049 pagos |
| Clientes y tiendas | `customer`, `staff`, `store` | 599 clientes, 2 empleados y 2 tiendas |
| Ubicación | `address`, `city`, `country` | Direcciones de clientes, empleados y tiendas |

El diagrama completo, con columnas y claves, está en [`esquema/esquema_bbdd_sakila.md`](esquema/esquema_bbdd_sakila.md) (GitHub lo dibuja directamente).

```mermaid
erDiagram
    language ||--o{ film : "original_language_id"
    film ||--o{ inventory : "film_id"
    city ||--o{ address : "city_id"
    country ||--o{ city : "country_id"
    address ||--o{ customer : "address_id"
    store ||--o{ customer : "store_id"
    actor ||--o{ film_actor : "actor_id"
    film ||--o{ film_actor : "film_id"
    category ||--o{ film_category : "category_id"
    film ||--o{ film_category : "film_id"
    language ||--o{ film : "language_id"
    store ||--o{ inventory : "store_id"
    customer ||--o{ payment : "customer_id"
    rental ||--o{ payment : "rental_id"
    staff ||--o{ payment : "staff_id"
    customer ||--o{ rental : "customer_id"
    inventory ||--o{ rental : "inventory_id"
    staff ||--o{ rental : "staff_id"
    address ||--o{ staff : "address_id"
    store ||--o{ staff : "store_id"
    address ||--o{ store : "address_id"
    staff ||--o{ store : "manager_staff_id"
    actor {
        integer actor_id PK
        varchar first_name
        varchar last_name
    }
    film_actor {
        integer actor_id PK,FK
        integer film_id PK,FK
    }
    film {
        integer film_id PK
        varchar title
        text description
        integer release_year
        integer language_id FK
        integer original_language_id FK
        smallint rental_duration
        numeric rental_rate
        smallint length
        numeric replacement_cost
        mpaa_rating rating
        text_array special_features
    }
    language {
        integer language_id PK
        varchar name
    }
    film_category {
        integer film_id PK,FK
        integer category_id PK,FK
    }
    category {
        integer category_id PK
        varchar name
    }
    inventory {
        integer inventory_id PK
        integer film_id FK
        integer store_id FK
    }
    rental {
        integer rental_id PK
        timestamp rental_date
        integer inventory_id FK
        integer customer_id FK
        timestamp return_date
        integer staff_id FK
    }
    payment {
        integer payment_id PK
        integer customer_id FK
        integer staff_id FK
        integer rental_id FK
        numeric amount
        timestamp payment_date
    }
    customer {
        integer customer_id PK
        integer store_id FK
        varchar first_name
        varchar last_name
        varchar email
        integer address_id FK
        boolean activebool
        date create_date
        integer active
    }
    staff {
        integer staff_id PK
        varchar first_name
        varchar last_name
        integer address_id FK
        varchar email
        integer store_id FK
        boolean active
        varchar username
    }
    store {
        integer store_id PK
        integer manager_staff_id FK
        integer address_id FK
    }
    address {
        integer address_id PK
        varchar address
        varchar address2
        varchar district
        integer city_id FK
        varchar postal_code
        varchar phone
    }
    city {
        integer city_id PK
        varchar city
        integer country_id FK
    }
    country {
        integer country_id PK
        varchar country
    }
```

Hay que conocer bien estas rutas para unir tablas:

- **Actor ↔ película:** `actor → film_actor → film` (relación N:N con tabla intermedia).
- **Película ↔ categoría:** `film → film_category → category` (N:N).
- **Película ↔ alquiler:** `film → inventory → rental`. Una película no se alquila directamente: se alquila una **copia** del inventario.
- **Alquiler ↔ pago:** `rental.rental_id = payment.rental_id`.
- **Cliente:** `customer_id` está en `rental` y en `payment`.

## Pasos seguidos

1. **Preparar el entorno.** Instalación de PostgreSQL y DBeaver y conexión de DBeaver con el servidor local.
2. **Crear la BBDD.** Desde DBeaver se crea una base de datos vacía y se ejecuta como script (Alt + X) el fichero `BBDD_Proyecto_shakila_sinuser.sql` del curso, que crea las tablas y carga los datos.
3. **Comprobar la carga.** Se cuentan las filas de las tablas principales (1.000 películas, 16.044 alquileres, 16.049 pagos) para confirmar que el script se ejecutó completo.
4. **Generar el esquema.** Diagrama entidad-relación de las 15 tablas con sus claves primarias y foráneas (carpeta `esquema/`). En DBeaver se consulta con clic derecho sobre el esquema `public` → *View Diagram*.
5. **Entender los datos antes de consultar.** Repaso de tablas, claves primarias y foráneas, y de los valores reales de algunas columnas: los textos están en mayúsculas, la clasificación por edades es de tipo `mpaa_rating` y `original_language_id` está vacía.
6. **Resolver las consultas por secciones.** De las consultas de una sola tabla a las relaciones, subconsultas, vistas y estructuras temporales, siguiendo las buenas prácticas del módulo: palabras clave en mayúsculas, comillas dobles en tablas y columnas, alias, sangrado y comentarios en las líneas menos evidentes.
7. **Validar los resultados.** Cada consulta se ha ejecutado y se ha revisado que el número de filas tenga sentido. Los resultados que parecen extraños se han investigado y se explican abajo.
8. **Documentar y entregar.** Redacción de este README y publicación del repositorio.

Para reproducirlo basta con cargar la BBDD del curso y ejecutar `DataProject_SQL_Logica.sql` entero en DBeaver. El script se puede ejecutar varias veces: la vista y las tablas temporales se borran antes de crearse.

## Decisiones e interpretación de los enunciados

- **Textos en mayúsculas.** Títulos y nombres están guardados en mayúsculas (`'EGG IGBY'`, `'TAMMY'`, `'JOHNNY'`). Se compara con el valor exacto; para el apellido "Allen" se usa `ILIKE` porque pide que lo *contenga*.
- **Consulta 4 (idioma original): 0 filas.** `original_language_id` es NULL en las 1.000 películas. `NULL = valor` nunca es verdadero, así que ninguna fila cumple. El script incluye la comprobación.
- **Consulta 11 (antepenúltimo alquiler).** 182 alquileres comparten la última fecha (2006-02-14 15:16:03). Para que el resultado sea estable se desempata por `rental_id`: el antepenúltimo es el alquiler 15875, que costó **2,99**.
- **Consulta 12 ('NC17').** En la BBDD el valor es `'NC-17'`. Escrito como en el enunciado, PostgreSQL da error porque la columna es de tipo `mpaa_rating` y no admite ese valor.
- **Consulta 21 (duración media del alquiler).** Admite dos lecturas y se resuelven ambas: los días que permite cada película (`rental_duration`, media **4,99 días**) y lo que de verdad duran los alquileres (`return_date - rental_date`, unos **5 días**).
- **Consulta 29 (cantidad en inventario).** `LEFT JOIN` para no perder las 42 películas sin copias, y `COUNT("inventory_id")` para que esas películas muestren 0 y no 1.
- **Consulta 33 (todas las películas y todos los alquileres).** Se usa `FULL JOIN` porque el enunciado pide las dos cosas completas; la unión pasa por `inventory`.
- **Consulta 41 (nombre más repetido).** Hay empate: **JULIA, KENNETH y PENELOPE** aparecen 4 veces. Se añade una consulta que devuelve todos los empatados en vez de quedarse con uno al azar.
- **Consulta 44 (CROSS JOIN film × category).** No aporta valor: genera 16.000 combinaciones (1.000 × 16), la mayoría falsas. La relación real está en `film_category`.
- **Consulta 45.** Se usa `DISTINCT` con `actor_id` porque hay dos actores distintos que se llaman SUSAN DAVIS.
- **Consulta 46 (actores sin películas): 0 filas.** Todos los actores tienen al menos una película.
- **Consulta 52 ("al menos 10 veces").** Se usa `>= 10`.
- **Consulta 55.** La fecha del primer alquiler de 'SPARTACUS CHEAPER' se calcula una sola vez en una CTE.
- **Consulta 59.** El resultado incluye la propia 'DANCING FEVER'; el script indica cómo excluirla.
- **Consulta 60 (al menos 7 películas distintas).** Cumplen los 599 clientes: el que menos ha alquilado tiene 12 películas distintas.
- **Consulta 62 (estrenadas en 2006).** Todas las películas tienen `release_year = 2006`, así que el recuento coincide con el total por categoría.

## Informe de análisis

### Catálogo

- **1.000 películas** en 16 categorías bastante equilibradas (de 51 a 74 títulos; Sports es la mayor con 74).
- **Duración:** entre 46 y 185 minutos, con una media de **115 minutos**. Solo 39 películas superan las 3 horas. Las categorías más largas de media son Sports (128 min) y Games (128 min).
- **Clasificación:** PG-13 es la más frecuente (223 películas), seguida de NC-17 (210). G es la menos frecuente (178).
- **Precios:** el precio medio de alquiler es de **2,98** (tres tarifas: 0,99, 2,99 y 4,99) y 659 películas están por encima de esa media. Reponer una película cuesta de media **19,98**, con una desviación de 6,05.
- **Actores:** 200 actores; GINA DEGENERES (42 películas) y WALTER TORN (41) son los únicos que superan las 40.

### Actividad y ventas

- **Ingresos totales: 67.416,51** a partir de 16.049 pagos (pago medio de 4,20, desviación 2,36).
- **16.044 alquileres** entre el 24 de mayo de 2005 y el 14 de febrero de 2006. La actividad se concentra en verano: **julio de 2005** es el mes con más alquileres (6.709) e ingresos (28.373,89), seguido de agosto (5.686). El día con más alquileres fue el 31 de julio de 2005 (679).
- **Categorías más alquiladas:** Sports (1.179 alquileres) y Animation (1.166). Sports es también la que más factura.
- **Películas más alquiladas:** BUCKET BROTHERHOOD (34 veces) y ROCKETEER MOTHER (33). 792 películas se han alquilado al menos 10 veces.
- **Clientes:** 599 clientes que alquilan una media de 26,8 películas (de 12 a 46). Los que más han gastado son KARL SEAL (221,55), ELEANOR HUNT (216,54) y CLARA SHAW (195,58).

### Calidad de los datos

Al revisar los resultados aparecen varios puntos que hay que tener en cuenta al interpretar cualquier análisis sobre esta BBDD:

- `original_language_id` está vacía en todas las películas y `release_year` vale 2006 en todas: esas columnas no sirven para segmentar.
- Los **182 alquileres de febrero de 2006** tienen exactamente la misma fecha y hora. Parece una carga masiva de datos, no actividad real, y distorsiona cualquier análisis por mes o por día.
- **183 alquileres** no tienen fecha de devolución (siguen abiertos).
- **24 pagos** son de importe 0.
- **42 películas** no tienen ninguna copia en el inventario, así que nunca se han podido alquilar, y **3 películas** no tienen actores asociados.

### Conclusiones

El negocio depende mucho del verano de 2005 y de unas pocas categorías (Sports, Animation, Sci-Fi). Los datos de 2006 no son comparables con los de 2005 por la carga de febrero. Las 42 películas sin inventario son catálogo que no genera ingresos y serían lo primero que habría que revisar.

## Conocimientos aplicados

| Requisito del proyecto | Dónde se ve |
|---|---|
| Manejo de DBeaver | Carga de la BBDD, diagrama del esquema, ejecución del script |
| Consultas de una sola tabla | 2–10, 12–16, 18, 21–28, 35–41 |
| Relaciones entre tablas | 11, 17, 19, 20, 29–34, 42–45, 47, 49, 50, 53, 54, 57, 61–64 |
| Subconsultas | 24, 27, 41, 46, 55, 56, 58, 59 |
| Vistas | 48 |
| Estructuras de datos temporales | 51, 52 (tablas temporales) y 55 (CTE) |
| Buenas prácticas | Todo el script: mayúsculas, comillas dobles, alias, sangrado, comentarios |

## Resumen de resultados por consulta

| Nº | Enunciado | Técnica | Resultado |
|---|---|---|---|
| 1 | Crea el esquema de la BBDD. | Esquema (DBeaver) | Diagrama ER en esquema/ |
| 2 | Muestra los nombres de todas las películas con una clasificación por edades de 'R'. | Una tabla · filtros | 195 filas |
| 3 | Encuentra los nombres de los actores que tengan un "actor_id" entre 30 y 40. | Una tabla · filtros | 11 filas |
| 4 | Obtén las películas cuyo idioma coincide con el idioma original. | Una tabla · filtros | 0 filas (original_language_id es NULL en todas) |
| 5 | Ordena las películas por duración de forma ascendente. | Orden / GROUP BY | 1000 filas (la más corta dura 46 min) |
| 6 | Encuentra el nombre y apellido de los actores que tengan 'Allen' en su apellido. | Una tabla · filtros | 3 filas |
| 7 | Encuentra la cantidad total de películas en cada clasificación de la tabla "film" y muestra la clasificación junto con el recuento. | Orden / GROUP BY | 5 filas |
| 8 | Encuentra el título de todas las películas que son 'PG-13' o tienen una duración mayor a 3 horas en la tabla film. | Una tabla · filtros | 253 filas |
| 9 | Encuentra la variabilidad de lo que costaría reemplazar las películas. | Agregación | Varianza 36,61 · desviación 6,05 |
| 10 | Encuentra la mayor y menor duración de una película de nuestra BBDD. | Agregación | 185 y 46 minutos |
| 11 | Encuentra lo que costó el antepenúltimo alquiler ordenado por día. | Orden / GROUP BY | 1 fila: 2,99 (rental 15875) con el desempate |
| 12 | Encuentra el título de las películas en la tabla "film" que no sean ni 'NC17' ni 'G' en cuanto a su clasificación. | Una tabla · filtros | 612 filas |
| 13 | Encuentra el promedio de duración de las películas para cada clasificación de la tabla film y muestra la clasificación junto con el promedio de duración. | Orden / GROUP BY | 5 filas |
| 14 | Encuentra el título de todas las películas que tengan una duración mayor a 180 minutos. | Una tabla · filtros | 39 filas |
| 15 | ¿Cuánto dinero ha generado en total la empresa? | Agregación | 67.416,51 |
| 16 | Muestra los 10 clientes con mayor valor de id. | Orden / GROUP BY | 10 filas (del 599 hacia abajo) |
| 17 | Encuentra el nombre y apellido de los actores que aparecen en la película con título 'Egg Igby'. | JOINs | 5 filas |
| 18 | Selecciona todos los nombres de las películas únicos. | Una tabla · filtros | 1000 filas (no hay títulos repetidos) |
| 19 | Encuentra el título de las películas que son comedias y tienen una duración mayor a 180 minutos en la tabla "film". | JOINs | 3 filas |
| 20 | Encuentra las categorías de películas que tienen un promedio de duración superior a 110 minutos y muestra el nombre de la categoría junto con el promedio de duración. | Orden / GROUP BY | 13 filas |
| 21 | ¿Cuál es la media de duración del alquiler de las películas? | Agregación | 4,99 días permitidos · ~5 días reales |
| 22 | Crea una columna con el nombre y apellidos de todos los actores y actrices. | CONCAT | 200 filas |
| 23 | Números de alquiler por día, ordenados por cantidad de alquiler de forma descendente. | Orden / GROUP BY | 41 días (el máximo: 2005-07-31 con 679) |
| 24 | Encuentra las películas con una duración superior al promedio. | Subconsultas | 489 filas |
| 25 | Averigua el número de alquileres registrados por mes. | Orden / GROUP BY | 5 meses |
| 26 | Encuentra el promedio, la desviación estándar y varianza del total pagado. | Agregación | 4,20 · 2,36 · 5,58 |
| 27 | ¿Qué películas se alquilan por encima del precio medio? | Subconsultas | 659 filas |
| 28 | Muestra el id de los actores que hayan participado en más de 40 películas. | Orden / GROUP BY | 2 filas (107 y 102) |
| 29 | Obtener todas las películas y, si están disponibles en el inventario, mostrar la cantidad disponible. | JOINs | 1000 filas (42 con 0 copias) |
| 30 | Obtener los actores y el número de películas en las que ha actuado. | JOINs | 200 filas |
| 31 | Obtener todas las películas y mostrar los actores que han actuado en ellas, incluso si algunas películas no tienen actores asociados. | JOINs | 5465 filas (3 películas sin actores) |
| 32 | Obtener todos los actores y mostrar las películas en las que han actuado, incluso si algunos actores no han actuado en ninguna película. | JOINs | 5462 filas |
| 33 | Obtener todas las películas que tenemos y todos los registros de alquiler. | JOINs | 16087 filas |
| 34 | Encuentra los 5 clientes que más dinero se hayan gastado con nosotros. | Orden / GROUP BY | 5 filas (KARL SEAL, 221,55) |
| 35 | Selecciona todos los actores cuyo primer nombre es 'Johnny'. | Una tabla · filtros | 2 filas |
| 36 | Renombra la columna "first_name" como Nombre y "last_name" como Apellido. | Una tabla · filtros | 200 filas |
| 37 | Encuentra el ID del actor más bajo y más alto en la tabla actor. | Agregación | 1 y 200 |
| 38 | Cuenta cuántos actores hay en la tabla "actor". | Agregación | 200 |
| 39 | Selecciona todos los actores y ordénalos por apellido en orden ascendente. | Orden / GROUP BY | 200 filas |
| 40 | Selecciona las primeras 5 películas de la tabla "film". | Orden / GROUP BY | 5 filas |
| 41 | Agrupa los actores por su nombre y cuenta cuántos actores tienen el mismo nombre. ¿Cuál es el nombre más repetido? | GROUP BY + subconsulta | Empate a 4: PENELOPE, KENNETH y JULIA |
| 42 | Encuentra todos los alquileres y los nombres de los clientes que los realizaron. | JOINs | 16044 filas |
| 43 | Muestra todos los clientes y sus alquileres si existen, incluyendo aquellos que no tienen alquileres. | JOINs | 16044 filas (todos tienen alquileres) |
| 44 | Realiza un CROSS JOIN entre las tablas film y category. ¿Aporta valor esta consulta? ¿Por qué? Deja después de la consulta la contestación. | JOINs | 16000 filas |
| 45 | Encuentra los actores que han participado en películas de la categoría 'Action'. | JOINs | 166 actores (dos se llaman SUSAN DAVIS) |
| 46 | Encuentra todos los actores que no han participado en películas. | NOT EXISTS | 0 filas: todos tienen al menos una |
| 47 | Selecciona el nombre de los actores y la cantidad de películas en las que han participado. | JOINs | 200 filas |
| 48 | Crea una vista llamada "actor_num_peliculas" que muestre los nombres de los actores y el número de películas en las que han participado. | Vista | 200 filas |
| 49 | Calcula el número total de alquileres realizados por cada cliente. | Orden / GROUP BY | 599 filas |
| 50 | Calcula la duración total de las películas en la categoría 'Action'. | JOINs | 7143 minutos |
| 51 | Crea una tabla temporal llamada "cliente_rentas_temporal" para almacenar el total de alquileres por cliente. | Tabla temporal | 599 filas |
| 52 | Crea una tabla temporal llamada "peliculas_alquiladas" que almacene las películas que han sido alquiladas al menos 10 veces. | Tabla temporal | 792 filas |
| 53 | Encuentra el título de las películas que han sido alquiladas por el cliente con el nombre 'Tammy Sanders' y que aún no se han devuelto. Ordena los resultados alfabéticamente por título de película. | JOINs | 3 filas |
| 54 | Encuentra los nombres de los actores que han actuado en al menos una película que pertenece a la categoría 'Sci-Fi'. Ordena los resultados alfabéticamente por apellido. | JOINs | 166 filas |
| 55 | Encuentra el nombre y apellido de los actores que han actuado en películas que se alquilaron después de que la película 'Spartacus Cheaper' se alquilara por primera vez. Ordena los resultados alfabéticamente por apellido. | Subconsulta + CTE | 199 filas |
| 56 | Encuentra el nombre y apellido de los actores que no han actuado en ninguna película de la categoría 'Music'. | NOT EXISTS | 56 filas |
| 57 | Encuentra el título de todas las películas que fueron alquiladas por más de 8 días. | JOINs | 876 filas |
| 58 | Encuentra el título de todas las películas que son de la misma categoría que 'Animation'. | Subconsulta | 66 filas |
| 59 | Encuentra los nombres de las películas que tienen la misma duración que la película con el título 'Dancing Fever'. Ordena los resultados alfabéticamente por título de película. | Subconsultas | 8 filas (incluida ella misma) |
| 60 | Encuentra los nombres de los clientes que han alquilado al menos 7 películas distintas. Ordena los resultados alfabéticamente por apellido. | Orden / GROUP BY | 599 filas: todos cumplen |
| 61 | Encuentra la cantidad total de películas alquiladas por categoría y muestra el nombre de la categoría junto con el recuento de alquileres. | JOINs | 16 filas (Sports, 1179) |
| 62 | Encuentra el número de películas por categoría estrenadas en 2006. | Orden / GROUP BY | 16 filas (todas las películas son de 2006) |
| 63 | Obtén todas las combinaciones posibles de trabajadores con las tiendas que tenemos. | JOINs | 4 filas (2 × 2) |
| 64 | Encuentra la cantidad total de películas alquiladas por cada cliente y muestra el ID del cliente, su nombre y apellido junto con la cantidad de películas alquiladas. | JOINs | 599 filas |
