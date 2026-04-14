from fastapi import APIRouter, HTTPException
from database import users_collection
from schemas import UserCreate, LoginSchema
from auth import hash_password, verify_password, create_token

router = APIRouter()

@router.post("/register")
def register(user: UserCreate):
    existing_user = users_collection.find_one({"email": user.email})

    if existing_user:
        raise HTTPException(400, "User already exists")

    new_user = {
        "name": user.name,
        "email": user.email,
        "password": hash_password(user.password),

        # ✅ IMPORTANT: force default role
        "role": "student"
    }

    users_collection.insert_one(new_user)

    return {"message": "User registered successfully"}

@router.post("/login")
def login(data: LoginSchema):
    user = users_collection.find_one({"email": data.email})

    if not user:
        raise HTTPException(401, "User not found")

    if not verify_password(data.password, user["password"]):
        raise HTTPException(401, "Invalid credentials")

    token = create_token({
        "id": str(user["_id"]),
        "role": user["role"]
    })

    return {
        "token": token,
        "role": user["role"]
    }