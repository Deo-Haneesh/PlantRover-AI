import os, sqlite3
from pathlib import Path
from datetime import datetime, timezone
from typing import Optional
from fastapi import FastAPI, HTTPException, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
import shutil

ROOT=Path(__file__).resolve().parents[1]
DB=Path(os.getenv('DATABASE_PATH', str(ROOT/'data'/'plantrover.db')))
DB.parent.mkdir(parents=True,exist_ok=True)

UPLOAD_DIR=ROOT/'uploads'
UPLOAD_DIR.mkdir(exist_ok=True)

app=FastAPI(title='PlantRover AI API',version='1.0.0')
app.add_middleware(CORSMiddleware,allow_origins=['http://localhost:3000','http://127.0.0.1:3000'],allow_methods=['*'],allow_headers=['*'])
class Reading(BaseModel):
    soil_moisture: Optional[float]=Field(None,ge=0,le=100)
    temperature: Optional[float]=Field(None,ge=-20,le=80)
    humidity: Optional[float]=Field(None,ge=0,le=100)
    distance: Optional[float]=Field(None,ge=0,le=500)
    source: str='esp32'
class Scan(BaseModel):
    plant_name: str='Unidentified plant'
    health_status: str='Pending analysis'
    notes: str=''
    confidence: Optional[float]=Field(None,ge=0,le=100)
def db():
    c=sqlite3.connect(DB); c.row_factory=sqlite3.Row; return c
def init():
    with db() as c:
        c.execute('CREATE TABLE IF NOT EXISTS readings(id INTEGER PRIMARY KEY,timestamp TEXT,soil_moisture REAL,temperature REAL,humidity REAL,distance REAL,source TEXT)')
        c.execute('CREATE TABLE IF NOT EXISTS scans(id INTEGER PRIMARY KEY,timestamp TEXT,plant_name TEXT,health_status TEXT,notes TEXT,confidence REAL)')
init()
@app.get('/')
def root(): return {'name':'PlantRover AI API','status':'running','docs':'/docs'}
@app.get('/api/health')
def health(): return {'api':'online','database':'ready','timestamp':datetime.now(timezone.utc).isoformat()}
@app.post('/api/readings')
def add_reading(x:Reading):
    if all(getattr(x,k) is None for k in ['soil_moisture','temperature','humidity','distance']): raise HTTPException(400,'At least one sensor value is required')
    stamp=datetime.now(timezone.utc).isoformat()
    with db() as c: cur=c.execute('INSERT INTO readings(timestamp,soil_moisture,temperature,humidity,distance,source) VALUES(?,?,?,?,?,?)',(stamp,x.soil_moisture,x.temperature,x.humidity,x.distance,x.source))
    return {'ok':True,'id':cur.lastrowid,'timestamp':stamp}
@app.get('/api/readings')
def readings(limit:int=20):
    with db() as c: rows=c.execute('SELECT * FROM readings ORDER BY id DESC LIMIT ?',(max(1,min(limit,200)),)).fetchall()
    return [dict(r) for r in rows]
@app.get('/api/readings/latest')
def latest():
    with db() as c: r=c.execute('SELECT * FROM readings ORDER BY id DESC LIMIT 1').fetchone()
    return dict(r) if r else {'available':False,'message':'Waiting for first ESP32 reading'}
@app.post('/api/scans')
def add_scan(x:Scan):
    stamp=datetime.now(timezone.utc).isoformat()
    with db() as c: cur=c.execute('INSERT INTO scans(timestamp,plant_name,health_status,notes,confidence) VALUES(?,?,?,?,?)',(stamp,x.plant_name,x.health_status,x.notes,x.confidence))
    return {'ok':True,'id':cur.lastrowid,'timestamp':stamp}
@app.get('/api/scans')
def scans(limit:int=20):
    with db() as c: rows=c.execute('SELECT * FROM scans ORDER BY id DESC LIMIT ?',(max(1,min(limit,100)),)).fetchall()
    return [dict(r) for r in rows]
@app.get('/api/status')
def status():
    with db() as c: r=c.execute('SELECT timestamp FROM readings ORDER BY id DESC LIMIT 1').fetchone()
    return {'controller':'online' if r else 'waiting','sensors':'active' if r else 'waiting','motor_driver':'installed_not_operational','motors':'not_commanded','last_reading':r['timestamp'] if r else None}

@app.get('/api/ai/status')
def ai_status():
    from app.tomato_classifier import model_status
    return model_status()

@app.post('/api/ai/diagnose')
async def diagnose_plant(file: UploadFile = File(...)):
    """Classify an uploaded tomato leaf image using the trained PyTorch checkpoint."""
    from app.tomato_classifier import predict_image

    if not file.content_type or not file.content_type.startswith('image/'):
        raise HTTPException(400, 'File must be an image')

    image_data = await file.read()
    if not image_data:
        raise HTTPException(400, 'Uploaded image is empty')
    if len(image_data) > 12 * 1024 * 1024:
        raise HTTPException(413, 'Image must be smaller than 12 MB')

    try:
        result = predict_image(image_data)
    except FileNotFoundError as exc:
        raise HTTPException(503, f'Tomato model is not installed: {exc}')
    except Exception as exc:
        raise HTTPException(500, f'Tomato model could not process this image: {exc}')

    # Save a copy for scan history, using a generated safe filename.
    stamp = datetime.now(timezone.utc).isoformat()
    image_name = f"tomato_{datetime.now().strftime('%Y%m%d_%H%M%S_%f')}.jpg"
    try:
        from PIL import Image
        import io
        Image.open(io.BytesIO(image_data)).convert('RGB').save(UPLOAD_DIR / image_name, format='JPEG')
    except Exception:
        image_name = None

    with db() as c:
        c.execute(
            'INSERT INTO scans(timestamp,plant_name,health_status,notes,confidence) VALUES(?,?,?,?,?)',
            (stamp, result['disease'], result['status'], result['recommendations'], result['confidence'])
        )

    return {
        'ok': True,
        **result,
        'image_path': image_name,
    }
