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

def test_task_summary_and_filters():
    client.post("/api/tasks", json={"title": "Prepare report"})
    done = client.post("/api/tasks", json={"title": "Review report", "completed": True})
    assert done.status_code == 201

    summary = client.get("/api/tasks/summary").json()
    assert summary == {"total": 2, "completed": 1, "pending": 1}

    pending = client.get("/api/tasks", params={"completed": "false"}).json()
    assert len(pending) == 1
    assert pending[0]["title"] == "Prepare report"

    searched = client.get("/api/tasks", params={"q": "Review"}).json()
    assert len(searched) == 1
    assert searched[0]["title"] == "Review report"

def test_task_pagination():
    client.post("/api/tasks", json={"title": "First"})
    client.post("/api/tasks", json={"title": "Second"})
    response = client.get("/api/tasks", params={"limit": 1, "offset": 0})
    assert response.status_code == 200
    assert len(response.json()) == 1
