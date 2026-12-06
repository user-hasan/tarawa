# TARAWA — GitHub Workflow

> النسخة: 1.0 — تاريخ: 2026-12-06

## 1. الحالة الحالية

| العنصر | الحالة |
|---|---|
| Git repository | ❌ غير مهيّأ (`git init` لم يُنفَّذ) |
| Remote | ❌ لا يوجد |
| Repository على GitHub | ❌ لا يوجد مستودع TARAWA على الحساب `user-hasan` |
| GitHub CLI | ✅ `gh 2.89.0` ومصادَق عليه |
| Labels / Issues | ⏳ جاهزة للإنشاء بعد تحديد المستودع |

> **ملاحظة:** لم يتم إنشاء مستودع أو Issues تلقائيًا لأن ذلك قرار ملكية/ظهور يحتاج موافقة قائد المشروع.

---

## 2. إنشاء المستودع (بعد الموافقة)

```powershell
# من جذر المشروع
git init
git add .
git commit -m "chore: initial TARAWA Flutter project"
git branch -M main

# مستودع خاص (موصى به)
gh repo create tarawa --private --source=. --remote=origin --push

# أو مستودع عام
# gh repo create tarawa --public --source=. --remote=origin --push
```

للتحقق:

```powershell
gh repo view --json nameWithOwner,visibility,url
```

---

## 3. إنشاء Labels وIssues

السكربت: `scripts/bootstrap_github.ps1`
المصدر: `.github/tarawa-issues.json`

### 3.1 معاينة بدون إنشاء (Dry Run)

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_github.ps1 -WhatIf
```

### 3.2 إنشاء فعلي

```powershell
# داخل مستودع مرتبط بـ origin
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_github.ps1

# أو تحديد المستودع صراحة
powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap_github.ps1 -Repo user-hasan/tarawa
```

### 3.3 ما يفعله السكربت

1. يتحقق من `gh auth status`.
2. ينشئ/يحدّث Labels (باستخدام `--force`).
3. ينشئ Issues بالترتيب الطوبولوجي (الاعتماديات أولًا).
4. يضيف أرقام الاعتماديات الفعلية (`Depends on #12`) داخل وصف كل Issue.
5. يتخطى Issue موجودة بنفس العنوان (آمن لإعادة التشغيل).
6. يطبع جدولًا نهائيًا: ID الداخلي → رقم Issue → الرابط.

---

## 4. Labels المعتمدة

| Label | المعنى |
|---|---|
| `type:feature` | ميزة واجهات جديدة |
| `type:task` | مهمة فرعية/بنية |
| `type:bug` | عيب |
| `type:design` | Design System / UI |
| `type:docs` | وثائق |
| `type:qa` | اختبار ومراجعة |
| `area:core` | Theme / Shell / Routing |
| `area:shared` | مكوّنات وبيانات مشتركة |
| `area:auth` | المصادقة |
| `area:dashboard` | لوحة المعلومات |
| `area:farmers` | المزارعون |
| `area:farms` | المزارع |
| `area:crops` | المحاصيل |
| `area:water` | مصادر المياه والفحوصات والمختبر |
| `area:alerts` | التنبيهات |
| `area:reports` | التقارير |
| `area:users` | المستخدمون |
| `area:settings` | الإعدادات |
| `phase:1` … `phase:5` | مرحلة التنفيذ |
| `priority:p0` | حرج/حاجب |
| `priority:p1` | أساسي |
| `priority:p2` | تحسين |
| `needs:lead-review` | يتطلب مراجعة قائد المشروع |
| `blocked` | متوقف على اعتمادية |

---

## 5. سير العمل لكل مهمة

```text
Issue (TAR-xx)
   ↓
Branch: feature/<area>-<task>
   ↓
تنفيذ + اختبار محلي (360/768/1280)
   ↓
flutter analyze
   ↓
Pull Request (يستخدم القالب) + لقطات شاشة
   ↓
مراجعة عضو + مراجعة القائد عند الحاجة
   ↓
Merge إلى main
```

### أسماء الفروع

