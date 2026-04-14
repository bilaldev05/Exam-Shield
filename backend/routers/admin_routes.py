from fastapi import APIRouter, Depends, HTTPException
from bson import ObjectId
from database import users_collection
from dependencies import require_admin

router = APIRouter()

# 🔥 GET ALL USERS (Admin only)
@router.get("/users")
def get_users():
    users = list(users_collection.find())

    clean_users = []

    for user in users:
        clean_users.append({
            "id": str(user["_id"]),   # ✅ FIXED
            "name": user.get("name"),
            "email": user.get("email"),
            "role": user.get("role")
        })

    return clean_users

# 🔥 CHANGE USER ROLE (MOST IMPORTANT)
@router.patch("/change-role/{user_id}")
def change_role(user_id: str, new_role: str):
    result = users_collection.update_one(
        {"_id": ObjectId(user_id)},
        {"$set": {"role": new_role}}
    )

    if result.matched_count == 0:
        raise HTTPException(404, "User not found")

    return {"message": "Role updated successfully"}