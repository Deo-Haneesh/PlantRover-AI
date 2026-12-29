# 🌿 PlantRover AI - START HERE

## Quick Start (30 seconds)

### Option A: Automatic (Easiest)
1. Open PowerShell in project folder
2. Run this command:
   ```powershell
   .\start_plantrover.ps1
   ```
3. Wait 10-15 seconds for services to start
4. Open browser: http://localhost:3000

That's it! ✅

---

## Option B: Manual Start (Full Control)

### Step 1: Start Backend (Terminal 1)
```powershell
cd backend
.\.venv\Scripts\Activate.ps1
uvicorn app.main:app --reload --host 0.0.0.0
```
✅ Backend running at: http://127.0.0.1:8000

### Step 2: Start Frontend (Terminal 2 - New Window)
```powershell
cd frontend
npm run dev
```
✅ Dashboard running at: http://localhost:3000

### Step 3: Open Dashboard
Open browser and go to: **http://localhost:3000**

---

## First Time Setup Only

If this is your **first time** running the project:

### 1. Check Prerequisites
```powershell
.\check_status_simple.ps1
```

### 2. Install Missing Dependencies (if needed)

**Backend:**
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

**Frontend:**
```powershell
cd frontend
npm install
```

### 3. Create Environment File (if missing)
```powershell
Copy-Item frontend\.env.local.example frontend\.env.local
```

---

## Verify Everything Works

### Send Test Data
```powershell
.\test_reading.ps1
```

Check the dashboard - you should see the new reading appear!

---

## Troubleshooting

### "Port already in use"
Something else is using port 8000 or 3000.

**Find what's using the port:**
```powershell
netstat -ano | findstr :8000
netstat -ano | findstr :3000
```

**Kill the process:**
```powershell
taskkill /PID <PID_NUMBER> /F
```

### "Cannot find python"
Install Python 3.11+ from: https://www.python.org/downloads/

### "Cannot find npm"
Install Node.js 18+ from: https://nodejs.org/

### "Virtual environment not found"
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### "node_modules not found"
```powershell
cd frontend
npm install
```

---

## Stop the Project

**Method 1:** Close both terminal windows

**Method 2:** Press `Ctrl+C` in each terminal

---

## What to Do Next

1. ✅ **View Dashboard**: http://localhost:3000
2. ✅ **Explore API**: http://127.0.0.1:8000/docs
3. ✅ **Send Test Data**: `.\test_reading.ps1 -Count 10`
4. ✅ **Setup ESP32**: See `firmware/README.md`

---

## Quick Reference

| Command | Purpose |
|---------|---------|
| `.\start_plantrover.ps1` | Start everything |
| `.\check_status_simple.ps1` | Check status |
| `.\test_reading.ps1` | Send test data |
| `Ctrl+C` | Stop services |

---

## Need Help?

- 📖 Quick Start: `QUICK_START.md`
- 🏗️ Architecture: `ARCHITECTURE.md`
- 🧪 Testing: `TESTING.md`
- 🔧 Hardware: `firmware/README.md`

---

**Happy Monitoring! 🌱**
