import json
from pathlib import Path

from schemas import AIRequest
from gemini_service import generate_response


request = AIRequest(
    message="""
    أريد إعداد صحيفة دعوى مطالبة بمبلغ مالي.
    قام موكلي محمد عادل بإقراض السيد كريم حسن
    مبلغ 50000 جنيه مصري بموجب إيصال مكتوب،
    ولم يقم المدعى عليه برد المبلغ في الموعد المتفق عليه.
    """,
    confirmed=False
)

result = generate_response(request)

output = json.dumps(
    result.model_dump(),
    ensure_ascii=False,
    indent=4
)

Path("test_case_2_result.json").write_text(
    output,
    encoding="utf-8"
)

print("Case 2 response generated successfully.")
print("Status:", result.status)
print("Results saved to test_case_2_result.json")