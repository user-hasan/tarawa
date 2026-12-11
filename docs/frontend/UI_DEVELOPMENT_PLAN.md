# TARAWA — Frontend Development Plan

> النسخة: 1.0 — تاريخ: 2026-12-06
> النطاق: واجهات Flutter تفاعلية ببيانات تجريبية (Mock) وحالة داخل الذاكرة فقط.

---

## 1. الهدف والنطاق

بناء نسخة أولية تفاعلية متكاملة من TARAWA تُظهر تجربة استخدام احترافية لجميع الوحدات، مع بنية تسمح باستبدال البيانات التجريبية لاحقًا بقاعدة بيانات وخدمات حقيقية دون إعادة كتابة الواجهات.

**داخل النطاق:**

- Design System موحّد (ألوان، خطوط، مسافات، مكوّنات).
- App Shell وتنقّل متجاوب.
- تسجيل دخول تجريبي وجلسة وهمية.
- Dashboard وشاشات جميع الـ Features المذكورة في الخطة.
- CRUD مؤقت + بحث + تصفية + تحقق من المدخلات.
- حالات Loading / Empty / Error / Success.
- Responsive كامل (هاتف، تابلت، سطح مكتب).

**خارج النطاق (صريح):**

- ❌ SQLite أو أي قاعدة بيانات.
- ❌ Backend أو API أو مصادقة حقيقية.
- ❌ اتصال حقيقي بحساسات IoT.
- ❌ أي ادعاء بوجود ذكاء اصطناعي حقيقي.
- ❌ خدمات خارجية أو دفع أو إشعارات Push.
- ❌ مكتبات إضافية إلا بموافقة قائد المشروع وحاجة واضحة.

---

## 2. الهوية البصرية (Design Tokens)

الطابع: **Professional Agricultural & Environmental Monitoring System** — حديث، نظيف، بسيط، احترافي.

### 2.1 الألوان

| Token | Hex | الاستخدام |
|---|---|---|
| `primary` | `#1B5E3A` | Deep Agricultural Green — الهوية، الأزرار الأساسية، الروابط |
| `primaryDark` | `#124029` | حالات الضغط والتباين |
| `primaryLight` | `#E6F0EA` | خلفيات خفيفة للعناصر النشطة |
| `secondary` | `#4CAF50` | Fresh Green — تمييز ثانوي، مؤشرات إيجابية |
| `secondaryLight` | `#E8F5E9` | خلفية شرائح النجاح |
| `background` | `#FAF8F3` | Warm Off-White — خلفية التطبيق |
| `surface` | `#FFFFFF` | البطاقات والحوارات |
| `surfaceAlt` | `#F3F0E8` | صفوف/أقسام متبادلة |
| `textPrimary` | `#263238` | Dark Gray — النصوص الأساسية |
| `textSecondary` | `#6B7280` | النصوص الثانوية والتسميات |
| `border` | `#E4E0D6` | الحدود والفواصل |
| `success` | `#2E7D32` | Success Green |
| `warning` | `#EF6C00` | Warning Orange |
| `danger` | `#C62828` | Danger Red |
| `info` | `#1565C0` | معلومات |
| `disabled` | `#BDBDBD` | عناصر معطّلة |

### 2.2 الخطوط

- الخط الافتراضي للنظام (Roboto / نظام التشغيل) لدعم العربية والإنجليزية دون تحميل أصول إضافية.
- عدم استخدام `letterSpacing` مع النص العربي.
- المقاسات:

| Token | Size / Weight | الاستخدام |
|---|---|---|
| `displayLarge` | 32 / 700 | عناوين رئيسية كبيرة |
| `headlineMedium` | 24 / 600 | عناوين الشاشات |
| `titleLarge` | 20 / 600 | عناوين البطاقات |
| `titleMedium` | 16 / 600 | عناوين فرعية |
| `bodyLarge` | 16 / 400 | نص أساسي |
| `bodyMedium` | 14 / 400 | نص ثانوي |
| `labelLarge` | 14 / 600 | الأزرار |
| `labelSmall` | 12 / 500 | تسميات وشارات |

### 2.3 المسافات والانحناءات والظلال

