import os
import re
from pathlib import Path

from dotenv import load_dotenv
from google import genai
from google.genai import types

from schemas import AIRequest, AIResponse


# Load environment variables
BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR / ".env")

API_KEY = os.getenv("GEMINI_API_KEY")
MODEL_NAME = os.getenv("GEMINI_MODEL")

if not API_KEY:
    raise ValueError("GEMINI_API_KEY is missing.")

if not MODEL_NAME:
    raise ValueError("GEMINI_MODEL is missing.")


# Initialize Gemini client
client = genai.Client(api_key=API_KEY)


# Load system prompt
SYSTEM_PROMPT = (
    BASE_DIR / "prompt.txt"
).read_text(encoding="utf-8")


# Validate AI workflow
def validate_response(
    request: AIRequest,
    result: AIResponse
) -> None:

    # Limit follow-up questions
    if len(result.follow_up_questions) > 5:
        raise ValueError(
            "Too many follow-up questions."
        )

    # Prevent draft generation without confirmation
    if not request.confirmed and (
        result.status == "draft_generated"
        or result.draft is not None
    ):
        raise ValueError(
            "Draft generation requires lawyer confirmation."
        )

    # Validate information collection stage
    if result.status == "needs_information":

        if not result.missing_information:
            raise ValueError(
                "Missing information must be specified."
            )

    # Validate review stage
    if result.status == "ready_for_review":

        if result.missing_information:
            raise ValueError(
                "Required information is still missing."
            )

    # Prevent drafts in other stages
    if result.status != "draft_generated":

        if result.draft is not None:
            raise ValueError(
                "Draft is not allowed in this stage."
            )

    # Validate draft generation stage
    if result.status == "draft_generated":

        if result.missing_information:
            raise ValueError(
                "Cannot generate draft with missing information."
            )

        if result.follow_up_questions:
            raise ValueError(
                "Draft generation must not contain follow-up questions."
            )

        if not result.draft or not result.draft.strip():
            raise ValueError(
                "Generated draft is empty."
            )

        if result.case_details != request.case_details:
            raise ValueError(
                "Confirmed case details were modified."
            )

def format_draft(draft: str) -> str:
    draft = re.sub(r"\s*(?:---|\||—)\s*", "\n\n", draft)

    draft = re.sub(
        r"\s+([0-9]+[.-]\s*)",
        r"\n\1",
        draft
    )

    draft = re.sub(r"\n{3,}", "\n\n", draft)

    return draft.strip()
# Main generation function
def generate_response(
    request: AIRequest
    ) -> AIResponse:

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

    if not response.text:
        raise ValueError(
            "Empty response from Gemini."
        )

    result = AIResponse.model_validate_json(
        response.text
    )

    validate_response(request, result)

    if result.draft:
        result.draft = format_draft(result.draft)

    return result