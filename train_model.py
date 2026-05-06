"""
AI-Based Career Guidance System
ML Training Script — Week 2
"""

import pandas as pd
import numpy as np
import pickle
import matplotlib.pyplot as plt
import seaborn as sns

from sklearn.ensemble import RandomForestClassifier
from sklearn.neighbors import KNeighborsClassifier
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder, MultiLabelBinarizer
from sklearn.metrics import (
    accuracy_score, confusion_matrix,
    classification_report
)

# ─────────────────────────────────────────────
# STEP 1 — LOAD DATASET
# ─────────────────────────────────────────────
print("=" * 55)
print("   AI Career Guidance System — ML Training")
print("=" * 55)

df = pd.read_csv("career_dataset.csv")
print(f"\n✅ Dataset loaded: {df.shape[0]} rows, {df.shape[1]} columns")
print(f"\n📋 Sample Data:\n{df.head(3)}")
print(f"\n🎯 Career Labels:\n{df['career'].value_counts()}\n")

# ─────────────────────────────────────────────
# STEP 2 — PREPROCESSING
# ─────────────────────────────────────────────
print("─" * 55)
print("STEP 2: Preprocessing")
print("─" * 55)

# 2a. Encode 'degree' and 'stream' with LabelEncoder
le_degree = LabelEncoder()
le_stream = LabelEncoder()
le_interest = LabelEncoder()
le_career = LabelEncoder()

df['degree_enc']   = le_degree.fit_transform(df['degree'])
df['stream_enc']   = le_stream.fit_transform(df['stream'])
df['interest_enc'] = le_interest.fit_transform(df['interest'])
df['career_enc']   = le_career.fit_transform(df['career'])

print(f"✅ Degree classes   : {list(le_degree.classes_)}")
print(f"✅ Stream classes   : {list(le_stream.classes_)}")
print(f"✅ Interest classes : {list(le_interest.classes_)}")
print(f"✅ Career classes   : {list(le_career.classes_)}")

# 2b. Multi-hot encode 'skills' column
df['skills_list'] = df['skills'].apply(
    lambda x: [s.strip() for s in x.split(',')]
)
mlb = MultiLabelBinarizer()
skills_encoded = pd.DataFrame(
    mlb.fit_transform(df['skills_list']),
    columns=[f"skill_{s}" for s in mlb.classes_]
)
print(f"\n✅ Skills encoded   : {len(mlb.classes_)} unique skills")

# 2c. Normalize marks (0–1)
df['marks_norm'] = df['marks'] / 100.0
print(f"✅ Marks normalized : min={df['marks_norm'].min():.2f}, max={df['marks_norm'].max():.2f}")

# 2d. Build feature matrix
base_features = df[['degree_enc', 'stream_enc', 'interest_enc', 'marks_norm']].reset_index(drop=True)
X = pd.concat([base_features, skills_encoded], axis=1)
y = df['career_enc']

print(f"\n✅ Feature matrix shape : {X.shape}")
print(f"✅ Target shape         : {y.shape}")

# ─────────────────────────────────────────────
# STEP 3 — TRAIN / TEST SPLIT
# ─────────────────────────────────────────────
print("\n" + "─" * 55)
print("STEP 3: Train/Test Split (80/20)")
print("─" * 55)

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)
print(f"✅ Training samples : {len(X_train)}")
print(f"✅ Testing samples  : {len(X_test)}")

# ─────────────────────────────────────────────
# STEP 4 — MODEL TRAINING
# ─────────────────────────────────────────────
print("\n" + "─" * 55)
print("STEP 4: Model Training")
print("─" * 55)

# 4a. Random Forest (Primary Model)
print("\n🌲 Training Random Forest...")
rf_model = RandomForestClassifier(
    n_estimators=100,
    max_depth=None,
    random_state=42,
    n_jobs=-1
)
rf_model.fit(X_train, y_train)
rf_pred  = rf_model.predict(X_test)
rf_acc   = accuracy_score(y_test, rf_pred)
print(f"   ✅ Random Forest Accuracy: {rf_acc * 100:.2f}%")

# 4b. KNN (Comparison Model)
print("\n🔵 Training KNN (k=5)...")
knn_model = KNeighborsClassifier(n_neighbors=5)
knn_model.fit(X_train, y_train)
knn_pred = knn_model.predict(X_test)
knn_acc  = accuracy_score(y_test, knn_pred)
print(f"   ✅ KNN Accuracy          : {knn_acc * 100:.2f}%")

# ─────────────────────────────────────────────
# STEP 5 — EVALUATION
# ─────────────────────────────────────────────
print("\n" + "─" * 55)
print("STEP 5: Evaluation")
print("─" * 55)

print("\n📊 Random Forest — Classification Report:")
print(classification_report(
    y_test, rf_pred,
    target_names=le_career.classes_
))

print("\n📊 KNN — Classification Report:")
print(classification_report(
    y_test, knn_pred,
    target_names=le_career.classes_
))

# Model comparison
print("\n🏆 Model Comparison:")
print(f"   Random Forest : {rf_acc * 100:.2f}%")
print(f"   KNN           : {knn_acc * 100:.2f}%")
best_model = rf_model if rf_acc >= knn_acc else knn_model
best_name  = "Random Forest" if rf_acc >= knn_acc else "KNN"
print(f"\n   ✅ Best Model: {best_name}")

# ─────────────────────────────────────────────
# STEP 6 — CONFUSION MATRIX PLOT
# ─────────────────────────────────────────────
print("\n" + "─" * 55)
print("STEP 6: Saving Confusion Matrix Plot")
print("─" * 55)

