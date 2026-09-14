# 🚀 CareerAI — AI-Powered Career Guidance System

<p align="center">
  <strong>AI-powered career discovery, prediction, chatbot assistance, resume building, and personalised career guidance.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Python-3.x-3776AB?style=for-the-badge&logo=python&logoColor=white"/>
  <img src="https://img.shields.io/badge/Flask-REST%20API-000000?style=for-the-badge&logo=flask&logoColor=white"/>
  <img src="https://img.shields.io/badge/Flutter-Mobile%20%26%20Web-02569B?style=for-the-badge&logo=flutter&logoColor=white"/>
  <img src="https://img.shields.io/badge/Machine%20Learning-Scikit--learn-F7931E?style=for-the-badge&logo=scikit-learn&logoColor=white"/>
  <img src="https://img.shields.io/badge/LLM-OpenRouter-412991?style=for-the-badge"/>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/REST%20API-JSON-00ADD8?style=flat-square"/>
  <img src="https://img.shields.io/badge/Deployment-Render-46E3B7?style=flat-square"/>
  <img src="https://img.shields.io/badge/Frontend-Netlify-00C7B7?style=flat-square"/>
  <img src="https://img.shields.io/badge/License-Educational-lightgrey?style=flat-square"/>
</p>

---

## 📌 Overview

**CareerAI** is a full-stack AI-powered career guidance platform built using **Flutter and Flask**.

The system combines:

- 🤖 Machine learning-based career prediction
- 💬 LLM-powered conversational chatbot
- 🎯 Personalised career recommendations
- 🗺️ Structured career roadmaps
- 📄 Resume builder
- 🔌 REST API integration
- 🧠 LLM application development
- ☁️ Cloud deployment
- 🧪 API and application testing

The application follows a client-server architecture where the Flutter application communicates with a Python Flask backend through **HTTP and JSON**.

The backend coordinates machine-learning prediction, career information, resume workflows, and external LLM services.

---

# ✨ Key Features

### 🤖 AI Career Prediction

Analyse user-provided information and use a trained machine-learning model to predict suitable career paths.

### 💬 AI Career Chatbot

An LLM-powered chatbot allows users to ask career-related questions using natural-language conversation.

### 🎯 Personalised Recommendations

Generate career guidance based on user information and predicted career paths.

### 🗺️ Career Roadmaps

Provide structured information about career paths, skills, and potential learning directions.

### 📄 Resume Builder

Allows users to create and manage resume-related information through the application.

### 🔌 REST API

Flask provides backend endpoints for communication between the frontend and application services.

### ☁️ Cloud Deployment

The backend can be deployed on **Render**, while the Flutter web frontend can be deployed through **Netlify** or another static hosting provider.

### 🔐 Environment-Based Configuration

LLM credentials and configuration are handled through environment variables instead of being hard-coded into the source code.

---

# 🏗️ System Architecture

```text
                           ┌─────────────────────┐
                           │        USER         │
                           └──────────┬──────────┘
                                      │
                                      ▼
                           ┌─────────────────────┐
                           │   Flutter Client    │
                           │                     │
                           │  • Prediction       │
                           │  • AI Chatbot       │
                           │  • Resume Builder   │
                           │  • Career Roadmaps  │
                           │  • Career Results   │
                           └──────────┬──────────┘
                                      │
                                HTTP / JSON
                                      │
                                      ▼
                           ┌─────────────────────┐
                           │    Flask Backend    │
                           │                     │
                           │  /predict           │
                           │  /chat              │
                           │  /resume            │
                           │  /careers           │
                           │  /health            │
                           └─────────┬───────────┘
                                     │
                     ┌───────────────┼────────────────┐
                     │               │                │
                     ▼               ▼                ▼
             ┌─────────────┐ ┌──────────────┐ ┌──────────────┐
             │     ML      │ │  LLM Service │ │ Career Data  │
             │   Model     │ │              │ │              │
             │             │ │  OpenRouter  │ │ Career Info  │
             │ career_     │ │  LLM API     │ │ Roadmaps     │
             │ model.pkl   │ │              │ │              │
             └──────┬──────┘ └──────┬───────┘ └──────┬───────┘
                    │               │                │
                    └───────────────┼────────────────┘
                                    ▼
                         ┌─────────────────────┐
                         │  Career Guidance    │
                         │     Response        │
                         └─────────────────────┘


#  Application Workflow

```text

User
 │
 ▼
Flutter Application
 │
 ├── Career Prediction
 │       │
 │       ▼
 │    Flask API
 │       │
 │       ▼
 │    ML Model
 │       │
 │       ▼
 │ Career Prediction
 │
 ├── AI Chatbot
 │       │
 │       ▼
 │    Flask API
 │       │
 │       ▼
 │   OpenRouter
 │       │
 │       ▼
 │   LLM Response
 │
 ├── Resume Builder
 │       │
 │       ▼
 │    Flask API
 │
 └── Career Information
         │
         ▼
      Flask API
         │
         ▼
    Career Data



Run the Flutter app:

```bash
flutter pub get
flutter run
```
# 🧩 Project Components

| Component | Technology | Purpose |
|---|---|---|
| Frontend | Flutter | User interface |
| Backend | Flask | Application backend |
| API | REST / HTTP | Frontend-backend communication |
| Data Format | JSON | API data exchange |
| ML Model | Scikit-learn | Career prediction |
| LLM | OpenRouter | AI chatbot |
| Model Artifacts | Pickle | Stored ML model and encoders |
| Server | Gunicorn | Production Flask server |
| Backend Hosting | Render | Cloud deployment |
| Frontend Hosting | Netlify | Flutter Web deployment |
| Version Control | Git / GitHub | Source management |

---

# 🛠️ Technology Stack

## Programming Languages

- Python
- Dart

## Artificial Intelligence

- Machine Learning
- Large Language Models (LLMs)
- LLM API Integration
- Prompt Engineering
- AI Chatbot
- Career Recommendation
- Natural Language Processing Concepts

## Machine Learning

- Scikit-learn
- Feature Preprocessing
- Feature Encoding
- Model Inference
- Prediction Workflows
- Model Validation

## Backend

- Flask
- REST API
- HTTP
- JSON
- API Integration
- Input Validation
- Error Handling
- Health Monitoring

## Frontend

- Flutter
- Flutter Web
- Dart

## Deployment

- Render
- Netlify
- Gunicorn

## Development Tools

- Git
- GitHub
- VS Code
- Jupyter Notebook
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
