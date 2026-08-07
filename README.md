# CareerAI
CareerAI is an AI-powered career guidance system built with Flutter and Flask that helps users discover suitable career paths through machine learning, personalized recommendations, an AI chatbot, resume building, and structured career roadmaps.

## Project Parts

- Flutter app: prediction, chatbot, resume builder, and career roadmaps.
- Flask API: `/predict`, `/chat`, `/resume`, `/careers`, `/health`.
- ML artifacts: `career_model.pkl`, `encoders.pkl`, and `simple_career_model.py`.

## Local Run

Start the Flask backend:

```bash
pip install -r requirements.txt
python app.py
```

Run the Flutter app:

```bash
flutter pub get
flutter run
```

The Flutter app uses `http://127.0.0.1:5000` by default.

## Deploy Backend on Render

1. Push this project to GitHub.
2. Open Render and create a new Web Service from the repo.
3. Use these settings:
   - Environment: `Python`
   - Build command: `pip install -r requirements.txt`
   - Start command: `gunicorn app:app`
   - Health check path: `/health`
4. Add optional environment variables for chatbot LLM support:
   - `OPENROUTER_API_KEY`
   - `OPENROUTER_MODEL`
   - `LLM_SITE_URL`
   - `LLM_APP_NAME`
5. Deploy and copy the backend URL, for example:

```text
https://career-guidance-api.onrender.com
```

## Build Flutter Web for Deployment

Use your deployed backend URL:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://career-guidance-api.onrender.com
```

Then deploy the generated folder:

```text
build/web
```

You can host `build/web` on Netlify, Vercel, Firebase Hosting, GitHub Pages, or any static hosting service.

## Deploy Frontend on Netlify

1. Run the Flutter web build command above.
2. Drag and drop `build/web` into Netlify, or connect the GitHub repo.
3. If using Netlify build settings:
   - Build command: `flutter build web --release --dart-define=API_BASE_URL=https://career-guidance-api.onrender.com`
   - Publish directory: `build/web`

## Important


# 📸 Application Screenshots

### Dashboard & Home
<img src="1.1.png" width="250"/> <img src="1.2.png" width="250"/>

### Career Prediction
<img src="1.3.png" width="250"/> <img src="1.4.png" width="250"/> <img src="1.5.png" width="250"/>

### Career Results & Profile
<img src="1.6.png" width="250"/> <img src="1.7.png" width="250"/>

### Resume Builder
<img src="1.8.png" width="250"/>


<img src="1.9.png" width="250"/>
### AI Career Chatbot
<img src="1.99.png" width="250"/>

For production, do not keep the Flutter API URL as `127.0.0.1`. Always pass your deployed backend URL using `--dart-define=API_BASE_URL=...`.