- Spacing scale: `4, 8, 12, 16, 24, 32, 48`.
- Radius: `8` (حقول صغيرة)، `12` (أزرار/مدخلات)، `16` (بطاقات)، `24` (حوارات/أوراق سفلية).
- Elevation: `0–2` فقط. ظل خفيف جدًا للبطاقات، بدون تدرجات لونية أو ظلال ثقيلة.
- سمك الحدود: `1px` بلون `border`.

### 2.4 قواعد الاستخدام

**افعل:**

- مساحات بيضاء مريحة (16–24px داخل البطاقات).
- أيقونات Material موحّدة الحجم (`20–24`).
- بطاقة واحدة لكل فكرة، وتسلسل هرمي واضح للعناوين.
- لون واحد أساسي في الشاشة + ألوان الحالات عند الحاجة فقط.
- أزرار رئيسية بعرض مناسب (حد أدنى للارتفاع 48px للمس).

**لا تفعل:**

- ألوان عشوائية أو ألوان خارج الـ tokens.
- تدرجات لونية أو ظلال مبالغ فيها.
- أكثر من زر أساسي متساوي الأهمية في نفس المنطقة.
- نصوص فوق خلفيات ملوّنة بدون تباين كافٍ.
- جداول عريضة غير قابلة للاستخدام على الهاتف.

### 2.5 ألوان الحالات

| الحالة | اللون | أمثلة |
|---|---|---|
| Success | `success` | مزرعة نشطة، فحص سليم، تقرير مكتمل |
| Warning | `warning` | يحتاج متابعة، تنبيه متوسط، تقرير معلّق |
| Danger | `danger` | تلوث محتمل، تنبيه حرج، مصدر غير مطابق |
| Neutral | `textSecondary` | غير معروف / غير مسجّل |
| Info | `info` | ملاحظات ومعلومات عامة |

> **مهم:** أي نطاقات لجودة المياه داخل التطبيق هي **نطاقات عرض تجريبية** وموسومة بوضوح بذلك، وليست تصنيفات صحية أو علمية معتمدة.

---

## 3. البنية المعمارية

```
lib/
├── core/
│   ├── constants/          # ثوابت عامة، مفاتيح التخزين المؤقت، نصوص ثابتة
│   ├── theme/              # app_colors, app_theme, app_spacing, app_text_styles
│   ├── utils/              # validators, formatters, date_utils, responsive
│   └── widgets/            # مكوّنات أساسية عامة (AppButton, AppCard, ...)
├── shared/
│   ├── layouts/            # AppShell, Sidebar, TopBar, BottomNav (هيكل مخطط أصلي — انظر ملاحظة التنفيذ)
│   ├── components/         # مكوّنات مشتركة بين أكثر من Feature
│   └── mock_data/          # seed data فقط (بدون Widgets)
├── features/
│   ├── auth/
│   │   ├── models/
│   │   ├── data/
│   │   ├── screens/
│   │   └── widgets/
│   ├── dashboard/          # نفس البنية
│   ├── farmers/            # نفس البنية
│   ├── farms/              # نفس البنية
│   ├── crops/              # نفس البنية
│   ├── water_sources/      # نفس البنية
│   ├── water_tests/        # نفس البنية
│   ├── lab_results/        # نفس البنية
│   ├── alerts/             # نفس البنية
│   ├── reports/            # نفس البنية
│   ├── users/              # نفس البنية
│   └── settings/           # نفس البنية
├── routes/                 # app_routes.dart + route table
└── main.dart               # يبقى نقطة الدخول فقط (يعدّله قائد المشروع)
```

> **ملاحظة تنفيذية — TAR-02 (2026-12-11):** الـ App Shell منفّذٌ وموحّد في `lib/features/shell/app_shell.dart` (مع `app_logo.dart`) بدل مسار `shared/layouts/` المخطط، وصفحة الدخول التجريبية في `lib/features/login/login_page.dart`. القراران معتمدان من قائد المشروع؛ لا إعادة هيكلة في هذه المرحلة.

### قواعد الاعتماديات

- `features/*` تعتمد على `core/` و`shared/` — وليس العكس.
- `core/` لا يعتمد على أي Feature.
- `shared/` لا يعتمد على Feature محددة.
- Feature لا تستورد شاشات أو Widgets من Feature أخرى؛ المشاركة تكون عبر `shared/components` أو `core/widgets`.
- طبقة `data/` لا تستورد أي Widget.
- `main.dart` و`routes/` و`core/theme/` و`shared/` و`features/shell/` و`features/login/` مملوكة لقائد المشروع.

