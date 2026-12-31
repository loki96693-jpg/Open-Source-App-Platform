from contextlib import asynccontextmanager
from fastapi import FastAPI, Depends, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from sqlmodel import Session, select
from .db import create_db_and_tables, get_session
from .models import Task, TaskCreate, TaskRead, TaskUpdate

@asynccontextmanager
async def lifespan(app: FastAPI):
    create_db_and_tables()
    yield

app = FastAPI(title="Open Source App Platform API", version="0.2.0", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://127.0.0.1:5173"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/api/health")
def health():
    return {"status": "ok", "service": "open-source-app-platform", "version": "0.2.0"}

@app.get("/api/tasks/summary")
def task_summary(session: Session = Depends(get_session)):
    tasks = session.exec(select(Task)).all()
    completed = sum(1 for task in tasks if task.completed)
    total = len(tasks)
    return {"total": total, "completed": completed, "pending": total - completed}

@app.get("/api/tasks", response_model=list[TaskRead])
def list_tasks(
    q: str | None = Query(default=None, max_length=200),
    completed: bool | None = None,
    limit: int = Query(default=100, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
    session: Session = Depends(get_session),
):
    statement = select(Task)
    if q:
        statement = statement.where(Task.title.contains(q))
    if completed is not None:
        statement = statement.where(Task.completed == completed)
    statement = statement.order_by(Task.id.desc()).offset(offset).limit(limit)
    return session.exec(statement).all()

@app.post("/api/tasks", response_model=TaskRead, status_code=201)
def create_task(payload: TaskCreate, session: Session = Depends(get_session)):
    task = Task.model_validate(payload)
    session.add(task)
    session.commit()
    session.refresh(task)
    return task

@app.patch("/api/tasks/{task_id}", response_model=TaskRead)
def update_task(task_id: int, payload: TaskUpdate, session: Session = Depends(get_session)):
    task = session.get(Task, task_id)
    if task is None:
        raise HTTPException(status_code=404, detail="Task not found")
    for key, value in payload.model_dump(exclude_unset=True).items():
        setattr(task, key, value)
    session.add(task)
    session.commit()
    session.refresh(task)
    return task

@app.delete("/api/tasks/{task_id}", status_code=204)
def delete_task(task_id: int, session: Session = Depends(get_session)):
    task = session.get(Task, task_id)
    if task is None:
        raise HTTPException(status_code=404, detail="Task not found")
    session.delete(task)
    session.commit()
