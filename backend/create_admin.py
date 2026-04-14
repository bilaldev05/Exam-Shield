from database import users_collection
from auth import hash_password

admin = {
    "name": "Bilal",
    "email": "imbilal.ish@gmail.com",
    "password": hash_password("admin123"),
    "role": "admin"
}

users_collection.insert_one(admin)

print("Admin created successfully")