---

## 4. إدارة الحالة والبيانات (بدون مكتبات خارجية)

- `AppStore extends ChangeNotifier` يحمل القوائم والعمليات (CRUD) والحالة العامة للجلسة.
- `AppScope extends InheritedNotifier<AppStore>` لإتاحة المتجر للشجرة.
- كل Feature تتعامل مع **Repository abstract** (مثل `FarmerRepository`) وليس مع البيانات مباشرة.
- التنفيذ الحالي: `InMemoryFarmerRepository` يعتمد على `mock_seed.dart`.
- لاحقًا: `SqliteFarmerRepository` أو `ApiFarmerRepository` بنفس العقد دون تغيير الواجهات.
- الشاشات تقرأ عبر `AppScope.of(context)` أو `ValueListenableBuilder` حسب الحاجة.

```dart
abstract class FarmerRepository {
  List<Farmer> getAll();
  Farmer? getById(String id);
  Future<void> add(Farmer farmer);
  Future<void> update(Farmer farmer);
  Future<void> delete(String id);
}
```

> أي تأخير صناعي (Loading) يكون عبر `Future.delayed` داخل طبقة البيانات التجريبية فقط، وليس داخل الـ Widgets.

---

## 5. عقود البيانات (Entities)

| Entity | الحقول الأساسية | الحالات (Enums) |
|---|---|---|
| `Farmer` | id, name, phone, email, region, joinedAt, notes | — |
| `Farm` | id, name, ownerId, region, areaHectares, cropIds, waterSourceIds, status | active, inactive, needsAttention |
| `Crop` | id, name, type, farmId, plantedAt, status, waterSourceId | growing, harvested, atRisk |
| `WaterSource` | id, name, type, region, farmId, status, lastTestAt | active, inactive, maintenance |
| `WaterTest` | id, sourceId, date, ph, salinity, turbidity, temperature, inspector, status | good, warning, danger, unknown |
| `LabResult` | id, reportNo, sourceId, date, labName, indicators, status | pending, completed, flagged |
| `Alert` | id, title, description, severity, type, date, sourceId, status | open, inProgress, resolved |
| `User` | id, name, email, role, active, lastLogin | admin, manager, technician, viewer |

- جميع المعرّفات نصية ثابتة بصيغة `farmer-001`, `farm-001`, `ws-001`, `wt-001`, `lab-001`, `crop-001`, `alert-001`, `user-001`.
- العلاقات بين الكيانات متسقة (ownerId موجود، farmId موجود، sourceId موجود).
- التواريخ ISO-8601 (`DateTime`)، والعرض عبر formatter موحّد.

### نطاقات تقييم تجريبية (للعرض فقط)

| المؤشر | جيد | يحتاج متابعة | خطر |
|---|---|---|---|
| pH | 6.5 – 8.5 | 6.0 – 6.5 أو 8.5 – 9.0 | خارج ذلك |
| الملوحة (dS/m) | < 1.0 | 1.0 – 2.5 | > 2.5 |
| العكارة (NTU) | < 5 | 5 – 20 | > 20 |
| الحرارة (°C) | 10 – 30 | 5 – 10 أو 30 – 35 | خارج ذلك |

> تُعرض دائمًا بجانبها ملاحظة: «نطاقات تجريبية للعرض — غير معتمدة علميًا».

---

## 6. قواعد البيانات التجريبية

- مصدر واحد فقط: `lib/shared/mock_data/mock_seed.dart`.
- لا تُكرَّر البيانات داخل الشاشات أو الـ Widgets.
- حجم أدنى مقترح: 8 مزارعين، 10 مزارع، 10 محاصيل، 6 مصادر مياه، 12 فحصًا، 8 نتائج مختبر، 10 تنبيهات، 4 مستخدمين.
- أسماء ومناطق ومحاصيل واقعية بالعربية (مثال: وادي الأردن، مادبا، إربد).
- توزيع الحالات يشمل النجاح والتحذير والخطر حتى تظهر جميع Visual States.
- تعديل البيانات أثناء التشغيل يبقى في الذاكرة ويعود للأصل عند إعادة التشغيل (ميزة مقصودة).

---

## 7. التنقل وResponsive Design

### 7.1 Breakpoints

