import os
import socket
import logging

import psycopg2

from flask import Flask, render_template, request, redirect, url_for, flash
from google.cloud import secretmanager


app = Flask(__name__)

app.secret_key = os.environ["FLASK_SECRET_KEY"]

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

secret_client = secretmanager.SecretManagerServiceClient()


def get_db_password():
    secret_name = os.environ["DB_PASSWORD_SECRET"]

    response = secret_client.access_secret_version(
        request={"name": secret_name}
    )

    return response.payload.data.decode("UTF-8")


def get_db_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "5432")),
        database=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=get_db_password(),
        connect_timeout=5
    )


def initialize_table(cursor):
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS demo (
            id BIGSERIAL PRIMARY KEY,
            name VARCHAR(100) NOT NULL,
            message TEXT NOT NULL,
            created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
        );
    """)


@app.route("/", methods=["GET", "POST"])
def index():

    hostname = socket.gethostname()
    records = []
    database_available = False

    conn = None

    try:
        conn = get_db_connection()

        with conn.cursor() as cursor:

            # Create the table if it does not exist.
            initialize_table(cursor)
            conn.commit()

            if request.method == "POST":

                name = request.form.get("name", "").strip()
                message = request.form.get("message", "").strip()

                if not name or not message:
                    flash("Name and message are required.", "error")

                elif len(name) > 100:
                    flash("Name must be 100 characters or fewer.", "error")

                else:
                    cursor.execute(
                        """
                        INSERT INTO demo (name, message)
                        VALUES (%s, %s);
                        """,
                        (name, message)
                    )

                    conn.commit()

                    flash("Record added successfully!", "success")

            cursor.execute("""
                SELECT id, name, message, created_at
                FROM demo
                ORDER BY id DESC;
            """)

            records = cursor.fetchall()

        database_available = True

    except Exception:
        logger.exception("Database operation failed")

        database_available = False

    finally:
        if conn:
            conn.close()

    return render_template(
        "index.html",
        hostname=hostname,
        database_available=database_available,
        records=records
    )


@app.route("/healthz")
def healthz():
    # Application health is independent of database availability.
    return "OK", 200


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=8000)