-- =====================================================================
-- Script 03: consultas SQL - Barrio Brasil (Bosa)
-- Ejecute cada consulta seleccionándola y presionando F5 en pgAdmin.
-- Los valores de avalúo son SINTÉTICOS (COP).
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Listar los predios del barrio y sus direcciones
-- ---------------------------------------------------------------------
SELECT p.codigo_predio, p.direccion, m.codigo_manzana, b.nombre AS barrio
FROM predio p
JOIN manzana m ON m.id_manzana = p.id_manzana
JOIN barrio  b ON b.id_barrio  = m.id_barrio
WHERE b.nombre = 'Brasil'
ORDER BY p.codigo_predio;

-- ---------------------------------------------------------------------
-- 2. Buscar un predio por código o dirección
--    (cambie el texto 'M02-003' por el código o parte de la dirección)
-- ---------------------------------------------------------------------
SELECT p.codigo_predio, p.direccion, m.codigo_manzana, u.nombre AS uso,
       p.area_lote_m2
FROM predio p
JOIN manzana m ON m.id_manzana = p.id_manzana
JOIN uso     u ON u.id_uso     = p.id_uso
WHERE p.codigo_predio ILIKE '%' || 'M02-003' || '%'
   OR p.direccion     ILIKE '%' || 'M02-003' || '%';

-- Variante por dirección:
SELECT p.codigo_predio, p.direccion, m.codigo_manzana, u.nombre AS uso,
       p.area_lote_m2
FROM predio p
JOIN manzana m ON m.id_manzana = p.id_manzana
JOIN uso     u ON u.id_uso     = p.id_uso
WHERE p.codigo_predio ILIKE '%' || 'Carrera 89' || '%'
   OR p.direccion     ILIKE '%' || 'Carrera 89' || '%';

-- ---------------------------------------------------------------------
-- 3. Contar predios por manzana
-- ---------------------------------------------------------------------
SELECT m.codigo_manzana, COUNT(p.id_predio) AS num_predios
FROM manzana m
LEFT JOIN predio p ON p.id_manzana = m.id_manzana
GROUP BY m.codigo_manzana
ORDER BY m.codigo_manzana;

-- ---------------------------------------------------------------------
-- 4. Listar construcciones por predio, uso o área
-- ---------------------------------------------------------------------
SELECT p.codigo_predio, p.direccion, u.nombre AS uso_construccion,
       c.num_pisos, c.area_construida_m2, c.anio_construccion
FROM construccion c
JOIN predio p ON p.id_predio = c.id_predio
JOIN uso    u ON u.id_uso    = c.id_uso
ORDER BY p.codigo_predio, u.nombre, c.area_construida_m2 DESC;

-- 4b. Construcciones de un uso específico con área mínima (ej. Residencial > 130 m²)
SELECT p.codigo_predio, u.nombre AS uso, c.area_construida_m2
FROM construccion c
JOIN predio p ON p.id_predio = c.id_predio
JOIN uso    u ON u.id_uso    = c.id_uso
WHERE u.nombre = 'Residencial' AND c.area_construida_m2 > 130
ORDER BY c.area_construida_m2 DESC;

-- ---------------------------------------------------------------------
-- 5. Área total y promedio de los lotes (general y por manzana)
-- ---------------------------------------------------------------------
SELECT COUNT(*)                       AS num_predios,
       SUM(area_lote_m2)              AS area_total_m2,
       ROUND(AVG(area_lote_m2), 2)    AS area_promedio_m2
FROM predio;

SELECT m.codigo_manzana,
       SUM(p.area_lote_m2)            AS area_total_m2,
       ROUND(AVG(p.area_lote_m2), 2)  AS area_promedio_m2
FROM predio p
JOIN manzana m ON m.id_manzana = p.id_manzana
GROUP BY m.codigo_manzana
ORDER BY m.codigo_manzana;

-- ---------------------------------------------------------------------
-- 6. Avalúo de cada predio por vigencia (valores sintéticos)
-- ---------------------------------------------------------------------
SELECT p.codigo_predio, p.direccion, a.vigencia, a.valor_avaluo,
       CASE WHEN a.es_sintetico THEN 'Sintético' ELSE 'Autorizado' END AS origen,
       f.nombre AS fuente
