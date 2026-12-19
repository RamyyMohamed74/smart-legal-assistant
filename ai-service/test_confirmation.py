import json
from pathlib import Path

from schemas import AIRequest, CaseDetails
from gemini_service import generate_response


# Load the reviewed case information
previous_result = json.loads(
    Path("test_review_result.json").read_text(
        encoding="utf-8"
    )
)

# Ensure the case is ready for confirmation
if previous_result["status"] != "ready_for_review":
    raise ValueError("Case is not ready for confirmation.")

reviewed_case = CaseDetails.model_validate(
    previous_result["case_details"]
)


# Confirm the reviewed information
request = AIRequest(
    message="""
    أؤكد صحة جميع البيانات المعروضة للمراجعة.
    لا أرغب في إضافة أي بيانات اختيارية.
    اترك الحقول الاختيارية غير المتوفرة فارغة.
    لا تعتبر البيانات الاختيارية معلومات أساسية ناقصة.
    لا تعدل بيانات القضية التي تم تأكيدها.
    قم الآن بإعداد مسودة صحيفة الدعوى
    وفقاً للبيانات المؤكدة فقط.
    """,
    case_details=reviewed_case,
    confirmed=True
)


# Generate the final draft
result = generate_response(request)


# Save the complete response
output = json.dumps(
    result.model_dump(),
    ensure_ascii=False,
    indent=4
)

Path("test_confirmation_result.json").write_text(
    output,
    encoding="utf-8"
)


# Save the legal draft separately
if result.status == "draft_generated" and result.draft:
    Path("statement_of_claim.txt").write_text(
        result.draft,
        encoding="utf-8"
    )

    print("Statement of Claim generated successfully.")
    print("Draft saved to statement_of_claim.txt")

else:
    print("Draft was not generated.")


print("Status:", result.status)
print("Results saved to test_confirmation_result.json")