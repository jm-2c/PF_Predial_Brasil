# Evidencia de normalización (1FN, 2FN, 3FN)

## Punto de partida: tabla única no normalizada
`PREDIO_PLANO(codigo_predio, direccion, barrio, localidad, upz, codigo_manzana, uso_predio, area_lote, estrato, construcciones[ (uso, pisos, area, año) ], avaluos[ (vigencia, valor, fuente, url_fuente) ])`

Problemas: grupos repetidos (construcciones y avalúos), datos del barrio repetidos en cada fila y nombres de uso/fuente escritos de formas distintas.

## Primera forma normal (1FN)
Regla: valores atómicos, sin grupos repetidos, clave primaria definida.
- Los grupos repetidos se separan en filas: **construccion** (una fila por construcción) y **avaluo_predio** (una fila por predio y vigencia).
- Cada columna guarda un solo valor (área, pisos, año, vigencia, valor).
- Cada tabla tiene PK (`id_*` SERIAL).

## Segunda forma normal (2FN)
Regla: 1FN y ningún atributo depende solo de una parte de una clave compuesta.
- La clave natural de avalúo es compuesta (`id_predio`, `vigencia`). `valor_avaluo`, `es_sintetico` e `id_fuente` dependen de **ambas** partes; los datos del predio (dirección, área) se mantienen en `predio`, no en `avaluo_predio`.
- Se usa clave sustituta `id_avaluo` y se declara `UNIQUE (id_predio, vigencia)`.
- Los datos del barrio (localidad, UPZ) dependen solo de `barrio`, por lo que se sacan de manzana y predio.

## Tercera forma normal (3FN)
Regla: 2FN y ningún atributo no clave depende de otro atributo no clave (sin dependencias transitivas).
| Dependencia transitiva detectada | Solución |
|---|---|
| predio → barrio → (localidad, upz) | Tabla `barrio`; `manzana` referencia `id_barrio` |
| predio / construccion → nombre de uso → descripción | Tabla `uso` y FK `id_uso` |
| avalúo / predio → fuente → (tipo, url, fecha_consulta) | Tabla `fuente` y FK `id_fuente` |
| manzana → mediana de avalúos | Tabla `indicador_manzana` aparte (dato agregado/derivado, no atributo del predio) |

## Resultado
8 tablas en 3FN: `fuente`, `uso`, `barrio`, `manzana`, `predio`, `construccion`, `avaluo_predio`, `indicador_manzana`.

Nota de diseño: el área construida total de un predio **no** se almacena en `predio`; se calcula con `SUM` sobre `construccion`, para evitar redundancia derivada.
