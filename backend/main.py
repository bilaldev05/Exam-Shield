from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from fastapi.responses import JSONResponse
from slowapi.errors import RateLimitExceeded
from slowapi.middleware import SlowAPIMiddleware
from rate_limiter import limiter

from routers import auth_routes, exam_routes, admin_routes

app = FastAPI(title="ExamShield API Gateway")

# ---------------- CORS CONFIG ----------------
origins = [
    "*",  # Allow all (for development)
    # For production, replace with:
    # "http://localhost:3000",
    # "http://127.0.0.1:5500",
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],  # GET, POST, PUT, DELETE etc
    allow_headers=["*"],  # Authorization, Content-Type
)

# ---------------- RATE LIMIT ----------------
app.state.limiter = limiter
@app.exception_handler(RateLimitExceeded)
def rate_limit_handler(request, exc):
    return JSONResponse(
        status_code=429,
        content={"message": "Too many requests, slow down 🚫"},
    )
app.add_middleware(SlowAPIMiddleware)

# ---------------- ROUTES ----------------
app.include_router(auth_routes.router, prefix="/auth")
app.include_router(exam_routes.router, prefix="/exam")
app.include_router(admin_routes.router, prefix="/admin")

@app.get("/")
def root():
    return {"message": "ExamShield API Running"}


# python -m uvicorn main:app --reload