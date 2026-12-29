# ⚡ PlantRover AI - Manual Startup

## Simple 2-Step Process

### Step 1: Start Backend

**Open Terminal 1:**
```powershell
cd backend
.\.venv\Scripts\Activate.ps1
uvicorn app.main:app --reload --host 0.0.0.0
```

**Wait for:**
```
INFO: Application startup complete.
```

✅ Backend running at: http://127.0.0.1:8000

---

### Step 2: Start Frontend

**Open Terminal 2 (NEW window):**
```powershell
cd frontend
npm run dev
```

**Wait for:**
```
✓ Ready in 8.1s
```

✅ Dashboard running at: http://localhost:3000

---

### Step 3: Open Browser

Navigate to: **http://localhost:3000**

---

## First Time Setup

If you get errors, run these first:

### Backend Setup:
```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### Frontend Setup:
```powershell
cd frontend
npm install
Copy-Item .env.local.example .env.local
```

---

## Test It Works

```powershell
.\test_reading.ps1
```

Check the dashboard - new data should appear!

---

## Stop Services

Press `Ctrl+C` in each terminal window, or just close them.
