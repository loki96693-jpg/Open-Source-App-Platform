import { useEffect, useState } from "react";
type Task = { id: number; title: string; description: string; completed: boolean };
export default function App() {
  const [tasks, setTasks] = useState<Task[]>([]);
  const [title, setTitle] = useState("");
  const [error, setError] = useState("");
  async function load() {
    try { const r = await fetch("/api/tasks"); if (!r.ok) throw new Error("API unavailable"); setTasks(await r.json()); setError(""); }
    catch { setError("เชื่อมต่อ API ไม่ได้ — กรุณาเปิด FastAPI ที่พอร์ต 8000"); }
  }
  useEffect(() => { void load(); }, []);
  async function add(e: React.FormEvent) {
    e.preventDefault(); if (!title.trim()) return;
    const r = await fetch("/api/tasks", { method: "POST", headers: {"Content-Type":"application/json"}, body: JSON.stringify({title, description:"", completed:false}) });
    if (r.ok) { setTitle(""); await load(); } else setError("บันทึกไม่สำเร็จ");
  }
  async function toggle(t: Task) {
    await fetch(`/api/tasks/${t.id}`, { method:"PATCH", headers:{"Content-Type":"application/json"}, body:JSON.stringify({completed:!t.completed}) }); await load();
  }
  async function remove(id: number) { await fetch(`/api/tasks/${id}`, {method:"DELETE"}); await load(); }
  return <main className="shell">
    <header><span className="eyebrow">OPEN SOURCE APP PLATFORM</span><h1>Project Dashboard</h1><p>FastAPI · React · Flutter · PostgreSQL</p></header>
    <section className="panel"><h2>งานของฉัน</h2><form onSubmit={add}><input value={title} onChange={e=>setTitle(e.target.value)} placeholder="เพิ่มงานใหม่..." maxLength={200}/><button>เพิ่มงาน</button></form>
      {error && <p className="error">{error}</p>}
      {tasks.length===0 ? <p className="muted">ยังไม่มีงาน — เพิ่มงานแรกของคุณได้เลย</p> : tasks.map(t=><article key={t.id}><label><input type="checkbox" checked={t.completed} onChange={()=>void toggle(t)}/><span className={t.completed?"done":""}>{t.title}</span></label><button className="danger" onClick={()=>void remove(t.id)}>ลบ</button></article>)}
    </section><footer>Starter v0.1.0 · API: /api/health · Docs: /docs</footer>
  </main>;
}
