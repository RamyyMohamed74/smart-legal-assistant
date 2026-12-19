import json
from pathlib import Path

from schemas import AIRequest, CaseDetails
from gemini_service import generate_response


previous_result = json.loads(
    Path("test_case_2_review_result.json").read_text(
        encoding="utf-8"
    )
)

if previous_result["status"] != "ready_for_review":
    raise ValueError("Case is not ready for confirmation.")

reviewed_case = CaseDetails.model_validate(
    previous_result["case_details"]
)

request = AIRequest(
    message="""
    أؤكد صحة جميع البيانات المعروضة للمراجعة.
    لا أرغب في إضافة أي بيانات اختيارية.
    اترك الحقول غير المتوفرة فارغة.
    لا تعدل البيانات المؤكدة.
    قم بإعداد مسودة صحيفة الدعوى وفقاً
    للبيانات والطلبات المؤكدة فقط.
    """,
    case_details=reviewed_case,
    confirmed=True
)

result = generate_response(request)

output = json.dumps(
    result.model_dump(),
    ensure_ascii=False,
    indent=4
)

Path("test_case_2_confirmation_result.json").write_text(
    output,
    encoding="utf-8"
)

if result.status == "draft_generated" and result.draft:

    Path("statement_of_claim_case_2.txt").write_text(
        result.draft,
        encoding="utf-8"
    )

    print("Case 2 draft generated successfully.")
    print("Draft saved to statement_of_claim_case_2.txt")

else:
    print("Draft was not generated.")

print("Status:", result.status)