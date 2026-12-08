# Diccionario de datos — Barrio Brasil (Bosa)

Todos los valores de predios, construcciones y avalúos son **sintéticos**. Montos en pesos colombianos (COP).

## fuente
| Atributo | Tipo | Restricción | Descripción |
|---|---|---|---|
| id_fuente | SERIAL | PK | Identificador |
| nombre | VARCHAR(150) | NOT NULL, UNIQUE | Nombre de la fuente |
| tipo | VARCHAR(12) | CHECK OFICIAL/SINTETICO/DERIVADO | Naturaleza del dato |
| url | VARCHAR(300) | — | Enlace de consulta |
| fecha_consulta | DATE | — | Fecha en que se consultó |
| observacion | VARCHAR(300) | — | Notas de uso |

## uso
| Atributo | Tipo | Restricción | Descripción |
|---|---|---|---|
| id_uso | SERIAL | PK | Identificador |
| nombre | VARCHAR(40) | NOT NULL, UNIQUE | Residencial, Comercial, Mixto, Lote sin construir, Dotacional |
| descripcion | VARCHAR(120) | — | Explicación |

## barrio
| Atributo | Tipo | Restricción | Descripción |
|---|---|---|---|
| id_barrio | SERIAL | PK | Identificador |
| nombre | VARCHAR(80) | NOT NULL, UNIQUE | Nombre del barrio |
| localidad | VARCHAR(60) | NOT NULL | Localidad (Bosa) |
| upz | VARCHAR(60) | NOT NULL | Unidad de Planeamiento Zonal |
| id_fuente | INTEGER | FK → fuente | Origen del dato |

## manzana
| Atributo | Tipo | Restricción | Descripción |
|---|---|---|---|
| id_manzana | SERIAL | PK | Identificador |
| codigo_manzana | VARCHAR(20) | NOT NULL, UNIQUE | Código sintético (BR-M01…) |
| id_barrio | INTEGER | FK → barrio | Barrio al que pertenece |
| id_fuente | INTEGER | FK → fuente | Origen del dato |

## predio
| Atributo | Tipo | Restricción | Descripción |
|---|---|---|---|
| id_predio | SERIAL | PK | Identificador |
| codigo_predio | VARCHAR(25) | NOT NULL, UNIQUE | Código sintético (BR-M01-001…) |
| id_manzana | INTEGER | FK → manzana | Manzana |
| direccion | VARCHAR(80) | NOT NULL, UNIQUE | Dirección sintética |
| id_uso | INTEGER | FK → uso | Uso del predio |
| area_lote_m2 | NUMERIC(10,2) | CHECK > 0 | Área del lote en m² |
| estrato | SMALLINT | CHECK 1–6 | Estrato socioeconómico |
| id_fuente | INTEGER | FK → fuente | Origen del dato |

## construccion
| Atributo | Tipo | Restricción | Descripción |
|---|---|---|---|
| id_construccion | SERIAL | PK | Identificador |
| id_predio | INTEGER | FK → predio (ON DELETE CASCADE) | Predio |
| id_uso | INTEGER | FK → uso | Uso de la construcción |
| num_pisos | SMALLINT | CHECK 1–30 | Número de pisos |
| area_construida_m2 | NUMERIC(10,2) | CHECK > 0 | Área construida en m² |
| anio_construccion | SMALLINT | CHECK 1900–2100 | Año de construcción |
| id_fuente | INTEGER | FK → fuente | Origen del dato |

## avaluo_predio
| Atributo | Tipo | Restricción | Descripción |
|---|---|---|---|
| id_avaluo | SERIAL | PK | Identificador |
| id_predio | INTEGER | FK → predio (ON DELETE CASCADE) | Predio |
| vigencia | SMALLINT | CHECK 2000–2100; UNIQUE con id_predio | Año de vigencia |
| valor_avaluo | NUMERIC(15,0) | CHECK > 0 | Avalúo en COP |
| es_sintetico | BOOLEAN | NOT NULL, DEFAULT TRUE | Indica si el valor es sintético |
| id_fuente | INTEGER | FK → fuente | Origen del dato |

## indicador_manzana
Tabla aparte para agregados. **La mediana de manzana no es el avalúo de un predio.**
| Atributo | Tipo | Restricción | Descripción |
|---|---|---|---|
| id_indicador | SERIAL | PK | Identificador |
| id_manzana | INTEGER | FK → manzana | Manzana |
| vigencia | SMALLINT | CHECK 2000–2100; UNIQUE con id_manzana | Año |
| mediana_avaluo | NUMERIC(15,0) | CHECK > 0 | Mediana de avalúos de la manzana |
| num_predios_base | INTEGER | CHECK > 0 | Predios usados en el cálculo |
| id_fuente | INTEGER | FK → fuente | Origen (derivado) |
