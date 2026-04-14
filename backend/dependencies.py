from fastapi import Depends, HTTPException, Request
from auth import decode_token


def get_current_user(request: Request):
    authorization = request.headers.get("Authorization")

    if not authorization:
        raise HTTPException(status_code=401, detail="Missing Authorization header")

    parts = authorization.split(" ")

    if len(parts) != 2:
        raise HTTPException(status_code=401, detail="Invalid Authorization format")

    scheme, token = parts

    if scheme.lower() != "bearer":
        raise HTTPException(status_code=401, detail="Invalid auth scheme")

    if not token or token.count(".") != 2:
        raise HTTPException(status_code=401, detail="Invalid token format")

    try:
        user = decode_token(token)
        return user
    except Exception as e:
        raise HTTPException(status_code=401, detail=f"Invalid token: {str(e)}")


# ROLE CHECK
def require_role(role: str):
    def role_checker(user=Depends(get_current_user)):
        if user.get("role") != role:
            raise HTTPException(status_code=403, detail=f"Only {role} allowed")
        return user

    return role_checker


def require_admin(user=Depends(get_current_user)):
    if user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Admin only")
    return user