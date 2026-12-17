# TARAWA — Team Ownership & Collaboration Rules

> النسخة: 1.0 — تاريخ: 2026-12-06
> الهدف: منع تعارض الملفات وتوضيح الملكية والاعتماديات قبل بدء العمل الجماعي.

---

## 1. أعضاء الفريق

| # | العضو | الدور | المسؤوليات | الفرع |
|---|---|---|---|---|
| 1 | عبدالرحمن الزبيدي | Project Lead | Architecture, Design System, Theme, Shell/Navigation, Responsive, Auth, Dashboard, Shared Widgets, Integration, Code Review | `feature/core-foundation` |
| 2 | محمد الوجيه | Farmers & Farms | قوائم/إضافة/تفاصيل/تعديل المزارعين والمزارع، البحث والتصفية، التحقق من المدخلات | `feature/farmers-farms` |
| 3 | عبدالرحمن الحبيشي | Crops, Alerts & Reports | المحاصيل، التنبيهات، التقارير والرسوم، المستخدمون، الإعدادات (بالتنسيق مع القائد)، + قيادة إعادة التصميم البصري للواجهات المنفذة (قرار قائد 2026-12-16، بتنسيق المالكين واعتماد القائد) | `feature/crops-alerts-reports` |
| 4 | محمد شرف الدين | Water Monitoring | مصادر المياه، الفحوصات، نتائج المختبر، مؤشرات جودة المياه | `feature/water-monitoring` |

> لكل مهمة فرع مستقل عند الحاجة: `feature/<area>-<short-task>`.

---

## 2. مصفوفة ملكية الملفات

### 2.1 مملوكة لقائد المشروع فقط (لا يعدّلها غيره)

| المسار | ملاحظات |
|---|---|
| `lib/main.dart` | نقطة الدخول، تُعدّل بمراجعة القائد |
| `lib/routes/**` | جدول المسارات والتنقل |
| `lib/core/theme/**` | الألوان والخطوط والـ Theme |
| `lib/core/constants/**` | ثوابت مشتركة |
| `lib/core/utils/**` | أدوات مشتركة (validators, formatters, responsive) |
| `lib/core/widgets/**` | مكوّنات أساسية |
| `lib/features/shell/**` | App Shell / Sidebar / TopBar / BottomNav (TAR-02 consolidated implementation; replaces the planned `shared/layouts/` location) |
| `lib/features/login/**` | Demo login entry page (TAR-02; real authentication in TAR-04) |
| `lib/shared/components/**` | مكوّنات مشتركة بين Features |
| `lib/shared/mock_data/**` | بيانات البذور الوحيدة |
| `pubspec.yaml` / `pubspec.lock` | لا تعديل بدون موافقة القائد |
| `.github/**` / `docs/**` | وثائق وسياسات |

### 2.2 مملوكة لكل عضو داخل مجلد Feature الخاص به

| العضو | المسارات |
|---|---|
| محمد الوجيه | `lib/features/farmers/**`, `lib/features/farms/**` |
| عبدالرحمن الحبيشي | `lib/features/crops/**`, `lib/features/alerts/**`, `lib/features/reports/**`, `lib/features/users/**`, `lib/features/settings/**` |
| محمد شرف الدين | `lib/features/water_sources/**`, `lib/features/water_tests/**`, `lib/features/lab_results/**` |
| قائد المشروع | `lib/features/auth/**`, `lib/features/dashboard/**` |

داخل كل Feature: `models/`, `data/`, `screens/`, `widgets/` — العضو حر داخل مجلده ضمن حدود الـ Design System والعقود المتفق عليها.

### 2.3 ملفات مشتركة تتطلب تنسيقًا مسبقًا

- أي إضافة إلى `shared/components` (لتجنب التكرار) — يفتحها العضو مع القائد أولًا.
- أي تعديل على `core/utils/validators.dart` أو `formatters.dart`.
- أي تعديل على نماذج البيانات المشتركة في `shared/mock_data` أو `AppStore`.
- أي Dependency جديدة.

**آلية الطلب:** Issue قصيرة بعنوان `[Shared] ...` + وصف التغيير + السبب + الملفات المتأثرة، ثم موافقة القائد قبل التنفيذ.

### 2.4 استثناء معتمد — قيادة إعادة التصميم البصري (2026-12-16)

