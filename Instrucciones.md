# Proyecto integrador — Sistema de información predial, barrio Brasil (Bosa)

Base de datos PostgreSQL (3FN) y aplicación web sencilla (Flask) con registro, búsqueda y tabla de resultados.
**Todos los predios, construcciones y avalúos son sintéticos** y no incluyen propietarios ni datos personales.

## Contenido
```
sql/01_esquema.sql     tablas, claves, restricciones e índices
sql/02_datos.sql       fuentes, 4 manzanas, 20 predios, 19 construcciones, avalúos 2024-2026
sql/03_consultas.sql   8 consultas obligatorias + 4 económicas
app/                   aplicación Flask (app.py, templates, static)
docs/                  diagrama ER, diccionario, normalización, guion del video
informe_breve.docx     informe (máx. 5 páginas)
```

## 1. Ejecutar en pgAdmin
1. Abra pgAdmin, clic derecho en **Databases → Create → Database…** y cree `predial_brasil`.
2. Seleccione esa base, abra **Tools → Query Tool**.
3. Abra `sql/01_esquema.sql` (icono de carpeta), ejecute con **F5**. Debe listar 8 tablas.
4. Abra `sql/02_datos.sql` y ejecute. Conteos esperados: fuente 3, uso 5, barrio 1, manzana 4, predio 20, construccion 19, avaluo_predio 60, indicador_manzana 12.
5. Abra `sql/03_consultas.sql`. Seleccione una consulta y presione **F5** (solo corre el texto seleccionado).

## 2. Ejecutar la aplicación localmente
```bash
cd app
python -m venv venv
venv\Scripts\activate          # Windows   (Linux/Mac: source venv/bin/activate)
pip install -r requirements.txt
set PGPASSWORD=su_clave        # Linux/Mac: export PGPASSWORD=su_clave
set PGDATABASE=predial_brasil
python app.py
```
Abra http://127.0.0.1:5000. Variables disponibles: `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD` o `DATABASE_URL` (ver `.env.example`).

## 3. Publicación opcional (Neon + Render, planes gratuitos sujetos a cuotas vigentes)
1. En Neon cree un proyecto y copie la cadena de conexión (`postgresql://…?sslmode=require`).
2. Ejecute los scripts 01 y 02 contra Neon (pgAdmin: registre un servidor nuevo con los datos de Neon, o SQL Editor de Neon).
3. Suba la carpeta `app/` a un repositorio de GitHub.
4. En Render cree un **Web Service** desde el repositorio: Build `pip install -r requirements.txt`, Start `gunicorn app:app`.
5. Agregue las variables de entorno `DATABASE_URL` y `SECRET_KEY`.

## Seguridad
- Consultas parametrizadas (`%s` / parámetros con nombre) en toda la aplicación.
- Validación en servidor y restricciones CHECK/UNIQUE/FK en la base.
