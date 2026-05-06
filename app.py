"""
AI-Based Career Guidance System
Flask REST API — Week 3
Endpoints: /predict, /chat, /health
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
import json
import os
import pickle
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen
import numpy as np
import pandas as pd

app = Flask(__name__)
CORS(app, origins="*")  # Allow Flutter app to connect
BASE_DIR = Path(__file__).resolve().parent

# ─────────────────────────────────────────────
# LOAD MODEL & ENCODERS ON STARTUP
# ─────────────────────────────────────────────
with open(BASE_DIR / "career_model.pkl", "rb") as f:
    model = pickle.load(f)

with open(BASE_DIR / "encoders.pkl", "rb") as f:
    enc = pickle.load(f)

le_degree    = enc["le_degree"]
le_stream    = enc["le_stream"]
le_interest  = enc["le_interest"]
le_career    = enc["le_career"]
mlb_skills   = enc["mlb_skills"]
feature_cols = enc["feature_cols"]

print("✅ Model and encoders loaded successfully.")

# ─────────────────────────────────────────────
# CHATBOT INTENT DATA
# ─────────────────────────────────────────────
INTENTS = {
    "data scientist": {
        "description": "Data Scientists analyze complex data to help organizations make decisions.",
        "skills_needed": ["Python", "Machine Learning", "SQL", "Statistics", "Pandas", "NumPy"],
        "roadmap": "1. Learn Python → 2. Statistics & Math → 3. ML Algorithms → 4. Projects on Kaggle → 5. Portfolio",
        "avg_salary": "₹8–20 LPA (India) | $90k–$140k (US)"
    },
    "software engineer": {
        "description": "Software Engineers design, build, and maintain software systems.",
        "skills_needed": ["Java or Python", "DSA", "System Design", "Git", "OOP"],
        "roadmap": "1. Pick a language → 2. DSA practice → 3. Build projects → 4. Contribute to open source → 5. Interview prep",
        "avg_salary": "₹6–18 LPA (India) | $85k–$130k (US)"
    },
    "ai/ml engineer": {
        "description": "AI/ML Engineers build intelligent systems and machine learning pipelines.",
        "skills_needed": ["Python", "TensorFlow/PyTorch", "ML", "Deep Learning", "MLOps"],
        "roadmap": "1. Python & Math → 2. ML basics → 3. Deep Learning → 4. Deploy models → 5. Research papers",
        "avg_salary": "₹10–25 LPA (India) | $110k–$160k (US)"
    },
    "web developer": {
        "description": "Web Developers build and maintain websites and web applications.",
        "skills_needed": ["HTML", "CSS", "JavaScript", "React or Vue", "Node.js"],
        "roadmap": "1. HTML/CSS → 2. JavaScript → 3. Frontend framework → 4. Backend basics → 5. Deploy a project",
        "avg_salary": "₹4–14 LPA (India) | $70k–$110k (US)"
    },
    "cybersecurity analyst": {
        "description": "Cybersecurity Analysts protect systems from digital attacks and breaches.",
        "skills_needed": ["Networking", "Linux", "Python", "Penetration Testing", "SIEM Tools"],
        "roadmap": "1. Networking basics → 2. Linux → 3. Security fundamentals → 4. CEH/CompTIA → 5. Practice CTFs",
        "avg_salary": "₹6–16 LPA (India) | $85k–$125k (US)"
    },
    "cloud engineer": {
        "description": "Cloud Engineers design and manage cloud infrastructure on platforms like AWS, Azure, GCP.",
        "skills_needed": ["AWS/Azure/GCP", "Docker", "Kubernetes", "Terraform", "Linux"],
        "roadmap": "1. Linux basics → 2. AWS fundamentals → 3. Docker & K8s → 4. IaC tools → 5. Cloud certification",
        "avg_salary": "₹8–20 LPA (India) | $95k–$145k (US)"
    },
    "mobile app developer": {
        "description": "Mobile App Developers build apps for Android and iOS platforms.",
        "skills_needed": ["Flutter/Kotlin/Swift", "REST APIs", "Firebase", "UI/UX basics"],
        "roadmap": "1. Pick platform → 2. Language basics → 3. Build 2–3 apps → 4. Publish on Play Store → 5. Add backend",
        "avg_salary": "₹5–15 LPA (India) | $80k–$120k (US)"
    },
    "data analyst": {
        "description": "Data Analysts interpret data and generate actionable business insights.",
        "skills_needed": ["Excel", "SQL", "Python", "Tableau or Power BI", "Statistics"],
        "roadmap": "1. Excel & SQL → 2. Python basics → 3. Visualization tools → 4. Real datasets → 5. Dashboard projects",
        "avg_salary": "₹5–12 LPA (India) | $65k–$95k (US)"
    },
    "database administrator": {
        "description": "DBAs manage and maintain databases to ensure performance and availability.",
        "skills_needed": ["SQL", "Oracle/MySQL/PostgreSQL", "Backup & Recovery", "Performance Tuning"],
        "roadmap": "1. SQL mastery → 2. DBMS concepts → 3. Admin tools → 4. Certification (OCA/OCP) → 5. Cloud DB",
        "avg_salary": "₹5–14 LPA (India) | $75k–$110k (US)"
    },
    "ui/ux designer": {
        "description": "UI/UX Designers create intuitive and visually appealing digital interfaces.",
        "skills_needed": ["Figma", "Adobe XD", "User Research", "Prototyping", "Design Systems"],
        "roadmap": "1. Design principles → 2. Figma → 3. User research → 4. Build a portfolio → 5. Case studies",
        "avg_salary": "₹4–12 LPA (India) | $70k–$105k (US)"
    },
    "embedded systems engineer": {
        "description": "Embedded Engineers develop software for hardware devices like microcontrollers and IoT.",
        "skills_needed": ["C/C++", "Microcontrollers", "RTOS", "IoT Protocols", "Circuit Design"],
        "roadmap": "1. C programming → 2. Arduino/STM32 → 3. RTOS → 4. IoT protocols → 5. Hardware project",
        "avg_salary": "₹5–14 LPA (India) | $80k–$120k (US)"
    },
    "network engineer": {
        "description": "Network Engineers design and manage computer networks and infrastructure.",
        "skills_needed": ["Networking", "CCNA", "Routing/Switching", "Firewall", "Linux"],
        "roadmap": "1. Networking basics → 2. CCNA certification → 3. Routing & switching → 4. Security → 5. Cloud networking",
        "avg_salary": "₹4–12 LPA (India) | $70k–$100k (US)"
    },
    "backend developer": {
        "description": "Backend Developers build the server-side logic and APIs of applications.",
        "skills_needed": ["Python/Java/Node.js", "REST APIs", "SQL/NoSQL", "Docker", "Authentication"],
        "roadmap": "1. Programming language → 2. Databases → 3. REST API → 4. Authentication → 5. Deploy on cloud",
        "avg_salary": "₹6–16 LPA (India) | $85k–$125k (US)"
    },
}

GREETINGS    = ["hi", "hello", "hey", "good morning", "good evening", "howdy"]
THANKS       = ["thank", "thanks", "thank you", "great", "awesome", "nice"]
HELP_KEYS    = ["help", "what can you do", "options", "features"]
ABOUT_KEYS   = ["about", "what is this", "system", "app"]

def match_intent(message: str):
    msg = message.lower().strip()

    if any(g in msg for g in GREETINGS):
        return "greeting"
    if any(t in msg for t in THANKS):
        return "thanks"
    if any(h in msg for h in HELP_KEYS):
        return "help"
    if any(a in msg for a in ABOUT_KEYS):
        return "about"

    for career_key in INTENTS:
        if career_key in msg:
            return career_key

    # Fuzzy keyword match
    keyword_map = {
        "data science": "data scientist",
        "machine learning": "ai/ml engineer",
        "ml": "ai/ml engineer",
        "artificial intelligence": "ai/ml engineer",
        "web": "web developer",
        "frontend": "web developer",
        "android": "mobile app developer",
        "flutter": "mobile app developer",
        "ios": "mobile app developer",
        "security": "cybersecurity analyst",
        "hacking": "cybersecurity analyst",
        "cloud": "cloud engineer",
        "aws": "cloud engineer",
        "database": "database administrator",
        "sql": "data analyst",
        "ui": "ui/ux designer",
        "ux": "ui/ux designer",
        "design": "ui/ux designer",
        "embedded": "embedded systems engineer",
        "iot": "embedded systems engineer",
        "network": "network engineer",
        "backend": "backend developer",
        "api": "backend developer",
    }
    for kw, career in keyword_map.items():
        if kw in msg:
            return career

    return "unknown"

LLM_API_KEY = os.getenv("OPENROUTER_API_KEY") or os.getenv("LLM_API_KEY")
LLM_API_URL = os.getenv(
    "LLM_API_URL",
    "https://openrouter.ai/api/v1/chat/completions",
)
LLM_MODEL = os.getenv("LLM_MODEL", "openrouter/free")
LLM_SITE_URL = os.getenv("LLM_SITE_URL", "http://localhost:5000")
LLM_APP_NAME = os.getenv("LLM_APP_NAME", "AI Career Guidance")


def static_chat_reply(intent: str) -> str:
    if intent == "greeting":
        return ("Hello! I'm your AI Career Guide.\n"
                "Ask me about any career - Data Scientist, Web Developer, Cloud Engineer, and more!\n"
                "Or type 'help' to see what I can do.")

    if intent == "thanks":
        return "You're welcome! Feel free to ask anything about careers."

    if intent == "help":
        careers = ", ".join(INTENTS.keys()).title()
        return (f"I can help you with:\n"
                f"- Career descriptions and roadmaps\n"
                f"- Skills required for each career\n"
                f"- Salary ranges\n\n"
                f"Available careers: {careers}")

    if intent == "about":
        return ("This is an AI-Based Career Guidance System.\n"
                "It uses Machine Learning to predict the best career for you based on "
                "your degree, stream, skills, interests, and marks.\n"
                "Use the prediction form to get your personalized career recommendations!")

    if intent in INTENTS:
        info = INTENTS[intent]
        skills_str = ", ".join(info["skills_needed"])
        return (f"{intent.title()}\n\n"
                f"{info['description']}\n\n"
                f"Skills Needed:\n{skills_str}\n\n"
                f"Roadmap:\n{info['roadmap']}\n\n"
                f"Avg Salary:\n{info['avg_salary']}")

    return ("I didn't quite understand that.\n"
            "Try asking about a specific career like:\n"
            "- Tell me about Data Scientist\n"
            "- What skills do I need for Cloud Engineer?\n"
            "- Roadmap for AI/ML Engineer")


def build_career_context() -> str:
    rows = []
    for career, info in INTENTS.items():
        rows.append(
            f"{career.title()}: {info['description']} "
            f"Skills: {', '.join(info['skills_needed'])}. "
            f"Roadmap: {info['roadmap']}. "
            f"Salary: {info['avg_salary']}."
        )
    return "\n".join(rows)


def ask_llm(message: str, intent: str) -> str:
    if not LLM_API_KEY:
        raise RuntimeError(
            "Missing OPENROUTER_API_KEY or LLM_API_KEY environment variable."
        )

    system_prompt = (
        "You are an AI career guidance chatbot for students. "
        "Give practical, friendly, concise guidance about careers, skills, learning roadmaps, "
        "projects, resumes, interviews, and salary expectations. "
        "Use the provided career context when it is relevant. "
        "If the user asks for medical, legal, financial, or unsafe advice, keep the answer high-level "
        "and suggest talking to a qualified professional. "
        "Format answers for a mobile chat screen using short paragraphs and simple bullets.\n\n"
        f"Known career context:\n{build_career_context()}\n\n"
        f"Detected intent: {intent}"
    )
    payload = {
        "model": LLM_MODEL,
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": message},
        ],
        "temperature": 0.4,
        "max_tokens": 700,
    }
    body = json.dumps(payload).encode("utf-8")
    headers = {
        "Authorization": f"Bearer {LLM_API_KEY}",
        "Content-Type": "application/json",
        "HTTP-Referer": LLM_SITE_URL,
        "X-Title": LLM_APP_NAME,
    }
    req = Request(LLM_API_URL, data=body, headers=headers, method="POST")

    try:
        with urlopen(req, timeout=30) as response:
            result = json.loads(response.read().decode("utf-8"))
    except HTTPError as exc:
        error_body = exc.read().decode("utf-8", errors="ignore")
        raise RuntimeError(f"LLM API error {exc.code}: {error_body}") from exc
    except URLError as exc:
        raise RuntimeError(f"Could not reach LLM API: {exc.reason}") from exc

    choices = result.get("choices", [])
    if not choices:
        raise RuntimeError("LLM API returned no choices.")

    reply = choices[0].get("message", {}).get("content", "").strip()
    if not reply:
        raise RuntimeError("LLM API returned an empty reply.")
    return reply

# ─────────────────────────────────────────────
# ROUTE 1 — HEALTH CHECK
# ─────────────────────────────────────────────
@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "ok", "message": "Career Guidance API is running ✅"})

# ─────────────────────────────────────────────
# ROUTE 2 — CAREER PREDICTION
# ─────────────────────────────────────────────
@app.route("/predict", methods=["POST"])
def predict():
    """
    POST /predict
    Body (JSON):
    {
        "degree"   : "BTech",
        "stream"   : "CSE",
        "skills"   : ["Python", "ML", "SQL"],
        "interest" : "Analytics",
        "marks"    : 82
    }
    Returns top-3 career predictions with match %.
    """
    try:
        data = request.get_json()

        # Validate required fields
        required = ["degree", "stream", "skills", "interest", "marks"]
        for field in required:
            if field not in data:
                return jsonify({"error": f"Missing field: {field}"}), 400

        degree   = data["degree"]
        stream   = data["stream"]
        skills   = data["skills"]  # list of strings
        interest = data["interest"]
        marks    = float(data["marks"])

        # Encode degree
        try:
            deg_enc = le_degree.transform([degree])[0]
        except ValueError:
            deg_enc = 0

        # Encode stream
        try:
            str_enc = le_stream.transform([stream])[0]
        except ValueError:
            str_enc = 0

        # Encode interest
        try:
            int_enc = le_interest.transform([interest])[0]
        except ValueError:
            int_enc = 0

        marks_norm = marks / 100.0

        # Encode skills (multi-hot)
        skills_vec = pd.DataFrame(
            mlb_skills.transform([skills]),
            columns=[f"skill_{s}" for s in mlb_skills.classes_]
        )

        # Assemble input row
        base = pd.DataFrame(
            [[deg_enc, str_enc, int_enc, marks_norm]],
            columns=["degree_enc", "stream_enc", "interest_enc", "marks_norm"]
        )
        input_row = pd.concat([base, skills_vec], axis=1)
        input_row = input_row.reindex(columns=feature_cols, fill_value=0)

        # Predict probabilities → top 3
        probs   = model.predict_proba(input_row)[0]
        top3_idx = np.argsort(probs)[::-1][:3]

        predictions = []
        for idx in top3_idx:
            career_name = le_career.inverse_transform([idx])[0]
            confidence  = round(float(probs[idx]) * 100, 2)
            predictions.append({
                "career"       : career_name,
                "match_percent": confidence
            })

        return jsonify({
            "status"     : "success",
            "input"      : data,
            "predictions": predictions
        })

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# ─────────────────────────────────────────────
# ROUTE 3 — CHATBOT
# ─────────────────────────────────────────────
@app.route("/chat", methods=["POST"])
def chat():
    """
    POST /chat
    Body (JSON):
    {
        "message": "Tell me about Data Scientist"
    }
    Returns chatbot response.
    """
    try:
        data    = request.get_json()
        message = data.get("message", "").strip()

        if not message:
            return jsonify({"error": "Empty message"}), 400

        intent = match_intent(message)
        llm_used = False
        llm_error = None

        try:
            reply = ask_llm(message, intent)
            llm_used = True
        except Exception as e:
            llm_error = str(e)
            reply = static_chat_reply(intent)

        return jsonify({
            "status"   : "success",
            "message"  : message,
            "intent"   : intent,
            "llm_used" : llm_used,
            "llm_model": LLM_MODEL if llm_used else None,
            "llm_error": llm_error,
            "reply"    : reply
        })

        # Static intent responses
        if intent == "greeting":
            reply = ("👋 Hello! I'm your AI Career Guide.\n"
                     "Ask me about any career — Data Scientist, Web Developer, Cloud Engineer, and more!\n"
                     "Or type 'help' to see what I can do.")

        elif intent == "thanks":
            reply = "😊 You're welcome! Feel free to ask anything about careers."

        elif intent == "help":
            careers = ", ".join(INTENTS.keys()).title()
            reply = (f"I can help you with:\n"
                     f"• Career descriptions & roadmaps\n"
                     f"• Skills required for each career\n"
                     f"• Salary ranges\n\n"
                     f"Available careers: {careers}")

        elif intent == "about":
            reply = ("🎓 This is an AI-Based Career Guidance System.\n"
                     "It uses Machine Learning to predict the best career for you based on "
                     "your degree, stream, skills, interests, and marks.\n"
                     "Use the prediction form to get your personalized career recommendations!")

        elif intent in INTENTS:
            info  = INTENTS[intent]
            skills_str = ", ".join(info["skills_needed"])
            reply = (f"💼 *{intent.title()}*\n\n"
                     f"📌 {info['description']}\n\n"
                     f"🛠 Skills Needed:\n{skills_str}\n\n"
                     f"🗺 Roadmap:\n{info['roadmap']}\n\n"
                     f"💰 Avg Salary:\n{info['avg_salary']}")

        else:
            reply = ("🤔 I didn't quite understand that.\n"
                     "Try asking about a specific career like:\n"
                     "• 'Tell me about Data Scientist'\n"
                     "• 'What skills do I need for Cloud Engineer?'\n"
                     "• 'Roadmap for AI/ML Engineer'")

        return jsonify({
            "status" : "success",
            "message": message,
            "intent" : intent,
            "reply"  : reply
        })

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# ─────────────────────────────────────────────
# ROUTE 4 — GET ALL CAREER OPTIONS
# ─────────────────────────────────────────────
@app.route("/careers", methods=["GET"])
def get_careers():
    careers = list(INTENTS.keys())
    return jsonify({"status": "success", "careers": careers})

# ─────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────
# ─────────────────────────────────────────────
# ROUTE 5 — RESUME GENERATOR
# Add this inside app.py (before if __name__ == "__main__")
# ─────────────────────────────────────────────

CAREER_OBJECTIVES = {
    "data scientist": "A motivated Data Scientist with strong skills in Python, Machine Learning, and Statistical Analysis, seeking to leverage data-driven insights to solve complex business problems and drive organizational growth.",
    "ai/ml engineer": "An enthusiastic AI/ML Engineer with expertise in Deep Learning, NLP, and model deployment, eager to build intelligent systems that create real-world impact using cutting-edge technologies.",
    "software engineer": "A dedicated Software Engineer with solid foundations in Data Structures, Algorithms, and Object-Oriented Programming, passionate about building scalable, efficient, and maintainable software solutions.",
    "web developer": "A creative Web Developer proficient in modern frontend and backend technologies, committed to building responsive, user-friendly web applications with clean and efficient code.",
    "mobile app developer": "An innovative Mobile App Developer skilled in Flutter and Android development, focused on delivering high-performance, cross-platform mobile applications with exceptional user experience.",
    "cybersecurity analyst": "A vigilant Cybersecurity Analyst with knowledge of network security, ethical hacking, and threat analysis, dedicated to protecting digital assets and ensuring system integrity.",
    "cloud engineer": "A results-driven Cloud Engineer experienced in AWS, Azure, and DevOps practices, committed to designing scalable, reliable, and cost-effective cloud infrastructure solutions.",
    "data analyst": "An analytical Data Analyst proficient in SQL, Python, and data visualization tools, passionate about transforming raw data into actionable business insights and meaningful dashboards.",
    "database administrator": "A detail-oriented Database Administrator with expertise in SQL, database design, and performance tuning, dedicated to ensuring data integrity, security, and high availability.",
    "ui/ux designer": "A user-focused UI/UX Designer skilled in Figma and design systems, passionate about creating intuitive, accessible, and visually compelling digital experiences.",
    "embedded systems engineer": "A technically skilled Embedded Systems Engineer with experience in C/C++, microcontrollers, and IoT protocols, eager to develop efficient firmware and hardware solutions.",
    "network engineer": "A knowledgeable Network Engineer with expertise in routing, switching, and network security, committed to designing and maintaining robust and secure network infrastructure.",
    "backend developer": "A proficient Backend Developer experienced in REST APIs, databases, and server-side logic, focused on building secure, scalable, and high-performance backend systems.",
}

CAREER_KEY_SKILLS = {
    "data scientist":          ["Python", "Machine Learning", "SQL", "Statistics", "Pandas", "NumPy", "Data Visualization"],
    "ai/ml engineer":          ["Python", "TensorFlow", "Deep Learning", "NLP", "MLOps", "Scikit-learn", "PyTorch"],
    "software engineer":       ["Java", "Data Structures", "Algorithms", "OOP", "System Design", "Git", "Problem Solving"],
    "web developer":           ["HTML", "CSS", "JavaScript", "React", "Node.js", "REST APIs", "Responsive Design"],
    "mobile app developer":    ["Flutter", "Dart", "Android", "Firebase", "REST APIs", "UI Design", "Git"],
    "cybersecurity analyst":   ["Network Security", "Ethical Hacking", "Linux", "Python", "SIEM", "Penetration Testing"],
    "cloud engineer":          ["AWS", "Docker", "Kubernetes", "Terraform", "CI/CD", "Linux", "DevOps"],
    "data analyst":            ["SQL", "Python", "Excel", "Tableau", "Power BI", "Statistics", "Data Cleaning"],
    "database administrator":  ["SQL", "Oracle", "MySQL", "PostgreSQL", "Backup & Recovery", "Performance Tuning"],
    "ui/ux designer":          ["Figma", "Adobe XD", "User Research", "Prototyping", "Wireframing", "Design Systems"],
    "embedded systems engineer":["C", "C++", "Microcontrollers", "RTOS", "IoT", "Arduino", "Embedded Linux"],
    "network engineer":        ["Networking", "CCNA", "Routing", "Switching", "Firewall", "VPN", "Linux"],
    "backend developer":       ["Python", "REST APIs", "SQL", "Docker", "Authentication", "Node.js", "Microservices"],
}

@app.route("/resume", methods=["POST"])
def generate_resume():
    """
    POST /resume
    Body (JSON):
    {
        "name": "John Doe",
        "email": "john@email.com",
        "phone": "9876543210",
        "degree": "BTech",
        "stream": "CSE",
        "college": "ABC College of Engineering",
        "year": "2024",
        "marks": 82,
        "skills": ["Python", "ML", "SQL"],
        "career": "Data Scientist"
    }
    Returns resume data with objective and recommended skills.
    """
    try:
        data = request.get_json()

        required = ["name", "email", "phone", "degree", "stream",
                    "college", "year", "marks", "skills", "career"]
        for field in required:
            if field not in data:
                return jsonify({"error": f"Missing field: {field}"}), 400

        career_key = data["career"].lower().strip()

        # Get objective
        objective = CAREER_OBJECTIVES.get(
            career_key,
            f"A motivated {data['career']} professional seeking to apply technical skills and knowledge to contribute effectively to organizational goals."
        )

        # Merge user skills + recommended skills (no duplicates)
        user_skills = [s.strip() for s in data["skills"]]
        recommended = CAREER_KEY_SKILLS.get(career_key, [])
        all_skills = list(dict.fromkeys(user_skills + recommended))  # preserve order, remove dupes

        resume = {
            "personal": {
                "name"  : data["name"],
                "email" : data["email"],
                "phone" : data["phone"],
            },
            "education": {
                "degree" : data["degree"],
                "stream" : data["stream"],
                "college": data["college"],
                "year"   : data["year"],
                "marks"  : data["marks"],
            },
            "career"   : data["career"],
            "objective": objective,
            "skills"   : all_skills,
            "recommended_skills": recommended,
        }

        return jsonify({"status": "success", "resume": resume})

    except Exception as e:
        return jsonify({"error": str(e)}), 500
if __name__ == "__main__":
    print("\n🚀 Starting Career Guidance API...")
    print("   /health  → GET  — Check if API is running")
    print("   /predict → POST — Get career predictions")
    print("   /chat    → POST — Talk to chatbot")
    print("   /careers → GET  — List all careers\n")
    app.run(debug=True, host="0.0.0.0", port=5000)
