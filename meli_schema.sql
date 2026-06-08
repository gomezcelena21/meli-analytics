-- ================================================================
--  MERCADO LIBRE ARGENTINA — ESQUEMA SQL
--  Base de datos: meli_analytics
--  Motor: PostgreSQL (compatible con MySQL con ajustes menores)
-- ================================================================


-- ─────────────────────────────────────────────
-- CREACIÓN DE BASE DE DATOS
-- ─────────────────────────────────────────────

CREATE DATABASE meli_analytics
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE meli_analytics;


-- ─────────────────────────────────────────────
-- TABLA 1: dim_sellers (Dimensión de Vendedores)
-- ─────────────────────────────────────────────
-- Tabla de dimensión: un registro por vendedor único.
-- Se puede enriquecer con datos de reputación via /users/{seller_id}

CREATE TABLE dim_sellers (
    seller_id       BIGINT          PRIMARY KEY,
    nickname        VARCHAR(100),
    seller_type     VARCHAR(50),            -- oficial, platinum, etc.
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP
);


-- ─────────────────────────────────────────────
-- TABLA 2: dim_categories (Dimensión de Categorías)
-- ─────────────────────────────────────────────

CREATE TABLE dim_categories (
    category_id     VARCHAR(20)     PRIMARY KEY,    -- Ej: MLA1055
    category_name   VARCHAR(150),
    parent_id       VARCHAR(20),
    path_from_root  TEXT
);


-- ─────────────────────────────────────────────
-- TABLA 3: dim_locations (Dimensión de Ubicaciones)
-- ─────────────────────────────────────────────

CREATE TABLE dim_locations (
    location_id     INT             AUTO_INCREMENT PRIMARY KEY,
    city            VARCHAR(100),
    state           VARCHAR(100),
    country         VARCHAR(50)     DEFAULT 'Argentina',
    UNIQUE KEY uq_location (city, state)
);


-- ─────────────────────────────────────────────
-- TABLA 4: fact_products (Tabla de Hechos — Core)
-- ─────────────────────────────────────────────
-- Cada fila = una publicación en un momento de extracción.
-- Permite análisis histórico si se inserta con la fecha de extracción.

CREATE TABLE fact_products (
    id                  INT             AUTO_INCREMENT PRIMARY KEY,

    -- Identificadores
    item_id             VARCHAR(20)     NOT NULL,
    site_id             VARCHAR(5)      DEFAULT 'MLA',

    -- Claves foráneas
    seller_id           BIGINT,
    category_id         VARCHAR(20),
    location_id         INT,

    -- Descripción
    title               VARCHAR(500),
    listing_type_id     VARCHAR(30),    -- gold_pro, gold_special, free, etc.
    condition           ENUM('new','used','not_specified'),
    permalink           TEXT,

    -- Precios
    price               DECIMAL(15, 2),
    original_price      DECIMAL(15, 2),
    currency_id         VARCHAR(5)      DEFAULT 'ARS',
    has_discount        BOOLEAN         DEFAULT FALSE,
    discount_pct        DECIMAL(5, 2),

    -- Stock y demanda
    available_quantity  INT,
    sold_quantity       INT             DEFAULT 0,

    -- Envío
    free_shipping       BOOLEAN         DEFAULT FALSE,
    shipping_mode       VARCHAR(30),
    store_pickup        BOOLEAN         DEFAULT FALSE,

    -- Atributos del producto
    brand               VARCHAR(100),
    model               VARCHAR(150),
    ram                 VARCHAR(20),
    storage             VARCHAR(20),
    color               VARCHAR(50),
    operating_system    VARCHAR(50),

    -- Metadata ETL
    extracted_at        TIMESTAMP       NOT NULL,
    inserted_at         TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    FOREIGN KEY (seller_id)   REFERENCES dim_sellers(seller_id),
    FOREIGN KEY (category_id) REFERENCES dim_categories(category_id),
    FOREIGN KEY (location_id) REFERENCES dim_locations(location_id),
    INDEX idx_extracted_at  (extracted_at),
    INDEX idx_brand         (brand),
    INDEX idx_price         (price),
    INDEX idx_seller        (seller_id)
);


-- ─────────────────────────────────────────────
-- TABLA 5: fact_extractions (Log de ejecuciones del pipeline)
-- ─────────────────────────────────────────────
-- Permite auditar cada corrida del pipeline.

CREATE TABLE fact_extractions (
    extraction_id       INT             AUTO_INCREMENT PRIMARY KEY,
    query               VARCHAR(100),
    total_items         INT,
    new_items           INT,
    start_time          TIMESTAMP,
    end_time            TIMESTAMP,
    status              ENUM('success','partial','failed'),
    notes               TEXT
);


-- ================================================================
--  CARGA DESDE CSV (simulación del proceso ETL con Python/SQL)
-- ================================================================
-- En Python usarías:
--
--   import pandas as pd
--   from sqlalchemy import create_engine
--
--   engine = create_engine("mysql+pymysql://user:pass@host/meli_analytics")
--   df.to_sql("fact_products", con=engine, if_exists="append", index=False)
--
-- O en MySQL directamente:
--
--   LOAD DATA INFILE '/path/to/meli_celular_20250101.csv'
--   INTO TABLE fact_products
--   FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
--   LINES TERMINATED BY '\n'
--   IGNORE 1 ROWS;
-- ================================================================


