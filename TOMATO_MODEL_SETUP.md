# PlantRover AI — Existing Tomato Model Integration

Your supplied `tomato_model(1).pth` checkpoint is integrated as a PyTorch MobileNetV3-Small classifier.

## What is included

- `backend/models/tomato_model.pth` — supplied trained checkpoint.
- `backend/app/tomato_classifier.py` — loads the checkpoint and performs six-class inference.
- `backend/app/main.py` — `/api/ai/status` and `/api/ai/diagnose` endpoints.
- `frontend/app/page.tsx` — displays the real model architecture, six classes, predictions, class scores and recommendations.
- `backend/requirements.txt` — includes PyTorch and torchvision.

## Run on Windows

1. Extract this project folder.
2. Open Command Prompt in `PlantRover_AI_Fresh_Project\backend`.
3. Activate your existing backend virtual environment if you have one:
   ` .venv\Scripts\activate `
   If the old environment causes dependency problems, create a fresh one:
   `python -m venv .venv` then `.venv\Scripts\activate`
4. Install backend dependencies:
   `python -m pip install --upgrade pip`
   `pip install -r requirements.txt`
5. Start the backend using your existing startup command, or:
   `uvicorn app.main:app --reload --host 127.0.0.1 --port 8000`
6. Open `http://127.0.0.1:8000/api/ai/status`. It should return `loaded: true`.
7. Start the frontend in a second terminal using your existing frontend command (`npm run dev`).

## API

- `GET /api/ai/status` — model load status and supported classes.
- `POST /api/ai/diagnose` — multipart form upload with field name `file`.

The model file is expected at `backend/models/tomato_model.pth`. To use another location, set
`TOMATO_MODEL_PATH` to the full path of the checkpoint.

## Model notes

- Architecture: MobileNetV3-Small
- Input: 224 × 224 RGB
- Outputs: Early Blight, Healthy, Late Blight, Tomato Yellow Leaf Curl Virus, Leaf Mold, Septoria Leaf Spot.
- Preprocessing uses RGB resize, tensor conversion and standard ImageNet mean/std normalization.
- The checkpoint's softmax score is shown as confidence; it is not a measured accuracy or a guarantee of diagnosis.
- This is a tomato-only six-class model. Other plants and diseases outside these classes may be misclassified.
- The original dashboard, sensor, camera, database and scan-history structure is retained.

## Verification performed during integration

- Python syntax compilation succeeded for the new classifier and FastAPI application.
- The supplied checkpoint loaded strictly into MobileNetV3-Small with matching state-dictionary keys.
- The API's model-status loader returned `loaded: true` in the integration environment.
- A full frontend production build and live ESP32 hardware test were not performed here.
