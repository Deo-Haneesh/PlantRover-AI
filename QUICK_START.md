# PlantRover AI - Quick Start Guide

Get the system running in under 5 minutes!

## Prerequisites
- Windows 10/11
- Python 3.11+ installed
- Node.js 18+ installed
- Git (optional)

## Step 1: Backend Setup (2 minutes)

```powershell
# Navigate to backend directory
cd backend

# Activate virtual environment
.\.venv\Scripts\Activate.ps1

# Start the API server
uvicorn app.main:app --reload --host 0.0.0.0
```

✅ Backend running at: http://127.0.0.1:8000  
📖 API docs: http://127.0.0.1:8000/docs

## Step 2: Frontend Setup (2 minutes)

**Open a NEW terminal window**

```powershell
# Navigate to frontend directory
cd frontend

# Create environment file (first time only)
Copy-Item .env.local.example .env.local

# Start the dashboard
npm run dev
```

✅ Dashboard running at: http://localhost:3000

## Step 3: Test with Mock Data (1 minute)

**Open a third terminal window**

```powershell
# Send a test reading
$data = @{
    soil_moisture = 65
    temperature = 28.5
    humidity = 70
    distance = 25
    source = "test"
} | ConvertTo-Json

Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/readings' `
  -Method Post -Body $data -ContentType 'application/json'
```

Refresh the dashboard (http://localhost:3000) to see your data!

## Next Steps

### Hardware Integration
See `firmware/README.md` for:
- ESP32 sensor wiring
- Arduino IDE setup
- Firmware upload instructions
- ESP32-CAM configuration

### Development
- Backend code: `backend/app/main.py`
- Frontend code: `frontend/app/page.tsx`
- Styling: `frontend/app/globals.css`

### Configuration
**Backend:**
- Database location: `backend/data/plantrover.db`
- Environment variable: `DATABASE_PATH` (optional)

**Frontend:**
- API URL: Edit `frontend/.env.local`
- Camera URL: Edit `frontend/.env.local`

## Troubleshooting

### Backend won't start
```powershell
# Check Python version
python --version  # Should be 3.11 or higher

# Reinstall dependencies
cd backend
pip install -r requirements.txt
```

### Frontend won't start
```powershell
# Check Node version
node --version  # Should be 18 or higher

# Reinstall dependencies
cd frontend
npm install
```

### "Module not found" errors
Make sure you're in the correct directory and virtual environment is activated.

### Port already in use
- Backend (8000): Another app is using port 8000
- Frontend (3000): Another Next.js app is running

Kill the process or change the port.

## Production Deployment

**Backend (Uvicorn):**
```powershell
uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4
```

**Frontend (Next.js):**
```powershell
npm run build
npm start
```

## Support

- 📖 Full README: `README.md`
- 🔧 Firmware Guide: `firmware/README.md`
- 🐛 Issues: Check terminal logs
- 📊 API Documentation: http://127.0.0.1:8000/docs

---

**Happy monitoring! 🌿**
