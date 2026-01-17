# PawsCura

PawsCura is a lightweight Flask web application that classifies dog skin images into three classes - Bacterial Dermatitis, Fungal Infection, or Healthy — using a pretrained Keras model. The app provides a simple web UI for image upload, returns a prediction with a confidence score, and displays disease descriptions and suggested remedies (with a Deepseek-based optional enrichment).

---

## Table of contents

- [Features](#features)
- [Repository structure](#repository-structure)
- [Quickstart (Windows)](#quickstart-windows)
- [Manual install (cross-platform)](#manual-install-cross-platform)
- [Usage](#usage)
- [API endpoints](#api-endpoints)
- [Frontend flow](#frontend-flow)
- [Model assets and inference details](#model-assets-and-inference-details)
- [Security, privacy & configuration notes](#security-privacy--configuration-notes)
- [Deployment recommendations](#deployment-recommendations)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

---

## Features

- Simple web UI for uploading dog skin images and viewing diagnostic results.
- Server-side inference using a Keras model (`model.h5`).
- Optional enrichment of disease descriptions via Deepseek API (if configured).
- Exportable/printable result view (PDF/print from the browser).
- Included model exports: Keras (`.h5`), TFLite (`.tflite`), and TFJS conversion (`tfjs` folder).

---

## Repository structure (key files)

- `app.py` — Flask backend: model loading, `/predict` endpoint, `/disease-info` endpoint, static file serving.
- `requirements.txt` — Python dependencies.
- `setup_and_run.bat` — convenience batch for Windows to create venv and run the app.
- `frontend/` — static frontend assets:
  - `index.html`, `results.html`, `script.js`, `results.js`, `styles.css`, images.
- `Trained-Model/` — model artifacts and helper scripts:
  - `model/model.h5` — primary Keras model used for inference.
  - `model/optimized_model.tflite` — TFLite conversion.
  - `model/tfjs/` — TFJS converted model files.
  - `model_test.py` — small utility to test model predictions locally.

---

## Quickstart (Windows)

The project includes a helper batch script; from the repo root run:

```powershell
.\setup_and_run.bat
```

This should create a virtual environment, install dependencies, and start the Flask dev server. If you prefer step-by-step manual commands, see the next section.

---

## Manual install (cross-platform)

1. Create and activate a virtual environment.

Windows (PowerShell):

```powershell
python -m venv venv
venv\Scripts\Activate.ps1
```

Windows (cmd.exe):

```cmd
python -m venv venv
venv\Scripts\activate.bat
```

macOS / Linux:

```bash
python3 -m venv venv
source venv/bin/activate
```

2. Upgrade pip and install requirements:

```bash
python -m pip install --upgrade pip
pip install -r requirements.txt
```

3. Run the Flask app:

```bash
python app.py
```

4. Open the app in your browser at `http://127.0.0.1:5000/`.

---

## Usage

- Open the app in a browser and use the upload UI on the landing page (`frontend/index.html`) to choose a dog skin image.
- The frontend sends the image to the server's `POST /predict` endpoint. The server returns the predicted class and confidence.
- The results view (`frontend/results.html`) displays a bar for confidence and human-friendly information about the predicted condition.

---

## API endpoints

- `POST /predict` — Accepts multipart-form image upload under field name `image`. Returns JSON with keys:

  - `prediction` — one of `Bacterial Dermatitis`, `Fungal Infection`, or `Healthy`.
  - `confidence` — confidence score (0–1 float).

- `GET /disease-info?disease=<name>` — Returns a JSON object containing a description and suggested remedies for the disease. If a Deepseek API key is configured, the app attempts to enrich the description via Deepseek; otherwise, it falls back to static text.

- Static files are served from the `frontend/` folder (root `/`).

---

## Frontend flow

- Main upload page: `frontend/index.html`
  - Uses `frontend/script.js` to preview images client-side and upload to `/predict`.
  - After receiving prediction, the frontend stores a DataURL image in `localStorage` and redirects to `frontend/results.html`.
- Results page: `frontend/results.html` + `frontend/results.js`
  - Reads prediction and confidence from query parameters, fetches disease info from `/disease-info`, renders a friendly report, and supports PDF export.

Note: The app temporarily stores the uploaded image in browser `localStorage` for transfer between pages; this can hit size limits and may raise privacy considerations.

---

## Model assets and inference details

- The server loads the Keras model from `Trained-Model/model/model.h5` at startup.
- Input images are preprocessed (resized to 150×150 and normalized by dividing by 255) before inference.
- Class mapping (index → label) used by the app:
  - `0` → `Bacterial Dermatitis`
  - `1` → `Fungal Infection`
  - `2` → `Healthy`
- Alternative exports included (not used by the Flask app by default):
  - `optimized_model.tflite` — for embedded or mobile inference.
  - `tfjs/` — for browser-side inference via TensorFlow.js.

---

## Security, privacy & configuration notes

- Do not commit secrets. If you have an API key in a `.env` file, remove it from the repository and rotate the key.
- The Flask server runs with `debug=True` in development. Disable debug mode (`debug=False`) for production and serve via a WSGI server.
- Uploaded images are accepted and briefly stored then processed server-side; validate file types and sizes in production.
- The frontend uses `localStorage` to pass images between pages. This can expose user images to other scripts in the same origin — avoid storing sensitive images persistently.

Configuration via environment variables (recommended):

- `DEEPSEEK_API_KEY` — optional key used to enrich disease descriptions.

---

## Deployment recommendations

- Use a production WSGI server (e.g., Gunicorn on Linux or Waitress on Windows) rather than the Flask dev server.
- Consider exporting the model to a lighter runtime for production (TFLite, TensorFlow Serving, or TensorFlow-TRT depending on platform) to reduce memory usage and improve inference latency.
- Add input validation (MIME check, max file size) and request rate-limiting.
- Add logging and monitoring for model errors and API failures.

Example Gunicorn command (Linux):

```bash
gunicorn --workers 3 --bind 0.0.0.0:8000 app:app
```

On Windows, consider `waitress`:

```powershell
pip install waitress
waitress-serve --port=5000 app:app
```

---

## Troubleshooting

- If the server fails to import TensorFlow or the model:

  - Verify the Python version and the `tensorflow` package version in `requirements.txt`.
  - Ensure the virtual environment is activated and dependencies are installed.
  - Confirm there is sufficient memory for loading the model.

- If predictions are always the same class or low-confidence:

  - Confirm input preprocessing matches training (image size, normalization).
  - Test `Trained-Model/model_test.py` locally with a sample image to validate the model file.

- If static frontend assets don't load:
  - Ensure you started the server from the repository root and that `frontend/` is present.

---

## Contributing

- Please open issues or PRs for bug fixes, documentation improvements, or enhancement proposals.
- Add unit tests for endpoints and model inference where possible.

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
