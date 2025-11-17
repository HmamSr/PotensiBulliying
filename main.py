from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List
from datetime import datetime
import csv
import os

app = FastAPI(title="API Deteksi Bullying", version="1.4")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class Answer(BaseModel):
    question_id: str
    answer: int

class Submission(BaseModel):
    student_name: str
    student_id: str
    class_name: str
    answers: List[Answer]

# ===== KONFIGURASI =====
RASCH_MEASURES = {
    "q1": -0.45, "q2": -0.47, "q3": 0.08, "q4": -1.85,
    "q5": 1.08, "q6": -0.79, "q7": -0.10, "q8": 0.07,
    "q9": 1.71, "q10": -0.09, "q11": -0.01, "q12": -0.25,
    "q13": 0.07, "q14": 0.48, "q15": 0.21, "q16": 0.48,
    "q17": 0.10, "q18": -0.25,
}

min_logit = abs(min(RASCH_MEASURES.values()))
weights_raw = {q: (val + min_logit) for q, val in RASCH_MEASURES.items()}
total_weight = sum(weights_raw.values())
QUESTION_WEIGHTS = {q: w / total_weight for q, w in weights_raw.items()}

QUESTION_CATEGORY = {
    "q1": "Fisik", "q2": "Fisik", "q3": "Fisik",
    "q4": "Verbal", "q5": "Verbal", "q6": "Verbal",
    "q7": "Sosial", "q8": "Sosial", "q9": "Sosial",
    "q10": "Sosial", "q11": "Sosial", "q12": "Sosial",
    "q13": "Sosial", "q14": "Sosial", "q15": "Sosial",
    "q16": "Siber", "q17": "Siber", "q18": "Siber",
}

CSV_FILE = "responses.csv"

# ===== PASTIKAN HEADER SELALU ADA =====
def ensure_csv_header():
    write_header = False
    if not os.path.exists(CSV_FILE):
        write_header = True
    elif os.path.getsize(CSV_FILE) == 0:
        write_header = True

    if write_header:
        with open(CSV_FILE, mode="w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            writer.writerow([
                "datetime", "student_name", "student_id", "class_name",
                "score", "category",
                "Fisik", "Verbal", "Sosial", "Siber"
            ])

ensure_csv_header()

# ===== ENDPOINT SUBMIT =====
@app.post("/submit")
async def submit(data: Submission):
    category_scores = {}
    category_weights = {}

    for ans in data.answers:
        weight = QUESTION_WEIGHTS.get(ans.question_id, 0)
        cat = QUESTION_CATEGORY.get(ans.question_id, "Lainnya")
        normalized = (ans.answer - 1) / 3  # 0-1
        category_scores.setdefault(cat, 0)
        category_weights.setdefault(cat, 0)
        category_scores[cat] += normalized * weight
        category_weights[cat] += weight

    total_score = sum(category_scores.values())
    total_weight_sum = sum(category_weights.values())
    potensi_bullying = round((total_score / total_weight_sum) * 100, 2) if total_weight_sum > 0 else 0

    if potensi_bullying < 30:
        kategori_total = "Rendah"
    elif potensi_bullying < 60:
        kategori_total = "Sedang"
    else:
        kategori_total = "Tinggi"

    detail_kategori = {}
    for cat in ["Fisik", "Verbal", "Sosial", "Siber"]:
        nilai = (category_scores.get(cat, 0) / category_weights.get(cat, 1)) * 100 if category_weights.get(cat, 0) > 0 else 0
        if nilai < 30:
            tingkat = "Rendah"
        elif nilai < 60:
            tingkat = "Sedang"
        else:
            tingkat = "Tinggi"
        detail_kategori[cat] = {"skor": round(nilai, 2), "kategori": tingkat}

    # Simpan ke CSV
    ensure_csv_header()  # pastikan header sebelum append
    with open(CSV_FILE, mode="a", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow([
            datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            data.student_name,
            data.student_id,
            data.class_name,
            potensi_bullying,
            kategori_total,
            detail_kategori["Fisik"]["skor"],
            detail_kategori["Verbal"]["skor"],
            detail_kategori["Sosial"]["skor"],
            detail_kategori["Siber"]["skor"],
        ])

    return {
        "student_name": data.student_name,
        "score": potensi_bullying,
        "category": kategori_total,
        "details": detail_kategori
    }

# ===== ENDPOINT RESULTS =====
@app.get("/results")
async def get_results():
    ensure_csv_header()
    results = []
    with open(CSV_FILE, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            results.append({
                "datetime": row.get("datetime", ""),
                "student_name": row.get("student_name", ""),
                "student_id": row.get("student_id", ""),
                "class_name": row.get("class_name", ""),
                "score": float(row.get("score", 0)),
                "category": row.get("category", ""),
                "details": {
                    "Fisik": {"skor": float(row.get("Fisik", 0)), "kategori": ""},
                    "Verbal": {"skor": float(row.get("Verbal", 0)), "kategori": ""},
                    "Sosial": {"skor": float(row.get("Sosial", 0)), "kategori": ""},
                    "Siber": {"skor": float(row.get("Siber", 0)), "kategori": ""},
                }
            })
    return results

# ===== ENDPOINT DASHBOARD =====
@app.get("/dashboard")
async def get_dashboard():
    if not os.path.exists(CSV_FILE):
        return {"Rendah": 0, "Sedang": 0, "Tinggi": 0}

    rendah, sedang, tinggi = 0, 0, 0
    with open(CSV_FILE, newline='', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            kategori = row.get("category", "").strip()
            if kategori == "Rendah":
                rendah += 1
            elif kategori == "Sedang":
                sedang += 1
            elif kategori == "Tinggi":
                tinggi += 1
    return {"Rendah": rendah, "Sedang": sedang, "Tinggi": tinggi}


@app.get("/category_avg")
async def get_category_avg():
    """Hitung rata-rata skor per kategori Fisik, Verbal, Sosial, Siber"""
    if not os.path.exists(CSV_FILE):
        return {"Fisik": 0, "Verbal": 0, "Sosial": 0, "Siber": 0}

    total_scores = {"Fisik": 0, "Verbal": 0, "Sosial": 0, "Siber": 0}
    count = 0

    with open(CSV_FILE, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            count += 1
            for cat in ["Fisik", "Verbal", "Sosial", "Siber"]:
                total_scores[cat] += float(row.get(cat, 0))

    if count == 0:
        return {cat: 0 for cat in total_scores}

    avg_scores = {cat: round(total / count, 2) for cat, total in total_scores.items()}
    return avg_scores
