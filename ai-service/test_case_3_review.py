import json
from pathlib import Path

from schemas import AIRequest, CaseDetails
from gemini_service import generate_response


previous_result = json.loads(
    Path("test_case_3_result.json").read_text(
        encoding="utf-8"
    )
)

previous_case = CaseDetails.model_validate(
    previous_result["case_details"]
)

request = AIRequest(
    message="""
    الاسم الكامل للمدعي: يوسف أحمد محمد حسن.
    المهنة: مهندس.
    العنوان: 10 شارع المثال، الدقي، الجيزة.

    الاسم الكامل للمدعى عليه: عمر خالد محمود علي.
    العنوان: 20 شارع الاختبار، العجوزة، الجيزة.

    اسم المحامي: خالد إبراهيم محمد.
    عنوان المكتب: 15 شارع الاختبار، الجيزة.

    المحكمة المحددة من المحامي:
    محكمة الجيزة الابتدائية.

    وقع الحادث بتاريخ 10/10/2026
    في شارع التحرير، الدقي، الجيزة.

    وفقاً لإفادة المدعي، اصطدمت سيارة المدعى عليه
    بسيارة المدعي، مما أدى إلى تلف المصد الخلفي
    والصندوق الخلفي للسيارة.

    بلغت تكلفة الإصلاح 30000 جنيه مصري.

    تم تحرير محضر رقم 5678 لسنة 2026
    إداري الدقي بتاريخ 10/10/2026.

    توجد فاتورة إصلاح مؤرخة 15/10/2026
    بقيمة 30000 جنيه مصري.

    لا توجد معلومات مؤكدة عن نتيجة التحقيقات
    أو صدور حكم جنائي.

    الطلبات الختامية:
    إلزام المدعى عليه بتعويض مادي قدره
    30000 جنيه مصري.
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

Path("test_case_3_review_result.json").write_text(
    output,
    encoding="utf-8"
)

print("Case 3 review generated successfully.")
print("Status:", result.status)
print("Results saved to test_case_3_review_result.json")