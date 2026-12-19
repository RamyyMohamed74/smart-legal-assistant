from fastapi import FastAPI, HTTPException
from google.genai import errors

from schemas import AIRequest, AIResponse
from gemini_service import generate_response

app = FastAPI(
    title="Smart Legal Assistant AI Service",
    description="AI-powered Arabic Statement of Claim Generation",
    version="0.1.0"
)


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "AI Service"
    }


@app.post("/api/ai/claims", response_model=AIResponse)
def generate_claim(request: AIRequest):
    try:
        return generate_response(request)

    except errors.APIError as exc:
        if exc.code == 429:
            raise HTTPException(
                status_code=429,
                detail="AI provider rate limit exceeded."
            )

        if exc.code == 503:
            raise HTTPException(
                status_code=503,
                detail="AI model temporarily unavailable."
            )

        raise HTTPException(
            status_code=502,
            detail="AI provider request failed."
        )

    except ValueError:
        raise HTTPException(
            status_code=502,
            detail="AI response validation failed."
        )

    except Exception:
        raise HTTPException(
            status_code=500,
            detail="Internal AI service error."
        )