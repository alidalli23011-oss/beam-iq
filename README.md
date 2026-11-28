https://beam-iq.pages.dev/

# بِيم | BEAM - مختبر الهندسة المدنية الرقمي

**بِيم | BEAM** منصة عربية مجانية للهندسة المدنية تعمل عبر المتصفح، وتساعد
طلاب الهندسة المدنية والمهندسين على التعلم وإجراء الحسابات الهندسية بصورة
تفاعلية. المنصة متاحة مباشرة على [beam-iq.pages.dev](https://beam-iq.pages.dev/).

## المميزات

- **محلل العتبات:** تحليل الأحمال وردود الأفعال وعرض مخططات القص والعزوم
  (SFD وBMD) مع تصور تقريبي للهبوط.
- **مختبر الخرسانة والتسليح ثلاثي الأبعاد:** استكشاف نماذج الأعمدة والقواعد
  والعتبات وتفاصيل حديد التسليح، مع تقدير كميات الخرسانة ووزن الحديد.
- **استوديو الأيزومتريك:** تدوير المجسمات الهندسية وعرض المساقط والخطوط المخفية.
- **خواص المقاطع:** حساب المساحة ومركز الثقل وعزوم القصور الذاتي لمقاطع هندسية
  شائعة.
- **مختبر الميكانيك الهندسي (Statics):** تحليل مركز الثقل وعزوم القصور لمقاطع
  قياسية ومركبة، وحل الجملونات المستوية بطريقة العقد.
- **مختبرات المرحلة الثانية:** دائرة مور التفاعلية، جدول تسوية ميداني آلي مع
  تحقق الإقفال، وتصنيف الجريان وحساب خسائر الأنابيب بمعادلة Darcy–Weisbach.
- **مختبرات المرحلتين الثالثة والرابعة:** تصميم العتبات الخرسانية وفق ACI 318،
  تصنيف USCS ومنحنى بروكتر، تصميم أولي للأسس بمعادلة ترزاكي وفحص القص الثاقب،
  وفحص أعمدة الفولاذ وفق AISC.
- **مختبر IQS للفحوصات:** أبعاد ومقاومة وامتصاص الطابوق وفق م.ق.ع 24 و25،
  مكعبات الخرسانة وتصميم خلطة تقديري وفحوصات الإسمنت وفق م.ق.ع 5، وتحليل الركام.
- **حقيبة مهندس الموقع:** جدول تفريد حديد التسليح مع تقدير أوزان البنود
  والأسياخ التجارية، حاسبات مواد الخرسانة والمباني، وقوائم تدقيق تفاعلية
  لاستلام الأعمال.
- **أدوات هندسية أخرى:** محول وحدات، تقدير كميات الموقع، ومختبرات وموارد
  تعليمية للهندسة المدنية.
- **واجهة عربية:** تصميم يدعم اتجاه الكتابة من اليمين إلى اليسار ويعمل على
  الويب والأجهزة المحمولة.
- **تجربة هاتف محسّنة:** منتقي مختبرات سفلي قابل للسحب والبحث، تنقل سفلي
  سريع، وتخطيطات مرنة للجداول والحقول مع انتقالات وتمرير سلسين.

## تشغيل المشروع

يتطلب المشروع تثبيت [Flutter](https://flutter.dev/).

```bash
flutter pub get
flutter run -d chrome
flutter test
flutter analyze
flutter build web --release
```

## Project in English

**BEAM | بِيم - Digital Civil Engineering Lab** is a free, Arabic-first civil
engineering platform that runs in the browser. It helps civil engineering
students and professionals explore engineering concepts and perform
interactive calculations.

### Features

- **Beam solver:** Analyze loads and reactions, view shear-force and
  bending-moment diagrams (SFD and BMD), and explore an estimated deflection
  curve.
- **Concrete and 3D reinforcement lab:** Explore column, footing, and beam
  models with 3D reinforcement, plus concrete-volume and rebar-weight
  estimates.
- **Isometric studio:** Rotate geometric solids and inspect orthographic views
  and hidden lines.
- **Section properties:** Calculate area, centroid, and moments of inertia for
  common section shapes.
- **Engineering statics lab:** Analyze centroids and moments of inertia for
  standard and custom composite sections, and solve plane trusses by joints.
- **Stage 2 labs:** Interactive Mohr's circle, automated leveling field table
  with closure checks, and pipe-flow classification and Darcy–Weisbach head
  losses.
- **Stage 3 and 4 labs:** ACI 318 reinforced concrete beam design, USCS soil
  classification and Proctor compaction curve, preliminary Terzaghi footing
  design with punching shear checks, and AISC steel column checks.
- **IQS materials testing lab:** Brick dimensions, compression and absorption
  under IQS 24 and 25; concrete cubes, preliminary mix estimates and cement
  checks under IQS 5; plus aggregate grading.
- **Site Engineer Toolkit:** Rebar bending schedules and stock-bar estimates,
  concrete and masonry material estimators, and interactive site inspection
  checklists.
- **Additional engineering tools:** Unit conversion, site quantity estimates,
  and civil engineering learning resources and labs.
- **Arabic RTL interface:** Designed for right-to-left Arabic and available on
  web and mobile devices.
- **Mobile-first experience:** Searchable draggable lab picker, quick-access
  bottom navigation, adaptive tables and inputs, and smoother transitions and
  scrolling.

### Run locally

Install [Flutter](https://flutter.dev/), then run:

```bash
flutter pub get
flutter run -d chrome
flutter test
flutter analyze
flutter build web --release
```
