from flask import Blueprint, jsonify
from sqlalchemy import text
from app.extensions import db

health_bp = Blueprint("health", __name__)


@health_bp.get("/health")
def health():
    return jsonify({"status": "ok", "service": "employee-management-api"}), 200


@health_bp.get("/health/db")
def database_health():
    try:
        db.session.execute(text("SELECT 1"))
        return jsonify({"status": "ok", "database": "reachable"}), 200
    except Exception:
        db.session.rollback()
        return jsonify({"status": "error", "database": "unreachable"}), 503


@health_bp.get("/html")
def welcome_html():
    return """
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Welcome</title>
    </head>
    <body style="display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; font-family: Arial, sans-serif;">
        <h1 style="font-size: 3.5rem; color: red ;text-align: center;">Welcome to Cloud and DevOps learning with updates</h1>
    </body>
    </html>
    """, 200
