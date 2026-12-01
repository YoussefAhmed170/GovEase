import 'package:gov_ease/features/services/models/service_model.dart';

final List<ServiceModel> services = [
  // الأحوال المدنية
  ServiceModel(
    name: 'استخراج شهادة ميلاد',
    category: 'الأحوال المدنية',
    description: 'استخراج نسخة مصدّقة من شهادة الميلاد.',
    bookingMethod: 'تذكرة',
    processingDuration: 'في نفس اليوم',
    fee: 5.0,
    requiredDocuments: ['بطاقة الرقم القومي', 'نموذج طلب شهادة ميلاد'],
    eligibilityConditions: ['صاحب الشأن أو أقارب الدرجة الأولى'],
    steps: ['تقديم الطلب', 'سداد الرسوم', 'استلام الشهادة'],
    iconPath: "assets/services_images/Baby Icon.png",
  ),
  ServiceModel(
    name: 'توثيق عقد زواج',
    category: 'الأحوال المدنية',
    description: 'توثيق عقد الزواج وتسجيله في السجل المدني.',
    bookingMethod: 'موعد',
    processingDuration: 'في نفس اليوم',
    fee: 20.0,
    requiredDocuments: ['أصل عقد الزواج', 'بطاقات الرقم القومي للطرفين'],
    eligibilityConditions: ['حضور الزوجين أو من ينوب عنهما قانوناً'],
    steps: ['حجز موعد', 'مراجعة المستندات', 'التوثيق واستلام العقد'],
    iconPath: "assets/services_images/Heart Handshake Icon.png",
  ),

  // وثائق الهوية
  ServiceModel(
    name: 'تجديد البطاقة الشخصية',
    category: 'وثائق الهوية',
    description: 'تجديد بطاقة الهوية المنتهية أو التي تقترب من تاريخ الانتهاء',
    bookingMethod: 'تذكرة • موعد',
    processingDuration: '3 أيام عمل',
    fee: 15.0,
    requiredDocuments: ['البطاقة الشخصية القديمة', 'صورة شخصية حديثة'],
    eligibilityConditions: ['انقضاء مدة الصلاحية أو اقتراب انتهائها'],
    steps: ['تقديم الطلب', 'التقاط البصمة والصورة', 'استلام البطاقة'],
    iconPath: "assets/services_images/Id Card Icon.png",
  ),
  ServiceModel(
    name: 'إصدار جواز سفر',
    category: 'وثائق الهوية',
    description: 'إصدار جواز سفر جديد أو بدل جواز منتهي الصلاحية.',
    bookingMethod: 'تذكرة • موعد',
    processingDuration: '7 أيام عمل',
    fee: 50.0,
    requiredDocuments: ['البطاقة الشخصية سارية', 'صور شخصية بخلفية بيضاء'],
    eligibilityConditions: ['مواطن يحمل بطاقة شخصية سارية'],
    steps: ['حجز موعد', 'تسليم المستندات والدفع', 'استلام الجواز'],
    iconPath: "assets/services_images/Plane Icon.png",
  ),

  // المرور والمركبات
  ServiceModel(
    name: 'تجديد رخصة القيادة',
    category: 'المرور والمركبات',
    description: 'تجديد رخصة القيادة الخاصة بعد انتهاء صلاحيتها.',
    bookingMethod: 'تذكرة • موعد',
    processingDuration: 'في نفس اليوم',
    fee: 30.0,
    requiredDocuments: ['الرخصة القديمة', 'شهادة اللياقة الطبية'],
    eligibilityConditions: ['اجتياز الفحص الطبي وسداد المخالفات'],
    steps: ['تقديم الفحص الطبي', 'سداد الرسوم والمخالفات', 'استلام الرخصة'],
    iconPath: "assets/services_images/Car Icon.png",
  ),
  ServiceModel(
    name: 'نقل ملكية مركبة',
    category: 'المرور والمركبات',
    description: 'نقل ملكية مركبة بين البائع والمشتري.',
    bookingMethod: 'تذكرة • موعد',
    processingDuration: '1-2 يوم عمل',
    fee: 50.0, // غير محدد في الصورة
    requiredDocuments: [
      'عقد البيع المصدق',
      'رخصة المركبة',
      'هوية البائع والمشتري',
    ],
    eligibilityConditions: ['سداد كافة الرسوم والمخالفات على المركبة'],
    steps: ['فحص المركبة', 'توثيق المبايعة', 'إصدار رخصة السير الجديدة'],
    iconPath: "assets/services_images/Key Round Icon.png",
  ),

  // العقار والتوثيق
  ServiceModel(
    name: 'توثيق وكالة عامة',
    category: 'العقار والتوثيق',
    description: 'توثيق وكالة عامة أو خاصة لدى الكاتب العدل.',
    bookingMethod: 'تذكرة',
    processingDuration: 'في نفس اليوم',
    fee: 10.0,
    requiredDocuments: ['هوية الموكل', 'بيانات الوكيل'],
    eligibilityConditions: ['حضور الموكل شخصياً وأهليته القانونية'],
    steps: ['حجز تذكرة', 'صياغة التوكيل', 'التوقيع والتوثيق'],
    iconPath: "assets/services_images/Stamp Icon.png",
  ),
  ServiceModel(
    name: 'استخراج سند ملكية',
    category: 'العقار والتوثيق',
    description: 'استخراج نسخة رسمية من سند ملكية عقار.',
    bookingMethod: 'موعد',
    processingDuration: '5 أيام عمل',
    fee: 25.0,
    requiredDocuments: ['إثبات شخصية الماليك', 'رقم قطعة الأرض/العقار'],
    eligibilityConditions: ['أن يكون المتقدم مالكاً أو وكيلاً شرعياً'],
    steps: ['تقديم الطلب', 'مراجعة السجلات العقارية', 'طباعة واستلام السند'],
    iconPath: "assets/services_images/House Icon.png",
  ),

  // الضرائب والتأمين
  ServiceModel(
    name: 'شهادة براءة ذمة ضريبية',
    category: 'الضرائب والتأمين',
    description: 'شهادة تثبت عدم وجود مستحقات ضريبية متأخرة.',
    bookingMethod: 'تذكرة',
    processingDuration: 'يوماً عمل',
    fee: 5.0, // مجاناً
    requiredDocuments: ['الرقم الضريبي', 'الهوية الشخصية'],
    eligibilityConditions: ['سداد كامل المستحقات الضريبية إن وجدت'],
    steps: ['تقديم الطلب', 'فحص الموقف الضريبي', 'طباعة الشهادة المجانية'],
    iconPath: "assets/services_images/Receipt Icon.png",
  ),
  ServiceModel(
    name: 'كشف حساب تأميني',
    category: 'الضرائب والتأمين',
    description: 'كشف بفترات الاشتراك في التأمينات الاجتماعية.',
    bookingMethod: 'تذكرة',
    processingDuration: 'فوري',
    fee: 5.0, // مجاناً
    requiredDocuments: ['الرقم التأميني', 'بطاقة الهوية'],
    eligibilityConditions: ['وجود اشتراك سابق أو حالي في التأمينات'],
    steps: ['تقديم الطلب', 'الطباعة الفورية للكشف'],
    iconPath: "assets/services_images/Shield Check Icon.png",
  ),

  // الخدمات البلدية
  ServiceModel(
    name: 'طلب رخصة بناء',
    category: 'الخدمات البلدية',
    description: 'طلب رخصة بناء أو تعديل لعقار سكني.',
    bookingMethod: 'موعد',
    processingDuration: '14 يوم عمل',
    fee: 100.0,
    requiredDocuments: ['سند الملكية', 'المخططات الهندسية من مكتب معتمد'],
    eligibilityConditions: ['مطابقة المخطط للاشتراطات البنائية والبلدية'],
    steps: [
      'تقديم المخططات',
      'المراجعة الفنية والبلدية',
      'دفع الرسوم وإصدار الرخصة',
    ],
    iconPath: "assets/services_images/Hard Hat Icon.png",
  ),
];
