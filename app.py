"""Sistema de información predial - Barrio Brasil (Bosa).

Formulario de registro, búsqueda por código o dirección y tabla de resultados.
Todas las consultas son parametrizadas (psycopg2, marcadores %s).
"""
import os
import time
from contextlib import contextmanager

import psycopg2
import psycopg2.extras
from flask import Flask, flash, redirect, render_template, request, url_for

app = Flask(__name__)
app.secret_key = os.environ.get("SECRET_KEY", "cambiar-en-produccion")
app.config["SEND_FILE_MAX_AGE_DEFAULT"] = 86400  # cache de CSS por 1 día


def get_dsn():
    """DATABASE_URL (Neon/Render) o parámetros locales para pgAdmin."""
    url = os.environ.get("DATABASE_URL")
    if url:
        return url
    return (
        f"host={os.environ.get('PGHOST', 'localhost')} "
        f"port={os.environ.get('PGPORT', '5432')} "
        f"dbname={os.environ.get('PGDATABASE', 'predial_brasil')} "
        f"user={os.environ.get('PGUSER', 'postgres')} "
        f"password={os.environ.get('PGPASSWORD', 'postgres')}"
    )


def conectar():
    """Conexión con timeout y un reintento: Neon suspende el cómputo tras
    5 min de inactividad y la primera conexión puede tardar un momento."""
    for intento in (1, 2):
        try:
            return psycopg2.connect(get_dsn(), connect_timeout=10)
        except psycopg2.OperationalError:
            if intento == 2:
                raise
            time.sleep(2)


@contextmanager
def get_cursor(commit=False):
    conn = conectar()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            yield cur
        if commit:
            conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


@app.route("/health")
def health():
    """No toca la base de datos: sirve para monitoreo y para despertar Render."""
    return "ok", 200


SQL_BUSCAR = """
    SELECT p.codigo_predio, p.direccion, m.codigo_manzana, u.nombre AS uso,
           p.area_lote_m2,
           COALESCE(c.area_construida, 0) AS area_construida_m2,
           a.vigencia, a.valor_avaluo, a.es_sintetico
    FROM predio p
    JOIN manzana m ON m.id_manzana = p.id_manzana
    JOIN uso     u ON u.id_uso     = p.id_uso
    LEFT JOIN (SELECT id_predio, SUM(area_construida_m2) AS area_construida
               FROM construccion GROUP BY id_predio) c ON c.id_predio = p.id_predio
    LEFT JOIN LATERAL (
        SELECT vigencia, valor_avaluo, es_sintetico
        FROM avaluo_predio ap
        WHERE ap.id_predio = p.id_predio
        ORDER BY ap.vigencia DESC LIMIT 1
    ) a ON TRUE
    WHERE %(q)s = ''
       OR p.codigo_predio ILIKE %(patron)s
       OR p.direccion     ILIKE %(patron)s
    ORDER BY p.codigo_predio
"""


def catalogos(cur):
    cur.execute("SELECT id_manzana, codigo_manzana FROM manzana ORDER BY codigo_manzana")
    manzanas = cur.fetchall()
    cur.execute("SELECT id_uso, nombre FROM uso ORDER BY nombre")
    usos = cur.fetchall()
    return manzanas, usos


@app.route("/", methods=["GET"])
def buscar():
    q = request.args.get("q", "").strip()
    patron = f"%{q}%"
    with get_cursor() as cur:
        cur.execute(SQL_BUSCAR, {"q": q, "patron": patron})
        resultados = cur.fetchall()
    return render_template("buscar.html", q=q, resultados=resultados)


@app.route("/nuevo", methods=["GET", "POST"])
def nuevo():
    if request.method == "GET":
        with get_cursor() as cur:
            manzanas, usos = catalogos(cur)
        return render_template("nuevo.html", manzanas=manzanas, usos=usos, f={})

    f = request.form
    errores = []
    codigo = f.get("codigo_predio", "").strip()
    direccion = f.get("direccion", "").strip()
    try:
        area = float(f.get("area_lote_m2", ""))
        if area <= 0:
            errores.append("El área del lote debe ser mayor que 0.")
    except ValueError:
        area = None
        errores.append("El área del lote debe ser un número.")
    if not codigo:
        errores.append("El código del predio es obligatorio.")
    if not direccion:
        errores.append("La dirección es obligatoria.")
    estrato = f.get("estrato") or None
    if estrato is not None and not (estrato.isdigit() and 1 <= int(estrato) <= 6):
        errores.append("El estrato debe estar entre 1 y 6.")

    valor = f.get("valor_avaluo", "").strip()
    vigencia = f.get("vigencia", "").strip()
    if valor or vigencia:
        if not (valor.isdigit() and int(valor) > 0):
            errores.append("El valor del avalúo debe ser un entero positivo.")
        if not (vigencia.isdigit() and 2000 <= int(vigencia) <= 2100):
            errores.append("La vigencia debe ser un año entre 2000 y 2100.")

    if not errores:
        try:
            with get_cursor(commit=True) as cur:
                cur.execute(
                    """INSERT INTO predio (codigo_predio, id_manzana, direccion,
                                           id_uso, area_lote_m2, estrato, id_fuente)
                       VALUES (%s, %s, %s, %s, %s, %s,
                               (SELECT id_fuente FROM fuente
                                 WHERE tipo = 'SINTETICO' ORDER BY id_fuente LIMIT 1))
                       RETURNING id_predio""",
                    (codigo, f["id_manzana"], direccion, f["id_uso"], area, estrato),
                )
                id_predio = cur.fetchone()["id_predio"]
                if valor and vigencia:
                    cur.execute(
                        """INSERT INTO avaluo_predio
                               (id_predio, vigencia, valor_avaluo, es_sintetico, id_fuente)
                           VALUES (%s, %s, %s, TRUE,
                                   (SELECT id_fuente FROM fuente
                                     WHERE tipo = 'SINTETICO' ORDER BY id_fuente LIMIT 1))""",
                        (id_predio, vigencia, valor),
                    )
            flash(f"Predio {codigo} registrado correctamente.", "ok")
            return redirect(url_for("buscar", q=codigo))
        except psycopg2.errors.UniqueViolation:
            errores.append("Ya existe un predio con ese código o esa dirección.")
        except psycopg2.Error as e:
            errores.append(f"Error de base de datos: {e.pgerror or e}")

    for e in errores:
        flash(e, "error")
    with get_cursor() as cur:
        manzanas, usos = catalogos(cur)
    return render_template("nuevo.html", manzanas=manzanas, usos=usos, f=f)


if __name__ == "__main__":
    app.run(debug=os.environ.get("FLASK_DEBUG") == "1")
