-- =====================================================================
-- Script 02: carga de datos - Barrio Brasil (Bosa)
-- Ejecutar DESPUÉS de 01_esquema.sql (usa los ids generados desde 1).
-- TODOS los datos de predios, construcciones y avalúos son SINTÉTICOS.
-- No contiene nombres de propietarios ni identificadores personales.
-- =====================================================================

BEGIN;

-- 1) Fuentes ----------------------------------------------------------
INSERT INTO fuente (nombre, tipo, url, fecha_consulta, observacion) VALUES
('Datos sintéticos generados para el proyecto académico', 'SINTETICO', NULL, NULL,
 'Predios, construcciones y avalúos inventados; no representan inmuebles reales.'),
('Secretaría Distrital de Planeación - Diagnóstico localidad de Bosa', 'OFICIAL',
 'https://www.sdp.gov.co/sites/default/files/07_bosa_final.pdf', DATE '2026-12-04',
 'Referencia de ubicación de Bosa Brasil en la UPZ 84. Verificar en Mapas Bogotá/IDECA.'),
('Cálculo propio a partir de avalúos sintéticos', 'DERIVADO', NULL, DATE '2026-12-04',
 'Mediana por manzana calculada con percentile_cont sobre datos sintéticos.');

-- 2) Catálogo de usos --------------------------------------------------
INSERT INTO uso (nombre, descripcion) VALUES
('Residencial',        'Vivienda unifamiliar o multifamiliar'),
('Comercial',          'Local o establecimiento de comercio'),
('Mixto',              'Vivienda con local comercial'),
('Lote sin construir', 'Lote sin edificación'),
('Dotacional',         'Equipamiento comunal o institucional');

-- 3) Barrio -----------------------------------------------------------
INSERT INTO barrio (nombre, localidad, upz, id_fuente) VALUES
('Brasil', 'Bosa', 'UPZ 84 - Bosa Occidental', 2);

-- 4) Manzanas (códigos sintéticos) ------------------------------------
INSERT INTO manzana (codigo_manzana, id_barrio, id_fuente) VALUES
('BR-M01', 1, 1),
('BR-M02', 1, 1),
('BR-M03', 1, 1),
('BR-M04', 1, 1);

-- 5) Predios (20) -----------------------------------------------------
-- (codigo, manzana, direccion, uso, area_lote, estrato, fuente)
INSERT INTO predio (codigo_predio, id_manzana, direccion, id_uso, area_lote_m2, estrato, id_fuente) VALUES
('BR-M01-001', 1, 'Calle 65 Sur # 87-10',  1,  72.00, 2, 1),
('BR-M01-002', 1, 'Calle 65 Sur # 87-18',  1,  80.50, 2, 1),
('BR-M01-003', 1, 'Calle 65 Sur # 87-26',  1,  96.00, 2, 1),
('BR-M01-004', 1, 'Calle 65 Sur # 87-34',  2,  64.00, 2, 1),
('BR-M01-005', 1, 'Calle 65 Sur # 87-42',  3, 110.25, 2, 1),
('BR-M01-006', 1, 'Calle 65 Sur # 87-50',  4,  88.00, 2, 1),
('BR-M02-001', 2, 'Carrera 88 # 64-12 Sur', 1,  70.00, 2, 1),
('BR-M02-002', 2, 'Carrera 88 # 64-20 Sur', 1,  75.50, 2, 1),
('BR-M02-003', 2, 'Carrera 88 # 64-28 Sur', 1,  84.00, 2, 1),
('BR-M02-004', 2, 'Carrera 88 # 64-36 Sur', 2,  60.00, 2, 1),
('BR-M02-005', 2, 'Carrera 88 # 64-44 Sur', 1,  92.75, 2, 1),
('BR-M03-001', 3, 'Carrera 89 # 65-05 Sur', 1,  68.00, 2, 1),
('BR-M03-002', 3, 'Carrera 89 # 65-13 Sur', 1,  72.00, 2, 1),
('BR-M03-003', 3, 'Carrera 89 # 65-21 Sur', 3, 100.00, 2, 1),
('BR-M03-004', 3, 'Carrera 89 # 65-29 Sur', 5, 240.00, 2, 1),
('BR-M03-005', 3, 'Carrera 89 # 65-37 Sur', 1,  78.40, 2, 1),
('BR-M04-001', 4, 'Calle 64 Sur # 88-08',  1,  66.00, 2, 1),
('BR-M04-002', 4, 'Calle 64 Sur # 88-16',  1,  74.30, 2, 1),
('BR-M04-003', 4, 'Calle 64 Sur # 88-24',  4, 120.00, 2, 1),
('BR-M04-004', 4, 'Calle 64 Sur # 88-32',  2,  58.50, 2, 1);

