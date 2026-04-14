from typing import List, Union

from bson import ObjectId
from fastapi import APIRouter, Depends, Request
from pydantic import BaseModel
from database import exams_collection, submissions_collection
from schemas import ExamCreate, AnswerSubmit
from dependencies import require_role, get_current_user
from rate_limiter import limiter

router = APIRouter()

# Teacher creates exam
@router.post("/create-exam")
@limiter.limit("1/minute")
def create_exam(
    request: Request,
    exam: dict,
    user=Depends(require_role("teacher"))
):
    exam_data = {
        "title": exam["title"],
        "duration": exam["duration"],
        "questions": list(exam["questions"]),  # FIX: isolate list
        "created_by": str(user["id"])
    }

    exams_collection.insert_one(exam_data)

    return {
        "message": "Exam created",
        "success": True
    }

@router.get("/get-exam/{exam_id}")
@limiter.limit("10/minute")
def get_exam(
    request: Request,
    exam_id: str,
    user=Depends(require_role("student"))
):
    try:
        exam = exams_collection.find_one({"_id": ObjectId(exam_id)})
    except:
        return {"error": "Invalid exam id"}

    if not exam:
        return {"error": "Exam not found"}

    exam["_id"] = str(exam["_id"])

    return {
        "id": exam["_id"],
        "title": exam["title"],
        "duration": exam["duration"],
        "questions": exam["questions"]
    }




# Submit answers

class AnswerSubmit(BaseModel):
    exam_id: str
    answers: List[Union[int, str, None]]

@router.post("/submit")
@limiter.limit("10/minute")
def submit_exam(
    request: Request,   # ✅ REQUIRED
    data: AnswerSubmit,
    user=Depends(require_role("student"))
):
    submissions_collection.insert_one({
        "user_id": user["id"],
        "exam_id": data.exam_id,
        "answers": data.answers
    })
    return {"message": "Submitted"}

@router.get("/list")
def get_exams():
    exams = list(exams_collection.find())

    for e in exams:
        e["_id"] = str(e["_id"])

    return exams