FROM avaluo_predio a
JOIN predio p ON p.id_predio = a.id_predio
JOIN fuente f ON f.id_fuente = a.id_fuente
ORDER BY p.codigo_predio, a.vigencia;

-- ---------------------------------------------------------------------
-- 7. Avalúo promedio y suma de avalúos de los predios por manzana
--    (calculado desde avalúos individuales, no desde la mediana)
-- ---------------------------------------------------------------------
SELECT m.codigo_manzana, a.vigencia,
       COUNT(*)                        AS predios_con_avaluo,
       SUM(a.valor_avaluo)             AS suma_avaluos,
       ROUND(AVG(a.valor_avaluo), 0)   AS avaluo_promedio
FROM avaluo_predio a
JOIN predio  p ON p.id_predio  = a.id_predio
JOIN manzana m ON m.id_manzana = p.id_manzana
GROUP BY m.codigo_manzana, a.vigencia
ORDER BY m.codigo_manzana, a.vigencia;

-- ---------------------------------------------------------------------
-- 8. Manzanas con más de cierto número de predios (GROUP BY + HAVING)
--    (ejemplo: más de 4 predios)
-- ---------------------------------------------------------------------
SELECT m.codigo_manzana, COUNT(*) AS num_predios
FROM predio p
JOIN manzana m ON m.id_manzana = p.id_manzana
GROUP BY m.codigo_manzana
HAVING COUNT(*) > 4
ORDER BY num_predios DESC, m.codigo_manzana;

-- =====================================================================
-- CONSULTAS ECONÓMICAS ADICIONALES
-- =====================================================================

-- E1. Avalúo por metro cuadrado de lote, vigencia 2026 (de mayor a menor)
SELECT p.codigo_predio, p.area_lote_m2, a.valor_avaluo,
       ROUND(a.valor_avaluo / p.area_lote_m2, 0) AS avaluo_por_m2_lote
FROM avaluo_predio a
JOIN predio p ON p.id_predio = a.id_predio
WHERE a.vigencia = 2026
ORDER BY avaluo_por_m2_lote DESC;

-- E2. Variación porcentual del avalúo 2024 -> 2026 por predio
SELECT p.codigo_predio,
       a24.valor_avaluo AS avaluo_2024,
       a26.valor_avaluo AS avaluo_2026,
       ROUND((a26.valor_avaluo - a24.valor_avaluo) * 100.0 / a24.valor_avaluo, 2) AS variacion_pct
FROM predio p
JOIN avaluo_predio a24 ON a24.id_predio = p.id_predio AND a24.vigencia = 2024
JOIN avaluo_predio a26 ON a26.id_predio = p.id_predio AND a26.vigencia = 2026
ORDER BY variacion_pct DESC, p.codigo_predio;

-- E3. Indicador agregado por manzana (mediana, tabla aparte) frente al promedio
SELECT m.codigo_manzana, i.vigencia, i.mediana_avaluo,
       ROUND(AVG(a.valor_avaluo), 0) AS promedio_individual
FROM indicador_manzana i
JOIN manzana m ON m.id_manzana = i.id_manzana
JOIN predio  p ON p.id_manzana = m.id_manzana
JOIN avaluo_predio a ON a.id_predio = p.id_predio AND a.vigencia = i.vigencia
GROUP BY m.codigo_manzana, i.vigencia, i.mediana_avaluo
ORDER BY m.codigo_manzana, i.vigencia;

-- E4. Predio de mayor y menor avalúo en la vigencia 2026
(SELECT 'Mayor' AS tipo, p.codigo_predio, a.valor_avaluo
   FROM avaluo_predio a JOIN predio p ON p.id_predio = a.id_predio
  WHERE a.vigencia = 2026 ORDER BY a.valor_avaluo DESC LIMIT 1)
UNION ALL
(SELECT 'Menor', p.codigo_predio, a.valor_avaluo
   FROM avaluo_predio a JOIN predio p ON p.id_predio = a.id_predio
  WHERE a.vigencia = 2026 ORDER BY a.valor_avaluo ASC LIMIT 1);
