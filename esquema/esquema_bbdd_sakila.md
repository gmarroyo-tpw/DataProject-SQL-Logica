# Esquema de la BBDD Sakila

Diagrama entidad-relación de las 15 tablas de la base de datos del proyecto, con sus claves primarias (PK) y foráneas (FK). Se omite la columna `last_update`, presente en todas las tablas. En DBeaver se obtiene con clic derecho sobre el esquema `public` → *View Diagram*.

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

Cada relación `A ||--o{ B` se lee "un registro de A se relaciona con cero o muchos de B" y la etiqueta es la columna que las une.
