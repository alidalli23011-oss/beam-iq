https://beam-iq.pages.dev/

# بِيم | BEAM - مختبر الهندسة المدنية الرقمي

**بِيم | BEAM** منصة عربية مجانية للهندسة المدنية تعمل عبر المتصفح، وتساعد
طلاب الهندسة المدنية والمهندسين على التعلم وإجراء الحسابات الهندسية بصورة
تفاعلية. المنصة متاحة مباشرة على [beam-iq.pages.dev](https://beam-iq.pages.dev/).

## المطور / Developer

تطوير وبرمجة: **علي محمد ثامر (Ali Mohammed Thamer)** — [بِيم | BEAM](https://beam-iq.pages.dev).

[![Product Hunt launch](https://img.shields.io/badge/Product%20Hunt-Launch-orange?logo=producthunt)](https://www.producthunt.com/products/beam-15)

## المميزات

- **محلل العتبات:** تحليل الأحمال وردود الأفعال وعرض مخططات القص والعزوم
  (SFD وBMD) مع تصور تقريبي للهبوط.
- **مختبر الخرسانة والتسليح ثلاثي الأبعاد:** استكشاف نماذج الأعمدة والقواعد
  والعتبات وتفاصيل حديد التسليح، مع تقدير كميات الخرسانة ووزن الحديد.
- **مختبر الرسم الهندسي الشامل للمرحلة الأولى:** عارض أيزومتريك ومساقط
  متعامدة، إنشاءات هندسية متدرجة، قطاعات وتهشير، تحدي استنتاج المسقط المفقود،
  ودليل مرئي لأنواع الخطوط وتخطيط اللوحات والرموز المدنية. يتضمن كذلك مرجع
  أوامر AutoCAD، ويرتبط استوديو CAD بفلتر المرحلة الأولى.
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
  لاستلام الأعمال، مع تقارير PDF وحفظ واستيراد ملفات المشاريع ومشاركتها.
- **المساعد الفوري للأكواد والمواصفات:** بحث مصنّف في مراجع ACI 318M وIQS
  وإرشادات التنفيذ، مع حاسبة أولية لأطوال التماسك والتراكب والخطافات وتصدير PDF
  وحفظ المدخلات ضمن المشاريع. تظهر الأداة في المرحلة الرابعة والمهندس الميداني.
- **تقارير PDF:** تصدير تقارير الحسابات والفحوصات بمدخلات وخطوات ومعادلات
  ونتائج مؤرخة، مع تضمين خط Amiri المفتوح المصدر لدعم العربية واتجاهها.
- **تفاصيل التسليح القياسية:** رسومات تخطيطية للعقد الإنشائية والقواعد والفتحات
  باستخدام CustomPainter، مع تصدير ملفات AutoCAD DXF.
- **حفظ ومشاركة المشاريع:** مشاركة مدخلات محلل العتبات وحقيبة الموقع وحاسبة
  الكميات عبر رابط أو ملف JSON.
- **أدوات هندسية أخرى:** محول وحدات، تقدير كميات الموقع، ومختبرات وموارد
  تعليمية للهندسة المدنية.
- **واجهة عربية وإنكليزية:** تبديل فوري للغة واتجاه العرض مع حفظ الاختيار،
  وتصميم متجاوب للوضع الداكن والنهاري الرسمي.
- **العمل دون اتصال:** يحفظ تطبيق الويب ملفات الإصدار والخطوط والأيقونات محلياً
  بعد أول زيارة متصلة، بما في ذلك محرك CanvasKit المحلي؛ تُحدّث الصفحات
  الرئيسية ورقم الإصدار عبر الشبكة أولاً،
  ويظهر تنبيه لإعادة التحميل عند توفر إصدار جديد. يتطلب تجهيز الإصدار تشغيل
  مولّد قائمة التخزين المؤقت بعد بناء Flutter.
- **خطوط محلية:** Cairo للنصوص وJetBrains Mono للمعادلات والأرقام، مع تضمين
  الخطوط وأيقونات Material ضمن ملفات التطبيق.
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
dart run tool/generate_pwa_manifest.dart
```

شغّل مولّد قائمة الأصول بعد كل بناء للويب وقبل نشر مجلد `build/web`؛ فهو يربط
Service Worker بمعرّف البناء ويجهز جميع الملفات اللازمة للتشغيل دون اتصال.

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
- **Comprehensive first-year engineering drawing lab:** Interactive isometric
  and orthographic views, guided geometric constructions, sectioning and
  hatching, a missing-view challenge, and visual references for line conventions,
  title-block layout, and civil symbols. Includes an AutoCAD command reference;
  the CAD studio is also discoverable in the Stage 1 filter.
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
  checklists, with PDF reports and workspace save, import, and sharing.
- **Instant Code & IQS Checker:** Searchable ACI 318M and IQS references with
  site-execution guidance, a preliminary development/lap/hook calculator,
  PDF export, and saved project inputs. Available under Stage 4 and Field
  Engineer.
- **PDF reports:** Dated calculation and laboratory reports with inputs,
  equations, steps, and results. The bundled open-source Amiri font supports
  Arabic text and right-to-left layout.
- **Standard structural details:** CustomPainter schematics for joints,
  footings, and openings, with AutoCAD DXF export.
- **Workspace sharing:** Share beam solver, site toolkit, and site quantity
  estimator inputs through a URL or JSON project file.
- **Additional engineering tools:** Unit conversion, site quantity estimates,
  and civil engineering learning resources and labs.
- **Arabic and English interface:** Switch languages instantly with automatic
  direction changes and a locally persisted preference; responsive across
  dark and official light themes.
- **Offline web app:** After its first connected visit, the app caches the
  release files, local CanvasKit renderer, fonts, and icons. The app shell and
  version metadata are checked network-first, and users are prompted to refresh
  when an update is ready. Run the PWA manifest generator after each web build.
- **Bundled fonts:** Cairo for interface text and JetBrains Mono for equations
  and numbers, with Material icons included in the local app bundle.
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
dart run tool/generate_pwa_manifest.dart
```
