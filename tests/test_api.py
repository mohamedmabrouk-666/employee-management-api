import pytest
from app import create_app
from app.extensions import db


@pytest.fixture()
def client():
    app = create_app({
        "TESTING": True,
        "SQLALCHEMY_DATABASE_URI": "sqlite://",
        "SQLALCHEMY_ENGINE_OPTIONS": {},
    })

    with app.app_context():
        db.create_all()
        yield app.test_client()
        db.session.remove()
        db.drop_all()


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json["status"] == "ok"


def test_create_and_list_employee(client):
    department_response = client.post(
        "/api/v1/departments",
        json={"name": "Engineering"},
    )
    assert department_response.status_code == 201
    department_id = department_response.json["department"]["id"]

    create_response = client.post(
        "/api/v1/employees",
        json={
            "first_name": "Ahmed",
            "last_name": "Ali",
            "email": "ahmed@example.com",
            "job_title": "Junior Engineer",
            "department_id": department_id,
        },
    )
    assert create_response.status_code == 201

    list_response = client.get("/api/v1/employees")
    assert list_response.status_code == 200
    assert len(list_response.json["items"]) == 1
