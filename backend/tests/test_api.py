from fastapi.testclient import TestClient
from app.main import app
from app.db import get_session
from sqlmodel import SQLModel, Session, create_engine
from sqlalchemy.pool import StaticPool

test_engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
def override_session():
    SQLModel.metadata.create_all(test_engine)
    with Session(test_engine) as session:
        yield session

app.dependency_overrides[get_session] = override_session
client = TestClient(app)

def test_health():
    response = client.get("/api/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"

def test_task_crud():
    created = client.post("/api/tasks", json={"title": "Test task", "description": "Demo"})
    assert created.status_code == 201
    task_id = created.json()["id"]
    assert client.get("/api/tasks").status_code == 200
    updated = client.patch(f"/api/tasks/{task_id}", json={"completed": True})
    assert updated.json()["completed"] is True
    assert client.delete(f"/api/tasks/{task_id}").status_code == 204
    assert client.delete(f"/api/tasks/{task_id}").status_code == 404