-- 6) Construcciones (19) ----------------------------------------------
-- (predio, uso, pisos, area_construida, año, fuente)
INSERT INTO construccion (id_predio, id_uso, num_pisos, area_construida_m2, anio_construccion, id_fuente) VALUES
( 1, 1, 2, 118.00, 2005, 1),
( 1, 2, 1,  30.00, 2018, 1),   -- segundo cuerpo: local comercial en el mismo predio
( 2, 1, 2, 140.00, 2008, 1),
( 3, 1, 3, 205.50, 2012, 1),
( 4, 2, 1,  58.00, 1999, 1),
( 5, 3, 3, 240.00, 2015, 1),
( 7, 1, 2, 125.00, 2003, 1),
( 8, 1, 2, 130.00, 2006, 1),
( 9, 1, 3, 190.00, 2011, 1),
(10, 2, 2, 105.00, 2001, 1),
(11, 1, 2, 150.00, 2009, 1),
(12, 1, 1,  60.00, 1998, 1),
(13, 1, 2, 128.00, 2010, 1),
(14, 3, 3, 260.00, 2014, 1),
(15, 5, 1, 190.00, 2007, 1),
(16, 1, 2, 135.00, 2004, 1),
(17, 1, 2, 112.00, 2002, 1),
(18, 1, 2, 133.00, 2007, 1),
(20, 2, 1,  52.00, 2000, 1);

-- 7) Avalúos SINTÉTICOS por predio y vigencia (2024-2026) -------------
-- valor = (área lote x 1.050.000 + área construida x 1.250.000)
--         x factor de vigencia x variación determinística de +-5 %
INSERT INTO avaluo_predio (id_predio, vigencia, valor_avaluo, es_sintetico, id_fuente)
SELECT p.id_predio,
       v.vigencia,
       ROUND((p.area_lote_m2 * 1050000 + COALESCE(c.area, 0) * 1250000)
             * v.factor
             * (1 + ((p.id_predio * 7) % 11 - 5) / 100.0), -3),
       TRUE,
       1
FROM predio p
CROSS JOIN (VALUES (2024, 1.00), (2025, 1.05), (2026, 1.10)) AS v(vigencia, factor)
LEFT JOIN (SELECT id_predio, SUM(area_construida_m2) AS area
           FROM construccion GROUP BY id_predio) c
       ON c.id_predio = p.id_predio;

-- 8) Indicadores agregados de manzana (tabla aparte) ------------------
INSERT INTO indicador_manzana (id_manzana, vigencia, mediana_avaluo, num_predios_base, id_fuente)
SELECT p.id_manzana,
       a.vigencia,
       ROUND((percentile_cont(0.5) WITHIN GROUP (ORDER BY a.valor_avaluo))::numeric, 0),
       COUNT(*),
       3
FROM avaluo_predio a
JOIN predio p ON p.id_predio = a.id_predio
GROUP BY p.id_manzana, a.vigencia;

COMMIT;

-- Verificación de cargas esperadas: 3 / 5 / 1 / 4 / 20 / 19 / 60 / 12
SELECT 'fuente' AS tabla, COUNT(*) FROM fuente
UNION ALL SELECT 'uso', COUNT(*) FROM uso
UNION ALL SELECT 'barrio', COUNT(*) FROM barrio
UNION ALL SELECT 'manzana', COUNT(*) FROM manzana
UNION ALL SELECT 'predio', COUNT(*) FROM predio
UNION ALL SELECT 'construccion', COUNT(*) FROM construccion
UNION ALL SELECT 'avaluo_predio', COUNT(*) FROM avaluo_predio
UNION ALL SELECT 'indicador_manzana', COUNT(*) FROM indicador_manzana;