-- ================================================================
--  CONSULTAS ANALÍTICAS
-- ================================================================


-- ── ANÁLISIS 1: Precio promedio por marca (top 10 más vendidas)
SELECT
    brand,
    COUNT(*)                        AS total_publicaciones,
    ROUND(AVG(price), 0)            AS precio_promedio,
    ROUND(MEDIAN(price), 0)         AS precio_mediano,
    MIN(price)                      AS precio_minimo,
    MAX(price)                      AS precio_maximo,
    SUM(sold_quantity)              AS ventas_totales,
    ROUND(AVG(discount_pct), 1)     AS descuento_promedio_pct
FROM fact_products
WHERE brand IS NOT NULL
GROUP BY brand
ORDER BY ventas_totales DESC
LIMIT 10;


-- ── ANÁLISIS 2: Distribución por rango de precios
SELECT
    CASE
        WHEN price < 50000              THEN '< 50K'
        WHEN price BETWEEN 50000 AND 149999  THEN '50K - 150K'
        WHEN price BETWEEN 150000 AND 299999 THEN '150K - 300K'
        WHEN price BETWEEN 300000 AND 599999 THEN '300K - 600K'
        ELSE '> 600K'
    END                             AS rango_precio,
    COUNT(*)                        AS cantidad,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS porcentaje
FROM fact_products
GROUP BY rango_precio
ORDER BY MIN(price);


-- ── ANÁLISIS 3: Top vendedores por volumen de ventas
SELECT
    s.nickname,
    COUNT(p.item_id)                AS publicaciones,
    SUM(p.sold_quantity)            AS ventas_totales,
    ROUND(AVG(p.price), 0)          AS ticket_promedio,
    SUM(p.free_shipping)            AS con_envio_gratis
FROM fact_products p
JOIN dim_sellers s ON p.seller_id = s.seller_id
GROUP BY s.seller_id, s.nickname
ORDER BY ventas_totales DESC
LIMIT 15;


-- ── ANÁLISIS 4: Demanda por provincia
SELECT
    l.state,
    COUNT(p.item_id)                AS publicaciones,
    SUM(p.sold_quantity)            AS ventas,
    ROUND(AVG(p.price), 0)          AS precio_promedio,
    ROUND(SUM(p.free_shipping) * 100.0 / COUNT(*), 1) AS pct_envio_gratis
FROM fact_products p
JOIN dim_locations l ON p.location_id = l.location_id
GROUP BY l.state
ORDER BY ventas DESC;


-- ── ANÁLISIS 5: Impacto del envío gratis en ventas
SELECT
    free_shipping,
    COUNT(*)                        AS publicaciones,
    ROUND(AVG(sold_quantity), 1)    AS ventas_promedio,
    ROUND(AVG(price), 0)            AS precio_promedio
FROM fact_products
GROUP BY free_shipping;


-- ── ANÁLISIS 6: Productos con mayor descuento (oportunidades)
SELECT
    item_id,
    title,
    brand,
    price,
    original_price,
    discount_pct,
    sold_quantity
FROM fact_products
WHERE has_discount = TRUE
    AND discount_pct >= 20
ORDER BY discount_pct DESC
LIMIT 20;


-- ── ANÁLISIS 7: Evolución de precios en el tiempo (requiere múltiples extracciones)
SELECT
    DATE(extracted_at)              AS fecha,
    brand,
    ROUND(AVG(price), 0)            AS precio_promedio,
    COUNT(*)                        AS publicaciones_activas
FROM fact_products
WHERE brand IN ('samsung', 'motorola', 'apple', 'xiaomi')
GROUP BY DATE(extracted_at), brand
ORDER BY fecha, brand;


-- ── ANÁLISIS 8: Índice de competitividad (precio vs ventas)
-- Productos baratos con muchas ventas = alta rotación (oportunidad de mercado)
SELECT
    title,
    brand,
    price,
    sold_quantity,
    available_quantity,
    ROUND(price / NULLIF(sold_quantity, 0), 2)  AS precio_por_venta,
    free_shipping
FROM fact_products
WHERE sold_quantity > 10
ORDER BY precio_por_venta ASC
LIMIT 20;


-- ── ANÁLISIS 9: % de nuevos vs usados por marca
SELECT
    brand,
    COUNT(*)                                                AS total,
    SUM(CASE WHEN condition = 'new'  THEN 1 ELSE 0 END)   AS nuevos,
    SUM(CASE WHEN condition = 'used' THEN 1 ELSE 0 END)   AS usados,
    ROUND(SUM(CASE WHEN condition = 'new' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_nuevos
FROM fact_products
WHERE brand IS NOT NULL
GROUP BY brand
HAVING total >= 10
ORDER BY total DESC;


-- ── ANÁLISIS 10: KPIs ejecutivos (para portada del dashboard)
SELECT
    COUNT(DISTINCT item_id)         AS total_publicaciones,
    COUNT(DISTINCT seller_id)       AS vendedores_activos,
    ROUND(AVG(price), 0)            AS precio_promedio_ars,
    SUM(sold_quantity)              AS total_unidades_vendidas,
    ROUND(SUM(free_shipping) * 100.0 / COUNT(*), 1) AS pct_envio_gratis,
    ROUND(SUM(has_discount) * 100.0 / COUNT(*), 1)  AS pct_con_descuento
FROM fact_products;