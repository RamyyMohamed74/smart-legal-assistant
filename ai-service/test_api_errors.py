from unittest.mock import patch
from fastapi.testclient import TestClient
from google.genai import errors
from main import app

client = TestClient(app)

payload = {
    "message": "Test request",
    "case_details": {},
    "confirmed": False
}

test_cases = [
    (429, 429),
    (503, 503),
    (400, 502)
]

for provider_code, expected_code in test_cases:

    error = errors.APIError(
        provider_code,
        {"error": {"message": "Simulated provider error"}}
    )

    with patch("main.generate_response", side_effect=error):
        response = client.post("/api/ai/claims", json=payload)

        assert response.status_code == expected_code

        print(f"Provider error {provider_code}: PASSED")


with patch(
    "main.generate_response",
    side_effect=ValueError("Invalid AI response")
):
    response = client.post("/api/ai/claims", json=payload)
    assert response.status_code == 502
    print("Response validation error: PASSED")


with patch(
    "main.generate_response",
    side_effect=RuntimeError("Unexpected error")
):
    response = client.post("/api/ai/claims", json=payload)
    assert response.status_code == 500
    print("Internal service error: PASSED")


print("All error handling tests passed.")