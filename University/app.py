"""University record entry for a local MySQL 8 database."""
import os
import re
from contextlib import closing
from pathlib import Path

from flask import Flask, abort, flash, redirect, render_template, request, send_from_directory
import mysql.connector

app = Flask(__name__)
app.secret_key = os.urandom(32)

# Only these fixed table and column names may be used as SQL identifiers.
FORMS = {
    "classroom": "building room_number capacity".split(),
    "department": "dept_name building budget".split(),
    "course": "course_id title dept_name credits".split(),
    "instructor": "ID name dept_name salary".split(),
    "time_slot": "time_slot_id day start_hr start_min end_hr end_min".split(),
    "section": "course_id sec_id semester year building room_number time_slot_id".split(),
    "teaches": "ID course_id sec_id semester year".split(),
    "student": "ID name dept_name tot_cred".split(),
    "takes": "ID course_id sec_id semester year grade".split(),
    "advisor": "s_ID i_ID".split(),
    "prereq": "course_id prereq_id".split(),
}


@app.get("/")
def index():
    return render_template("INDEX.html")


@app.get("/<filename>")
def background(filename):
    if not re.fullmatch(r"background(?:[2-9]|10|11)?[.]jpg", filename):
        abort(404)
    return send_from_directory(Path(app.root_path) / "templates", filename)


def connect():
    return mysql.connector.connect(
        host=os.getenv("MYSQL_HOST", "127.0.0.1"),
        user=os.getenv("MYSQL_USER", "university_app"),
        password=os.environ["MYSQL_PASSWORD"],
        database=os.getenv("MYSQL_DATABASE", "university1"),
        connection_timeout=5,
    )


@app.post("/<table>_submit")
def submit(table):
    if table not in FORMS:
        abort(404)
    columns = FORMS[table]
    values = [request.form.get(field, "").strip() for field in columns]
    if not all(values):
        return "Please complete every field.", 400
    if table == "prereq" and values[0].casefold() == values[1].casefold():
        return "A course cannot require itself.", 400
    sql = (f"INSERT INTO `{table}` (" + ", ".join(f"`{name}`" for name in columns)
           + ") VALUES (" + ", ".join(["%s"] * len(values)) + ")")
    if "MYSQL_PASSWORD" not in os.environ:
        return "Database settings missing. See README.", 503
    try:
        with closing(connect()) as db:
            try:
                with closing(db.cursor()) as cursor:
                    cursor.execute(sql, values)
                db.commit()
            except mysql.connector.Error:
                db.rollback()
                raise
    except mysql.connector.IntegrityError:
        return "Duplicate record or missing related record. Check the parent entries.", 409
    except mysql.connector.DataError:
        return "One or more fields have invalid values.", 400
    except mysql.connector.Error as exc:
        if exc.errno in (3819, 1366, 1264):
            return "Check the allowed ranges and formats.", 400
        app.logger.warning("Database request failed with code %s", exc.errno)
        return "Database unavailable. Check configuration and schema.", 503
    flash("Record saved.")
    return redirect("/", code=303)


if __name__ == "__main__":
    app.run()
