from flask import Blueprint, jsonify, request
from sqlalchemy.exc import IntegrityError
from app.extensions import db
from app.models import Department

departments_bp = Blueprint("departments", __name__)


@departments_bp.get("")
def list_departments():
    departments = Department.query.order_by(Department.id).all()
    return jsonify([
        {"id": item.id, "name": item.name}
        for item in departments
    ]), 200


@departments_bp.post("")
def create_department():
    data = request.get_json(silent=True) or {}
    name = data.get("name")

    if not isinstance(name, str) or not name.strip():
        return jsonify({"error": "A non-empty name is required"}), 400

    department = Department(name=name.strip())

    try:
        db.session.add(department)
        db.session.commit()
    except IntegrityError:
        db.session.rollback()
        return jsonify({"error": "Department name already exists"}), 409

    return jsonify({
        "message": "Department created",
        "department": {"id": department.id, "name": department.name},
    }), 201