fig, axes = plt.subplots(1, 2, figsize=(18, 7))

for ax, pred, title in [
    (axes[0], rf_pred,  "Random Forest"),
    (axes[1], knn_pred, "KNN (k=5)")
]:
    cm = confusion_matrix(y_test, pred)
    sns.heatmap(
        cm,
        annot=True, fmt='d', cmap='Blues',
        xticklabels=le_career.classes_,
        yticklabels=le_career.classes_,
        ax=ax, linewidths=0.5
    )
    ax.set_title(f"{title}\nAccuracy: {accuracy_score(y_test, pred)*100:.1f}%",
                 fontsize=13, fontweight='bold')
    ax.set_xlabel("Predicted Label", fontsize=11)
    ax.set_ylabel("True Label", fontsize=11)
    ax.tick_params(axis='x', rotation=45)
    ax.tick_params(axis='y', rotation=0)

plt.suptitle("AI Career Guidance System — Model Evaluation",
             fontsize=15, fontweight='bold', y=1.01)
plt.tight_layout()
plt.savefig("confusion_matrix.png", dpi=150, bbox_inches='tight')
print("✅ Saved: confusion_matrix.png")
plt.close()

# ─────────────────────────────────────────────
# STEP 7 — FEATURE IMPORTANCE PLOT
# ─────────────────────────────────────────────
importances = rf_model.feature_importances_
feat_names  = X.columns.tolist()
feat_df = pd.DataFrame({'feature': feat_names, 'importance': importances})
feat_df = feat_df.sort_values('importance', ascending=False).head(15)

plt.figure(figsize=(10, 6))
sns.barplot(data=feat_df, x='importance', y='feature', palette='viridis')
plt.title("Top 15 Feature Importances — Random Forest", fontsize=13, fontweight='bold')
plt.xlabel("Importance Score")
plt.ylabel("Feature")
plt.tight_layout()
plt.savefig("feature_importance.png", dpi=150, bbox_inches='tight')
print("✅ Saved: feature_importance.png")
plt.close()

# ─────────────────────────────────────────────
# STEP 8 — SAVE MODEL + ENCODERS
# ─────────────────────────────────────────────
print("\n" + "─" * 55)
print("STEP 8: Saving Model & Encoders")
print("─" * 55)

with open("career_model.pkl", "wb") as f:
    pickle.dump(best_model, f)

with open("encoders.pkl", "wb") as f:
    pickle.dump({
        "le_degree"   : le_degree,
        "le_stream"   : le_stream,
        "le_interest" : le_interest,
        "le_career"   : le_career,
        "mlb_skills"  : mlb,
        "feature_cols": list(X.columns)
    }, f)

print("✅ Saved: career_model.pkl")
print("✅ Saved: encoders.pkl")

# ─────────────────────────────────────────────
# STEP 9 — PREDICTION DEMO (TOP-3 CAREERS)
# ─────────────────────────────────────────────
print("\n" + "─" * 55)
print("STEP 9: Prediction Demo")
print("─" * 55)

def predict_top3(degree, stream, skills_list, interest, marks):
    """
    Predict top-3 career options with match percentages.
    Use this function in Flask API.
    """
    # Encode inputs
    try:
        deg_enc = le_degree.transform([degree])[0]
    except ValueError:
        deg_enc = 0

    try:
        str_enc = le_stream.transform([stream])[0]
    except ValueError:
        str_enc = 0

    try:
        int_enc = le_interest.transform([interest])[0]
    except ValueError:
        int_enc = 0

    marks_norm = marks / 100.0

    # Encode skills
    skills_vec = pd.DataFrame(
        mlb.transform([skills_list]),
        columns=[f"skill_{s}" for s in mlb.classes_]
    )

    # Build input row
    base = pd.DataFrame([[deg_enc, str_enc, int_enc, marks_norm]],
                        columns=['degree_enc', 'stream_enc', 'interest_enc', 'marks_norm'])
    input_row = pd.concat([base, skills_vec], axis=1)

    # Reindex to match training features
    input_row = input_row.reindex(columns=X.columns, fill_value=0)

    # Get probabilities
    probs = best_model.predict_proba(input_row)[0]
    top3_idx = np.argsort(probs)[::-1][:3]

    results = []
    for idx in top3_idx:
        career_name = le_career.inverse_transform([idx])[0]
        confidence  = round(probs[idx] * 100, 2)
        results.append({"career": career_name, "match_percent": confidence})
    return results


# Test with a sample user
sample = {
    "degree"  : "BTech",
    "stream"  : "CSE",
    "skills"  : ["Python", "ML", "SQL"],
    "interest": "Analytics",
    "marks"   : 82
}

print(f"\n📥 Sample Input : {sample}")
top3 = predict_top3(
    sample["degree"], sample["stream"],
    sample["skills"], sample["interest"], sample["marks"]
)
print("\n🎯 Top-3 Career Predictions:")
for i, r in enumerate(top3, 1):
    print(f"   {i}. {r['career']:<30} → {r['match_percent']}% match")

print("\n" + "=" * 55)
print("   ✅ ML Training Complete!")
print(f"   Best Model : {best_name} ({max(rf_acc, knn_acc)*100:.2f}%)")
print("   Files saved: career_model.pkl, encoders.pkl")
print("   Plots saved: confusion_matrix.png, feature_importance.png")
print("=" * 55)
