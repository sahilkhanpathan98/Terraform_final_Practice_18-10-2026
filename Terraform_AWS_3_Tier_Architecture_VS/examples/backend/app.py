# Minimal illustrative Flask API; not production authentication.
from flask import Flask, jsonify
from database import open_connection

app = Flask(__name__)

@app.get("/health")
def health():
    return jsonify({"status": "ok"})

@app.get("/products")
def products():
    conn = open_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute("SELECT id, name FROM products LIMIT 100")
            rows = cursor.fetchall()
        return jsonify(rows)
    finally:
        conn.close()
# Run behind a production WSGI server, not Flask's development server.
