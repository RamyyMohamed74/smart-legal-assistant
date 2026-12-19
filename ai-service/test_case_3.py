import json
from pathlib import Path

from schemas import AIRequest
from gemini_service import generate_response


request = AIRequest(
    message="""
    أريد إعداد صحيفة دعوى تعويض عن ضرر مادي.

    قام السيد عمر خالد بإتلاف سيارة موكلي
    السيد يوسف أحمد نتيجة اصطدام سيارته بها.

    ترتب على الحادث تلفيات في سيارة موكلي،
    وبلغت تكلفة الإصلاح 30000 جنيه مصري.

    يوجد محضر شرطة عن الحادث وفاتورة إصلاح.

    يرغب موكلي في المطالبة بالتعويض
    عن الأضرار المادية التي لحقت به.
    """,
    confirmed=False
)

result = generate_response(request)

output = json.dumps(
    result.model_dump(),
    ensure_ascii=False,
    indent=4
)

Path("test_case_3_result.json").write_text(
    output,
    encoding="utf-8"
)

print("Case 3 response generated successfully.")
print("Status:", result.status)
print("Results saved to test_case_3_result.json")