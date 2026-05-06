import numpy as np


class SimpleLabelEncoder:
    def __init__(self, classes):
        self.classes_ = [str(value) for value in classes]
        self._index = {value: idx for idx, value in enumerate(self.classes_)}

    def transform(self, values):
        encoded = []
        for value in values:
            if value not in self._index:
                raise ValueError(f"Unknown label: {value}")
            encoded.append(self._index[value])
        return np.array(encoded)

    def inverse_transform(self, values):
        return [self.classes_[int(value)] for value in values]


class SimpleMultiLabelBinarizer:
    def __init__(self, classes):
        self.classes_ = [str(value) for value in classes]
        self._index = {value: idx for idx, value in enumerate(self.classes_)}

    def transform(self, rows):
        matrix = np.zeros((len(rows), len(self.classes_)), dtype=int)
        for row_idx, labels in enumerate(rows):
            for label in labels:
                if label in self._index:
                    matrix[row_idx, self._index[label]] = 1
        return matrix


class SimilarityCareerModel:
    def __init__(self, training_rows, career_classes, feature_cols):
        self.training_rows = training_rows
        self.classes_ = np.arange(len(career_classes))
        self.career_classes = list(career_classes)
        self.feature_cols = list(feature_cols)

    def predict_proba(self, input_rows):
        probabilities = []
        for _, row in input_rows.iterrows():
            career_scores = np.zeros(len(self.career_classes), dtype=float)

            selected_skills = {
                column.replace("skill_", "", 1)
                for column in self.feature_cols
                if column.startswith("skill_") and float(row.get(column, 0)) > 0
            }

            for item in self.training_rows:
                score = 0.0
                score += 1.2 if int(row["degree_enc"]) == item["degree_enc"] else 0.0
                score += 1.4 if int(row["stream_enc"]) == item["stream_enc"] else 0.0
                score += 2.0 if int(row["interest_enc"]) == item["interest_enc"] else 0.0
                score += max(0.0, 1.0 - abs(float(row["marks_norm"]) - item["marks_norm"]) / 0.35)

                item_skills = item["skills"]
                if selected_skills and item_skills:
                    overlap = len(selected_skills & item_skills)
                    union = len(selected_skills | item_skills)
                    score += 4.0 * (overlap / union)

                career_scores[item["career_enc"]] = max(
                    career_scores[item["career_enc"]],
                    score,
                )

            if career_scores.sum() <= 0:
                career_scores += 1.0

            scaled_scores = np.exp((career_scores - career_scores.max()) * 0.55)
            probabilities.append(scaled_scores / scaled_scores.sum())

        return np.array(probabilities)
