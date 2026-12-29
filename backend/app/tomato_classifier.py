"""PlantRover AI tomato disease classifier using the supplied PyTorch checkpoint."""
from __future__ import annotations

import io
import os
from pathlib import Path
from typing import Any

import torch
from PIL import Image
from torchvision import models, transforms

MODEL_PATH = Path(os.getenv(
    "TOMATO_MODEL_PATH",
    str(Path(__file__).resolve().parents[1] / "models" / "tomato_model.pth")
))

# These labels and their order are read from the supplied checkpoint.
CLASS_NAMES = [
    "Tomato_Early_Blight",
    "Tomato_Healthy",
    "Tomato_leaf_late_blight",
    "Tomato_leaf_yellow_curl_virus",
    "Tomato_mold_leaf",
    "Tomato_septora_leaf_spot",
]

DISPLAY_NAMES = {
    "Tomato_Early_Blight": "Early Blight",
    "Tomato_Healthy": "Healthy",
    "Tomato_leaf_late_blight": "Late Blight",
    "Tomato_leaf_yellow_curl_virus": "Tomato Yellow Leaf Curl Virus",
    "Tomato_mold_leaf": "Leaf Mold",
    "Tomato_septora_leaf_spot": "Septoria Leaf Spot",
}

RECOMMENDATIONS = {
    "Tomato_Early_Blight": (
        "Remove badly affected lower leaves, avoid wetting foliage, improve airflow, "
        "and use a locally approved tomato fungicide according to its label."
    ),
    "Tomato_Healthy": (
        "No disease symptoms were selected by the model. Continue consistent watering, "
        "good airflow, and regular inspection."
    ),
    "Tomato_leaf_late_blight": (
        "Treat this prediction seriously: isolate affected plants, remove severely "
        "infected material safely, avoid overhead watering, and seek local agricultural "
        "advice promptly. Follow approved fungicide labels."
    ),
    "Tomato_leaf_yellow_curl_virus": (
        "Check for whiteflies and characteristic leaf curling. Remove confirmed infected "
        "plants where advised, manage whiteflies, and use resistant varieties in future."
    ),
    "Tomato_mold_leaf": (
        "Improve ventilation, reduce prolonged leaf wetness, avoid overhead irrigation, "
        "and remove affected leaves. Follow local disease-management guidance."
    ),
    "Tomato_septora_leaf_spot": (
        "Remove infected lower leaves, avoid soil splash onto foliage, mulch around the "
        "plant, and water at soil level. Use only locally approved treatments."
    ),
}

_model = None
_device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
_load_error: str | None = None

_preprocess = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize(
        mean=[0.485, 0.456, 0.406],
        std=[0.229, 0.224, 0.225],
    ),
])

def _load_model():
    global _model, _load_error
    if _model is not None:
        return _model
    if not MODEL_PATH.exists():
        _load_error = f"Model file not found: {MODEL_PATH}"
        raise FileNotFoundError(_load_error)

    checkpoint: Any = torch.load(MODEL_PATH, map_location="cpu", weights_only=False)
    if not isinstance(checkpoint, dict) or "model_state_dict" not in checkpoint:
        raise ValueError("Unsupported checkpoint format: expected model_state_dict.")

    architecture = checkpoint.get("architecture", "mobilenet_v3_small")
    class_names = checkpoint.get("class_names", CLASS_NAMES)
    num_classes = int(checkpoint.get("num_classes", len(class_names)))
    if architecture != "mobilenet_v3_small":
        raise ValueError(f"Unsupported model architecture: {architecture}")
    if list(class_names) != CLASS_NAMES or num_classes != len(CLASS_NAMES):
        raise ValueError("Checkpoint class labels/order do not match the configured six classes.")

    model = models.mobilenet_v3_small(weights=None)
    model.classifier[3] = torch.nn.Linear(model.classifier[3].in_features, num_classes)
    model.load_state_dict(checkpoint["model_state_dict"], strict=True)
    model.to(_device)
    model.eval()
    _model = model
    _load_error = None
    return _model

def model_status():
    try:
        _load_model()
        return {
            "loaded": True,
            "model": "MobileNetV3-Small",
            "framework": "PyTorch",
            "classes": [DISPLAY_NAMES[x] for x in CLASS_NAMES],
            "device": str(_device),
            "message": "Tomato disease classifier is ready.",
        }
    except Exception as exc:
        return {
            "loaded": False,
            "model": "MobileNetV3-Small",
            "framework": "PyTorch",
            "classes": [DISPLAY_NAMES[x] for x in CLASS_NAMES],
            "message": str(exc),
        }

def predict_image(image_bytes: bytes) -> dict:
    model = _load_model()
    image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
    tensor = _preprocess(image).unsqueeze(0).to(_device)

    with torch.inference_mode():
        logits = model(tensor)
        probabilities = torch.softmax(logits, dim=1)[0].detach().cpu()

    index = int(torch.argmax(probabilities).item())
    class_name = CLASS_NAMES[index]
    confidence = float(probabilities[index].item() * 100.0)

    return {
        "disease": DISPLAY_NAMES[class_name],
        "class_name": class_name,
        "confidence": round(confidence, 2),
        "status": "PyTorch tomato image classification complete",
        "recommendations": RECOMMENDATIONS[class_name],
        "is_healthy": class_name == "Tomato_Healthy",
        "model": "MobileNetV3-Small",
        "framework": "PyTorch",
        "method": "trained_checkpoint",
        "class_probabilities": {
            DISPLAY_NAMES[name]: round(float(probabilities[i].item() * 100.0), 2)
            for i, name in enumerate(CLASS_NAMES)
        },
        "note": (
            "Model prediction for decision support only. Confidence is the model's "
            "softmax score, not a guarantee of diagnostic accuracy."
        ),
    }
