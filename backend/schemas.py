from pydantic import BaseModel
from typing import List

class UserCreate(BaseModel):
    name: str
    email: str
    password: str

    
class LoginSchema(BaseModel):
    email: str
    password: str

class ExamCreate(BaseModel):
    title: str
    duration: int
    questions: List[dict]

class AnswerSubmit(BaseModel):
    exam_id: str
    answers: List[int]