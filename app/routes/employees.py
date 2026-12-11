from flask import Blueprint, jsonify, request
from sqlalchemy import or_
from sqlalchemy.exc import IntegrityError
from app.extensions import db
from app.models import Employee, Department

employees_bp = Blueprint("employees", __name__)


def validate_employee_data(data, partial=False):
    required = ("first_name", "last_name", "email")
    if not partial:
        missing = [field for field in required if not data.get(field)]
        if missing:
            return f"Missing required fields: {', '.join(missing)}"

    for field in ("first_name", "last_name", "email", "job_title"):
        if field in data and data[field] is not None:
            if not isinstance(data[field], str) or not data[field].strip():
                return f"{field} must be a non-empty string"

    if "department_id" in data and data["department_id"] is not None:
        try:
            data["department_id"] = int(data["department_id"])
        except (TypeError, ValueError):
            return "department_id must be an integer"

        if not db.session.get(Department, data["department_id"]):
            return "department_id does not exist"

    return None


@employees_bp.get("")
def list_employees():
    query = Employee.query

    search = request.args.get("search", "").strip()
    if search:
        pattern = f"%{search}%"
        query = query.filter(or_(
            Employee.first_name.ilike(pattern),
            Employee.last_name.ilike(pattern),
            Employee.email.ilike(pattern),
        ))

    department_id = request.args.get("department_id")
    if department_id:
        try:
            query = query.filter(Employee.department_id == int(department_id))
        except ValueError:
            return jsonify({"error": "department_id must be an integer"}), 400

    try:
        page = max(int(request.args.get("page", 1)), 1)
        per_page = min(max(int(request.args.get("per_page", 20)), 1), 100)
    except ValueError:
        return jsonify({"error": "page and per_page must be integers"}), 400

    pagination = query.order_by(Employee.id).paginate(
        page=page, per_page=per_page, error_out=False
    )

    return jsonify({
        "items": [employee.to_dict() for employee in pagination.items],
        "pagination": {
            "page": pagination.page,
            "per_page": pagination.per_page,
            "total_items": pagination.total,
            "total_pages": pagination.pages,
        },
    }), 200


@employees_bp.get("/<int:employee_id>")
def get_employee(employee_id):
    employee = db.session.get(Employee, employee_id)
    if not employee:
        return jsonify({"error": "Employee not found"}), 404
    return jsonify(employee.to_dict()), 200


@employees_bp.post("")
def create_employee():
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify({"error": "Request body must be a JSON object"}), 400

    error = validate_employee_data(data)
    if error:
        return jsonify({"error": error}), 400

    employee = Employee(
        first_name=data["first_name"].strip(),
        last_name=data["last_name"].strip(),
        email=data["email"].strip().lower(),
        job_title=data.get("job_title"),
        department_id=data.get("department_id"),
    )

    try:
        db.session.add(employee)
        db.session.commit()
    except IntegrityError:
        db.session.rollback()
        return jsonify({"error": "An employee with this email may already exist"}), 409

    return jsonify({
        "message": "Employee created",
        "employee": employee.to_dict(),
    }), 201


@employees_bp.put("/<int:employee_id>")
def update_employee(employee_id):
    employee = db.session.get(Employee, employee_id)
    if not employee:
        return jsonify({"error": "Employee not found"}), 404

    data = request.get_json(silent=True)
    if not isinstance(data, dict) or not data:
        return jsonify({"error": "Request body must be a non-empty JSON object"}), 400

    error = validate_employee_data(data, partial=True)
    if error:
        return jsonify({"error": error}), 400

    allowed_fields = ("first_name", "last_name", "email", "job_title", "department_id")
    for field in allowed_fields:
        if field in data:
            value = data[field]
            if isinstance(value, str):
                value = value.strip()
            if field == "email" and isinstance(value, str):
                value = value.lower()
            setattr(employee, field, value)

    try:
        db.session.commit()
    except IntegrityError:
        db.session.rollback()
        return jsonify({"error": "Email may already be in use"}), 409

    return jsonify({
        "message": "Employee updated",
        "employee": employee.to_dict(),
    }), 200


@employees_bp.delete("/<int:employee_id>")
def delete_employee(employee_id):
    employee = db.session.get(Employee, employee_id)
    if not employee:
        return jsonify({"error": "Employee not found"}), 404

    db.session.delete(employee)
    db.session.commit()
    return jsonify({"message": "Employee deleted"}), 200