بقرار قائد المشروع، عبدالرحمن الحبيشي مسؤول عن إعادة تصميم جميع الواجهات المنفذة سابقًا وتوحيد هويتها البصرية، وعن توثيق التوجيهات التصميمية للواجهات المستقبلية داخل Issuesها (انظر Issue إعادة التصميم #43).

- هذه الصلاحية **لا تنقل ملكية الملفات الأصلية**: مجلدات الميزات تبقى لأصحابها، وملفات القائد المشتركة (القسم 2.1) تبقى له حصرًا.
- أي تعديل ضمن ملفات الغير يتم بتنسيق مسبق مع مالكها واعتماد قائد المشروع، وتُسلَّم إعادة التصميم على PRs مرحلية مستقلة لكل منطقة.
- تنفيذ الواجهات المستقبلية يبقى كاملًا بيد مسؤول كل Issue الأصلي، ملتزمًا بالتوجيهات المنشورة ورموز التصميم المعتمدة.
- إضافة صورة جديدة أو اعتماد ترخيصها، وأي تعديل مشترك مقترح، يخضعان لموافقة القائد المسبقة.

---

## 3. قواعد الفروع وGit

- `main` = النسخة المستقرة القابلة للعرض فقط.
- لا Commit مباشر على `main`.
- اسم الفرع: `feature/<area>-<short-task>` أو `fix/<area>-<bug>`.
- Commit messages بصيغة: `feat(farmers): add farmer list with search` / `fix(water-tests): validate pH range`.
- Pull Request إلزامي، مع ربط الـ Issue: `Closes #<number>`.
- لا يُدمج PR بدون مراجعة واحدة على الأقل من قائد المشروع.
- قبل فتح PR: `flutter analyze` + اختبار يدوي على 360/768/1280 + لقطات شاشة.

---

## 4. آلية منع التعارض

1. **قبل البدء:** اسحب آخر `main` واعمل من فرع جديد.
2. **لا تعمل على ملف لا تملكه.** إن احتجت تعديلًا، اطلبه من مالكه أو من القائد.
3. **ملف واحد = مالك واحد في نفس الوقت.** إذا اضطر عضوان للملف نفسه، يُقسَّم العمل أو يُنسَّق عبر القائد.
4. **Rebase دوري** على `main` لتقليل التعارضات.
5. **عند التعارض:** لا تحل تعارضًا في ملف لا تملكه؛ أبلغ مالكه.
6. **Shared Widgets:** قبل إنشاء Widget جديد، تحقق من `core/widgets` و`shared/components`؛ إن وُجد مشابه، استخدمه أو اطلب توسيعه.

---

## 5. Definition of Done (لكل مهمة واجهات)

- [ ] الشاشة/الميزة تعمل ببيانات Mock من `mock_seed` وليس بيانات مكررة.
- [ ] كل الأزرار والروابط تؤدي وظيفة حقيقية.
- [ ] التحقق من المدخلات يعمل ويعرض رسائل واضحة.
- [ ] حالات Loading / Empty / Error / Success موجودة.
- [ ] Responsive على 360 / 768 / 1280 بدون Overflow.
- [ ] تتبع Design System (ألوان، مسافات، خطوط) بدون قيم عشوائية.
- [ ] `flutter analyze` بدون أخطاء جديدة.
- [ ] لا Dependencies جديدة.
- [ ] لقطات شاشة مرفقة في الـ PR.
- [ ] مراجعة قائد المشروع (خاصة عند لمس Core/Shared/Navigation).

---

## 6. توزيع المهام على المراحل

| المرحلة | القائد | محمد الوجيه | عبدالرحمن الحبيشي | محمد شرف الدين |
|---|---|---|---|---|
| Phase 1 | Theme, Shell, Models/Store, Auth, Dashboard | — | — | — |
| Phase 2 | مراجعة + دعم | Farmers, Farms | Crops | — |
| Phase 3 | مراجعة + دعم | — | — | Water Sources, Water Tests, Lab Results |
| Phase 4 | مراجعة + تكامل | — | Alerts, Reports, Users, Settings | — |
| Phase 5 | Integration + QA + Analyze | إصلاحات نطاقه | إصلاحات نطاقه | إصلاحات نطاقه |

> يمكن للعضو البدء في تحضير نماذج/شاشات نطاقه بعد اكتمال Phase 1 فقط، لتجنب إعادة العمل.

---

## 7. قنوات التنسيق

- كل مهمة لها Issue واحدة على الأقل.
- النقاشات التقنية على الـ Issue، وليس في المحادثات الخاصة.
- أي تغيير في التصميم أو التنقل يُوثَّق في `docs/frontend/UI_DEVELOPMENT_PLAN.md` بعد موافقة القائد.
- تقرير أسبوعي مختصر: ما تم، ما التالي، العوائق.
