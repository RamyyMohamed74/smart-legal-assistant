import json
from pathlib import Path

from schemas import AIRequest, CaseDetails
from gemini_service import generate_response


previous_result = json.loads(
    Path("test_case_2_result.json").read_text(
        encoding="utf-8"
    )
)

previous_case = CaseDetails.model_validate(
    previous_result["case_details"]
)

request = AIRequest(
    message="""
    الاسم الكامل للمدعي: محمد عادل إبراهيم حسن.
    المهنة: محاسب.
    العنوان: 12 شارع المثال، الدقي، الجيزة.

    الاسم الكامل للمدعى عليه: كريم حسن محمود علي.
    العنوان: 25 شارع الاختبار، العجوزة، الجيزة.

    اسم المحامي: خالد إبراهيم محمد.
    عنوان المكتب: 15 شارع الاختبار، الجيزة.

    تم إقراض المبلغ وتحرير الإيصال بتاريخ 1/2/2026.
    مبلغ القرض 50000 جنيه مصري.
    موعد السداد المتفق عليه هو 1/8/2026.
    لم يسدد المدعى عليه أي جزء من المبلغ.

    طالب المدعي المدعى عليه بالسداد شفهياً،
    ولكن المدعى عليه لم يقم بالسداد.

    المستند المتاح هو أصل الإيصال الموقع
    من المدعى عليه.

    المحكمة المحددة من المحامي:
    محكمة الجيزة الابتدائية.

    الطلبات:
    إلزام المدعى عليه بسداد مبلغ 50000 جنيه مصري.
    إلزامه بالمصروفات ومقابل أتعاب المحاماة.

    لا توجد طلبات إضافية أو أسانيد قانونية محددة.
    اترك البيانات الاختيارية غير المتوفرة فارغة.
    اعرض البيانات للمراجعة دون توليد المسودة.
    """,
    case_details=previous_case,
    confirmed=False
)

result = generate_response(request)

output = json.dumps(
    result.model_dump(),
    ensure_ascii=False,
    indent=4
)

Path("test_case_2_review_result.json").write_text(
    output,
    encoding="utf-8"
)

print("Case 2 review generated successfully.")
print("Status:", result.status)
print("Results saved to test_case_2_review_result.json")
