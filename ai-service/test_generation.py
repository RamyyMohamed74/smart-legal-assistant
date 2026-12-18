import json
from pathlib import Path

from schemas import AIRequest
from gemini_service import generate_response


request = AIRequest(
    message=(
        "أريد إعداد صحيفة دعوى طرد للغصب. "
        "يمتلك موكلي أحمد محمد شقة في الجيزة، "
        "ويشغلها محمود علي دون سند قانوني."
    ),
    confirmed=False
)

result = generate_response(request)

output = json.dumps(
    result.model_dump(),
    ensure_ascii=False,
    indent=4
)

print("AI response generated successfully.")

Path("test_result.json").write_text(
    output,
    encoding="utf-8"
)
print("Results saved to test_result.json")