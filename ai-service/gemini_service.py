import os
from pathlib import Path

from dotenv import load_dotenv
from google import genai
from google.genai import types

from schemas import AIRequest, AIResponse


# 1. Load configuration
BASE_DIR = Path(__file__).resolve().parent

load_dotenv(BASE_DIR / ".env")

client = genai.Client(
    api_key=os.environ["GEMINI_API_KEY"]
)

MODEL_NAME = os.environ["GEMINI_MODEL"]


# 2. Load the legal prompt
SYSTEM_PROMPT = (BASE_DIR / "prompt.txt").read_text(
    encoding="utf-8"
)


# 3. Generate AI response
def generate_response(request: AIRequest) -> AIResponse:

    input_data = request.model_dump_json()

    response = client.models.generate_content(
        model=MODEL_NAME,
        contents=input_data,
        config=types.GenerateContentConfig(
            system_instruction=SYSTEM_PROMPT,
            response_mime_type="application/json",
            response_schema=AIResponse
        )
    )

    # 4. Validate the AI response
    if not response.text:
        raise ValueError("Empty response from Gemini")

    result = AIResponse.model_validate_json(response.text)

    # 5. Prevent generation without confirmation
    if not request.confirmed and (
        result.status == "draft_generated"
        or result.draft is not None
    ):
        raise ValueError(
            "Draft generation requires lawyer confirmation"
        )

    # 6. Validate draft consistency
    if result.status == "draft_generated":

        if result.missing_information:
            raise ValueError(
                "Cannot generate a draft with missing information"
            )

        if not result.draft or not result.draft.strip():
            raise ValueError("Generated draft is empty")

        if result.case_details != request.case_details:
            raise ValueError(
                "Confirmed case details were modified"
            )

    return result