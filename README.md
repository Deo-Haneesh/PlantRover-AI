# PlantRover AI — Fresh Dashboard Project

Responsive dashboard for the Intelligent Plant Health Monitoring Rover.

## Stack
- Next.js 14 + React frontend
- FastAPI backend
- SQLite storage
- Configurable ESP32-CAM MJPEG stream

## Run on Windows
### Backend
```powershell
cd backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0
```
API docs: http://127.0.0.1:8000/docs

### Frontend (new terminal)
```powershell
cd frontend
npm install
Copy-Item .env.local.example .env.local
npm run dev
```
Dashboard: http://localhost:3000

## Hardware integration
The ESP32 should POST real values to `http://<laptop-ip>:8000/api/readings`:
```json
{"soil_moisture":62,"temperature":28.4,"humidity":67,"distance":32,"source":"esp32"}
```
Soil moisture is calibrated percentage (0–100); distance is centimetres. The dashboard does not invent readings: it displays waiting states until data arrives. Configure the camera URL in `frontend/.env.local`; default is `http://192.168.4.1:81/stream`.

L298N is shown as installed / not operational. Motors are not commanded by this dashboard; keep motor supply disconnected as per the current demonstration scope. AI disease diagnosis is not claimed unless an actual model is integrated.
