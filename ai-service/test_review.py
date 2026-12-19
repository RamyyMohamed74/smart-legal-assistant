import json
from pathlib import Path

from schemas import AIRequest, CaseDetails
from gemini_service import generate_response


# Load the previous AI response
previous_result = json.loads(
    Path("test_result.json").read_text(encoding="utf-8")
)

previous_case = CaseDetails.model_validate(
    previous_result["case_details"]
)


# Provide the missing case information
request = AIRequest(
    message="""
    الاسم الكامل للمدعي: أحمد محمد حسن علي.
    المهنة: مهندس.
    العنوان: 10 شارع المثال، الجيزة.

    الاسم الكامل للمدعى عليه: محمود علي حسن إبراهيم.
    عنوانه: الشقة محل النزاع.

    المحامي: خالد إبراهيم محمد.
    عنوان المكتب: 15 شارع الاختبار، الجيزة.

    العقار: شقة رقم 5، الدور الثاني،
    عقار رقم 20 شارع المثال، قسم الدقي، الجيزة.
    المساحة: 120 متر مربع.

    سند الملكية: عقد بيع مسجل بتاريخ 10/3/2023.

    اكتشف المدعي شغل المدعى عليه للشقة
    بتاريخ 15/9/2026 بعد عودته من السفر.

    لا توجد علاقة تعاقدية سابقة بين الطرفين
    وفقاً لما ذكره المدعي.

    طلب المدعي من المدعى عليه إخلاء الشقة
    شفهياً ولكنه رفض.

    تم تحرير محضر رقم 1234 لسنة 2026
    إداري الدقي بتاريخ 20/9/2026.

    المستندات المتاحة:
    عقد البيع المسجل وصورة محضر الشرطة.

    المحكمة التي حددها المحامي:
    محكمة الجيزة الابتدائية.

    الطلبات:
    طرد المدعى عليه وتسليم الشقة خالية
    من الأشخاص والمنقولات، وإلزامه بالمصروفات
    ومقابل أتعاب المحاماة.

    لا توجد طلبات إضافية.
    اترك البيانات الاختيارية غير المتوفرة فارغة.

    اعرض البيانات للمراجعة فقط ولا تولد المسودة.
    """,
    case_details=previous_case,
    confirmed=False
)


# Generate the AI response
result = generate_response(request)


# Save the result
output = json.dumps(
    result.model_dump(),
    ensure_ascii=False,
    indent=4
)

Path("test_review_result.json").write_text(
    output,
    encoding="utf-8"
)

print("Review response generated successfully.")
print("Status:", result.status)
print("Results saved to test_review_result.json")