| النطاق | العرض | التنقل |
|---|---|---|
| Compact | `< 600` | شريط سفلي عائم (5 عناصر) + Drawer زجاجي مقوّس لباقي الوحدات |
| Medium | `600 – 1023` | Navigation Rail + Top Bar (أيقونات فقط عند 600–839، وموسّع بالتسميات ابتداءً من 840px) |
| Expanded | `≥ 1024` | Sidebar ثابت + Top Bar + منطقة محتوى |

### 7.2 قواعد

- لا Overflow في أي شاشة عند `360`, `768`, `1280`.
- تحقق TAR-02 البصري يدويًا عند المقاسات الثلاثة وقُبل من قائد المشروع؛ لا توجد لقطات رسمية محفوظة في المستودع لهذه المرحلة.
- الشبكات تتحول من 1 → 2 → 3/4 أعمدة حسب العرض.
- الجداول تتحول إلى قائمة بطاقات على الهاتف.
- الأزرار لا تقل عن 48×48px، والنصوص لا تُقص.
- استخدام `SafeArea` و`SingleChildScrollView` عند الحاجة.
- دعم RTL افتراضيًا مع إمكانية LTR.

### 7.3 المسارات

- `AppRoutes` ثوابت أسماء المسارات.
- `onGenerateRoute` أو `routes` map في `lib/routes/`.
- المسارات الأساسية: `/login`, `/dashboard`, `/farmers`, `/farmers/:id`, `/farms`, `/farms/:id`, `/crops`, `/crops/:id`, `/water-sources`, `/water-sources/:id`, `/water-tests`, `/water-tests/:id`, `/lab-results`, `/lab-results/:id`, `/alerts`, `/alerts/:id`, `/reports`, `/users`, `/settings`.
- حماية المسارات بجلسة تجريبية: غير المسجّل يعود إلى `/login`.
- صفحة `/login` الحالية **تجريبية فقط** (زر دخول واحد بلا نموذج أو بيانات اعتماد) كوجهة هبوط للحارس، وليست مصادقة حقيقية؛ المصادقة الفعلية ضمن TAR-04.

---

## 8. حالات الواجهة الإلزامية

كل قائمة/شاشة بيانات يجب أن تدعم:

1. **Loading** — مؤشر واضح (Skeleton أو CircularProgress) وليس شاشة فارغة.
2. **Empty** — أيقونة + رسالة + زر إجراء (مثال: «أضف أول مزارع»).
3. **Error** — رسالة مفهومة + زر «إعادة المحاولة».
4. **Success** — SnackBar أو Banner بعد أي إضافة/تعديل/حذف.
5. **Confirmation** — حوار تأكيد قبل الحذف أو تغيير حالة حساسة.

---

## 9. معايير الجودة

- `flutter analyze` بدون أخطاء أو تحذيرات جديدة.
- Null Safety كامل، بدون `!` غير مبرر.
- أسماء ملفات `snake_case`، وكلاسات `PascalCase`.
- فصل الشاشات عن الـ Widgets القابلة لإعادة الاستخدام.
- عدم تكرار نفس الـ Widget في أكثر من Feature؛ يُنقل إلى `shared/components`.
- كل زر ظاهر يؤدي وظيفة حقيقية (لا أزرار ميتة).
- عدم إضافة أي Dependency دون موافقة قائد المشروع.
- اختبار يدوي على 3 أحجام شاشة + لقطة شاشة في الـ PR.

---

## 10. مراحل التنفيذ

| المرحلة | المحتوى | المخرجات |
|---|---|---|
| Phase 1 | Design System + Shell + Navigation + Auth + Dashboard | تطبيق يعمل ويمكن التنقل فيه |
| Phase 2 | Farmers + Farms + Crops | إدارة المزارعين والمزارع والمحاصيل |
| Phase 3 | Water Sources + Water Tests + Lab Results | مراقبة المياه والفحوصات |
| Phase 4 | Alerts + Reports + Users + Settings | التنبيهات والتقارير والإدارة |
| Phase 5 | Integration + Responsive QA + Analyze + Bug Fixes | نسخة أولية جاهزة للعرض |

**قاعدة:** لا تبدأ Feature قبل اكتمال Phase 1 (Theme + Shell + Models/Store)، لأن كل الشاشات تعتمد عليها.
