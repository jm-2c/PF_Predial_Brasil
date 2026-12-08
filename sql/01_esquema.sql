-- =====================================================================
-- PROYECTO INTEGRADOR DE BASES DE DATOS
-- Sistema de información predial - Barrio Brasil, localidad de Bosa
-- Script 01: esquema (tablas, claves, restricciones, índices)
-- Motor: PostgreSQL 14+   |   Ejecutar en pgAdmin > Query Tool
-- ATENCIÓN: borra y recrea las tablas del proyecto.
-- =====================================================================

DROP TABLE IF EXISTS indicador_manzana CASCADE;
DROP TABLE IF EXISTS avaluo_predio     CASCADE;
DROP TABLE IF EXISTS construccion      CASCADE;
DROP TABLE IF EXISTS predio            CASCADE;
DROP TABLE IF EXISTS manzana           CASCADE;
DROP TABLE IF EXISTS barrio            CASCADE;
DROP TABLE IF EXISTS uso               CASCADE;
DROP TABLE IF EXISTS fuente            CASCADE;

-- ---------- Catálogo de fuentes de información ----------------------
CREATE TABLE fuente (
    id_fuente       SERIAL       PRIMARY KEY,
    nombre          VARCHAR(150) NOT NULL UNIQUE,
    tipo            VARCHAR(12)  NOT NULL
                    CHECK (tipo IN ('OFICIAL','SINTETICO','DERIVADO')),
    url             VARCHAR(300),
    fecha_consulta  DATE,
    observacion     VARCHAR(300)
);

-- ---------- Catálogo de usos (evita dependencia transitiva) ---------
CREATE TABLE uso (
    id_uso      SERIAL      PRIMARY KEY,
    nombre      VARCHAR(40) NOT NULL UNIQUE,
    descripcion VARCHAR(120)
);

-- ---------- Barrio ---------------------------------------------------
CREATE TABLE barrio (
    id_barrio   SERIAL       PRIMARY KEY,
    nombre      VARCHAR(80)  NOT NULL UNIQUE,
    localidad   VARCHAR(60)  NOT NULL,
    upz         VARCHAR(60)  NOT NULL,
    id_fuente   INTEGER      NOT NULL REFERENCES fuente(id_fuente)
);

-- ---------- Manzana --------------------------------------------------
CREATE TABLE manzana (
    id_manzana      SERIAL      PRIMARY KEY,
    codigo_manzana  VARCHAR(20) NOT NULL UNIQUE,
    id_barrio       INTEGER     NOT NULL REFERENCES barrio(id_barrio),
    id_fuente       INTEGER     NOT NULL REFERENCES fuente(id_fuente)
);

-- ---------- Predio ---------------------------------------------------
CREATE TABLE predio (
    id_predio      SERIAL        PRIMARY KEY,
    codigo_predio  VARCHAR(25)   NOT NULL UNIQUE,
    id_manzana     INTEGER       NOT NULL REFERENCES manzana(id_manzana),
    direccion      VARCHAR(80)   NOT NULL UNIQUE,
    id_uso         INTEGER       NOT NULL REFERENCES uso(id_uso),
    area_lote_m2   NUMERIC(10,2) NOT NULL CHECK (area_lote_m2 > 0),
    estrato        SMALLINT      CHECK (estrato BETWEEN 1 AND 6),
    id_fuente      INTEGER       NOT NULL REFERENCES fuente(id_fuente)
);

-- ---------- Construcción --------------------------------------------
CREATE TABLE construccion (
    id_construccion     SERIAL        PRIMARY KEY,
    id_predio           INTEGER       NOT NULL REFERENCES predio(id_predio)
                                      ON DELETE CASCADE,
    id_uso              INTEGER       NOT NULL REFERENCES uso(id_uso),
    num_pisos           SMALLINT      NOT NULL CHECK (num_pisos BETWEEN 1 AND 30),
    area_construida_m2  NUMERIC(10,2) NOT NULL CHECK (area_construida_m2 > 0),
    anio_construccion   SMALLINT      CHECK (anio_construccion BETWEEN 1900 AND 2100),
    id_fuente           INTEGER       NOT NULL REFERENCES fuente(id_fuente)
);

-- ---------- Avalúo predial (individual, por vigencia) ---------------
CREATE TABLE avaluo_predio (
    id_avaluo     SERIAL        PRIMARY KEY,
    id_predio     INTEGER       NOT NULL REFERENCES predio(id_predio)
                                ON DELETE CASCADE,
    vigencia      SMALLINT      NOT NULL CHECK (vigencia BETWEEN 2000 AND 2100),
    valor_avaluo  NUMERIC(15,0) NOT NULL CHECK (valor_avaluo > 0),  -- COP
    es_sintetico  BOOLEAN       NOT NULL DEFAULT TRUE,
    id_fuente     INTEGER       NOT NULL REFERENCES fuente(id_fuente),
    UNIQUE (id_predio, vigencia)
);

-- ---------- Indicadores agregados por manzana (tabla aparte) --------
-- La mediana de manzana NO es el avalúo individual de un predio.
CREATE TABLE indicador_manzana (
    id_indicador      SERIAL        PRIMARY KEY,
    id_manzana        INTEGER       NOT NULL REFERENCES manzana(id_manzana),
    vigencia          SMALLINT      NOT NULL CHECK (vigencia BETWEEN 2000 AND 2100),
    mediana_avaluo    NUMERIC(15,0) NOT NULL CHECK (mediana_avaluo > 0),
    num_predios_base  INTEGER       NOT NULL CHECK (num_predios_base > 0),
    id_fuente         INTEGER       NOT NULL REFERENCES fuente(id_fuente),
    UNIQUE (id_manzana, vigencia)
);

-- ---------- Índices para búsquedas y joins ---------------------------
CREATE INDEX idx_predio_manzana   ON predio(id_manzana);
CREATE INDEX idx_predio_direccion ON predio (LOWER(direccion));
CREATE INDEX idx_constr_predio    ON construccion(id_predio);
CREATE INDEX idx_avaluo_predio    ON avaluo_predio(id_predio);

-- Verificación: deben aparecer 8 tablas
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;
