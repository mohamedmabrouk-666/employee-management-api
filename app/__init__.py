from flask import Flask, jsonify
from app.config import Config
from app.extensions import db
from app.routes.employees import employees_bp
from app.routes.departments import departments_bp
from app.routes.health import health_bp


def create_app(test_config=None):
    app = Flask(__name__)
    app.config.from_object(Config)

    if test_config:
        app.config.update(test_config)

    db.init_app(app)

    app.register_blueprint(health_bp)
    app.register_blueprint(employees_bp, url_prefix="/api/v1/employees")
    app.register_blueprint(departments_bp, url_prefix="/api/v1/departments")

    @app.errorhandler(404)
    def not_found(_error):
        return jsonify({"error": "Resource not found"}), 404

    @app.errorhandler(405)
    def method_not_allowed(_error):
        return jsonify({"error": "Method not allowed"}), 405

    @app.errorhandler(500)
    def internal_error(_error):
        db.session.rollback()
        return jsonify({"error": "Internal server error"}), 500

    return app