- `feature/core-foundation` — القائد
- `feature/farmers-farms` — محمد الوجيه
- `feature/crops-alerts-reports` — عبدالرحمن الحبيشي
- `feature/water-monitoring` — محمد شرف الدين
- فروع فرعية: `feature/farmers-list`, `fix/water-test-validation` ...

### رسائل Commit

```text
feat(farmers): add searchable farmer list
feat(water-tests): validate pH input range
fix(dashboard): prevent overflow on compact width
docs(frontend): clarify ownership matrix
```

---

## 6. إعدادات مستودع مقترحة (بعد الإنشاء)

- حماية `main`: منع Push المباشر + طلب PR + مراجعة واحدة على الأقل.
- تفعيل `Require status checks` بعد إضافة CI لاحقًا (`flutter analyze`).
- إلزامية القالب: `.github/PULL_REQUEST_TEMPLATE.md` (يعمل تلقائيًا).
- إضافة `CODEOWNERS` لاحقًا بعد اعتماد الملكية:

```text
# .github/CODEOWNERS (مقترح — يحتاج موافقة القائد)
/lib/core/            @lead
/lib/routes/          @lead
/lib/shared/          @lead
/lib/main.dart        @lead
/lib/features/farmers/ @member2
/lib/features/farms/   @member2
/lib/features/crops/   @member3
...
```

> أسماء حسابات GitHub للأعضاء غير معروفة بعد؛ تُستكمل عند بدء العمل الجماعي.

---

## 7. قواعد مهمة

- لا Commit مباشر على `main`.
- لا تُنشئ Issue مكررة؛ ابحث أولًا.
- كل PR يغلق Issue واحدة على الأقل.
- لا تعدّل `docs/frontend/UI_DEVELOPMENT_PLAN.md` أو `TEAM_OWNERSHIP.md` دون مراجعة القائد.
- أي Dependency جديدة = Issue منفصلة + موافقة القائد.

---

## 8. استكشاف الأخطاء: فشل `git push`

### العَرَض

```text
fatal: unable to access 'https://github.com/user-hasan/tarawa.git/':
Failed to connect to github.com port 443 ... Couldn't connect to server
```

مع تفعيل `GIT_CURL_VERBOSE=1`:

```text
Trying 140.82.121.4:443...
connect to 140.82.121.4 port 443 failed: Bad access
```

### التشخيص

- `curl https://github.com` و`gh api` يعملان، بينما `git-remote-https.exe` يفشل فورًا بـ `Bad access`.
- السبب الأرجح: جدار حماية/برنامج حماية يمنع `git-remote-https.exe` من الاتصال الصادر، وليس مشكلة في الشبكة أو بيانات الاعتماد.
- SSH متاح شبكيًا لكن لا يوجد مفتاح SSH على الجهاز (`Permission denied (publickey)`).

### الحلول المقترحة (بالترتيب)

1. **السماح لـ Git في جدار الحماية** (يتطلب صلاحية مدير):
   - السماح لـ `C:\Program Files\Git\mingw64\libexec\git-core\git-remote-https.exe` بالاتصال الصادر على المنفذ 443.
2. **استخدام SSH بدل HTTPS**:
   ```powershell
   ssh-keygen -t ed25519 -C "has7749an@gmail.com"
   gh ssh-key add "$HOME\.ssh\id_ed25519.pub" --title "TARAWA workstation"
   git remote set-url origin git@github.com:user-hasan/tarawa.git
   git push -u origin main
   ```
   إن كان المنفذ 22 محظورًا، استخدم `ssh.github.com:443`.
3. **إعادة المحاولة لاحقًا** إذا كان الحظر مؤقتًا (VPN/برنامج حماية).
4. **التحقق من الحالة**:
   ```powershell
   git ls-remote origin
   gh repo view user-hasan/tarawa --json defaultBranchRef
   ```

> الـ Issues والـ Labels تُنشأ عبر GitHub API ولا تعتمد على `git push`، لذلك يمكن إدارتها حتى لو تعذّر رفع الكود مؤقتًا.

