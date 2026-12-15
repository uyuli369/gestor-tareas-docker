import os
import time
from datetime import date

from flask import Flask, jsonify, request
import psycopg2
from psycopg2.extras import RealDictCursor

app = Flask(__name__)
PRIORITIES = {"alta", "media", "baja"}

SELECT = """
SELECT id, title, description, priority, done, created_at,
       to_char(due_date, 'YYYY-MM-DD') AS due_date,
       COALESCE(due_date < CURRENT_DATE AND NOT done, FALSE) AS overdue
FROM tasks
"""


def connect():
    last_error = None
    for _ in range(15):
        try:
            return psycopg2.connect(
                host=os.getenv("DB_HOST", "db"),
                port=os.getenv("DB_PORT", "5432"),
                dbname=os.getenv("DB_NAME", "tareas"),
                user=os.getenv("DB_USER", "tareas_user"),
                password=os.getenv("DB_PASSWORD", "tareas_pass"),
                cursor_factory=RealDictCursor,
            )
        except psycopg2.OperationalError as exc:
            last_error = exc
            time.sleep(2)
    raise last_error


def query(sql, params=(), fetch="all"):
    conn = connect()
    try:
        with conn, conn.cursor() as cur:
            cur.execute(sql, params)
            if fetch == "all":
                return cur.fetchall()
            if fetch == "one":
                return cur.fetchone()
            return None
    finally:
        conn.close()


def error(message, code=400):
    return jsonify(error=message), code


def validate(data, creating):
    """Devuelve ({campo: valor}, None) o (None, mensaje). Solo incluye los campos recibidos."""
    f = {}

    if creating or "title" in data:
        title = str(data.get("title") or "").strip()
        if not title:
            return None, "El título es obligatorio"
        if len(title) > 120:
            return None, "El título no puede superar 120 caracteres"
        f["title"] = title

    if "description" in data:
        f["description"] = str(data["description"] or "")

    if creating or "priority" in data:
        p = data.get("priority", "media")
        if p not in PRIORITIES:
            return None, "Prioridad inválida"
        f["priority"] = p

    if "done" in data:
        if not isinstance(data["done"], bool):
            return None, "El campo done debe ser true o false"
        f["done"] = data["done"]

    if "due_date" in data:
        v = data["due_date"]
        if not v:
            f["due_date"] = None
        else:
            try:
                f["due_date"] = date.fromisoformat(str(v))
            except ValueError:
                return None, "Fecha inválida (use AAAA-MM-DD)"

    return f, None


@app.get("/api/health")
def health():
    try:
        query("SELECT 1", fetch="one")
        return jsonify(status="ok", database="connected")
    except Exception as exc:
        return jsonify(status="error", message=str(exc)), 503


@app.get("/api/tasks")
def list_tasks():
    where = ["title ILIKE %s"]
    params = [f"%{request.args.get('q', '').strip()}%"]

    done = request.args.get("done")
    if done in ("true", "false"):
        where.append("done = %s")
        params.append(done == "true")

    sql = f"{SELECT} WHERE {' AND '.join(where)} ORDER BY done, due_date NULLS LAST, id DESC"
    return jsonify(query(sql, params))


@app.post("/api/tasks")
def create_task():
    fields, err = validate(request.get_json(silent=True) or {}, creating=True)
    if err:
        return error(err)
    cols = ", ".join(fields)
    marks = ", ".join(["%s"] * len(fields))
    row = query(
        f"INSERT INTO tasks ({cols}) VALUES ({marks}) RETURNING id",
        list(fields.values()),
        "one",
    )
    return jsonify(query(SELECT + " WHERE id = %s", (row["id"],), "one")), 201


@app.put("/api/tasks/<int:task_id>")
def update_task(task_id):
    fields, err = validate(request.get_json(silent=True) or {}, creating=False)
    if err:
        return error(err)
    if not fields:
        return error("No hay campos para actualizar")
    sets = ", ".join(f"{k} = %s" for k in fields)
    row = query(
        f"UPDATE tasks SET {sets} WHERE id = %s RETURNING id",
        list(fields.values()) + [task_id],
        "one",
    )
    if not row:
        return error("Tarea no encontrada", 404)
    return jsonify(query(SELECT + " WHERE id = %s", (task_id,), "one"))


@app.delete("/api/tasks/<int:task_id>")
def delete_task(task_id):
    row = query("DELETE FROM tasks WHERE id = %s RETURNING id", (task_id,), "one")
    if not row:
        return error("Tarea no encontrada", 404)
    return jsonify(deleted=task_id)
