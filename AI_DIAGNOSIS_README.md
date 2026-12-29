# PlantRover AI — Tomato Disease Diagnosis

The current diagnosis endpoint uses the supplied trained PyTorch MobileNetV3-Small checkpoint.

See `TOMATO_MODEL_SETUP.md` for installation, startup, supported classes and API details.

Supported classes:
- Early Blight
- Healthy
- Late Blight
- Tomato Yellow Leaf Curl Virus
- Leaf Mold
- Septoria Leaf Spot

The model is a decision-support classifier. Its displayed confidence is a softmax score, not a validated accuracy figure or a confirmed plant diagnosis.
