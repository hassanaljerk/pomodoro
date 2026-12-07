# Pomodoro · مؤقت بومودورو

<p align="center">
  <b>تطبيق بومودورو بسيط يعمل بالكامل على جهازك — بلا حساب، بلا إعلانات، بلا إنترنت.</b><br>
  <b>A simple, local-first Pomodoro timer — no account, no ads, no network.</b>
</p>

<p align="center">
  <a href="https://github.com/hassanaljerk/pomodoro/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/hassanaljerk/pomodoro?label=release"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-custom%20UI-02569B">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-green">
  <img alt="Status" src="https://img.shields.io/badge/status-v0.2.0-brightgreen">
</p>

---

## العربية

### الفكرة

مؤقت بومودورو لتقنية واحدة فقط: أن تركز ٢٥ دقيقة ثم تستريح. أغلب التطبيقات
المشابهة تطلب حساباً، أو تعرض إعلانات، أو ترفع بياناتك إلى خادم. هذا التطبيق
يعمل بالكامل على الجهاز، ويحفظ جلساتك ومهامك محلياً، ويعمل دون اتصال.

### المميزات (المرحلة الأولى)

| الميزة | الوصف | الحالة |
| --- | --- | --- |
| مؤقت التركيز | ٢٥ دقيقة تركيز، ٥ راحة قصيرة، ١٥ راحة طويلة بعد كل ٤ جلسات. تشغيل، إيقاف مؤقت، استئناف، إعادة ضبط، تخطي | ✅ جاهز |
| مدة قابلة للتعديل | تغيير أطوال الجلسات والفواصل من ورقة الإعدادات في شاشة المؤقت | ✅ جاهز |
| المهام | إضافة، تعديل، إكمال، حذف، وربط مهمة بجلسة التركيز مع عدّاد بومودورو لكل مهمة | ✅ جاهز |
| سجل النشاط | تسجيل تلقائي لكل جلسة مكتملة (النوع، المدة، البداية والنهاية، المهمة) | ✅ جاهز |
| إحصائيات يومية | عدد جلسات التركيز وإجمالي دقائق التركيز لكل يوم | ✅ جاهز |
| إشعارات | إشعار محلي عند انتهاء كل مرحلة، مع طلب إذن أندرويد ١٣+ عند أول تشغيل | ✅ جاهز (يحتاج تحققاً على الجهاز) |
| واجهة مخصصة | واجهة داكنة مبنية من الصفر: أزرار ونصوص وشريط تنقل وأيقونات مرسومة يدوياً. Material يُستعمل للسلوك فقط (الأوراق والحوارات وحقول الإدخال) ويُعاد تنسيقه بالكامل من نظام التصميم | ✅ جاهز |

> **ملاحظة صريحة:** الإصدار `v0.2.0` يشمل كل ما في الجدول. الجلسات والمهام
> تُحفظ في قاعدة بيانات SQLite محلية. الشيء الوحيد الذي لم يُختبر على جهاز حقيقي
> هو ظهور الإشعار نفسه وطلب الإذن — البناء والاختبارات الآلية فقط هي ما تم التحقق
> منه هنا.

### التحميل والتثبيت

1. افتح صفحة **[Releases](https://github.com/hassanaljerk/pomodoro/releases)**.
2. نزّل الملف المناسب لمعمارية جهازك من قسم **Assets**:
   - `pomodoro-vX.Y.Z-arm64.apk` — للأجهزة الحديثة (64 بت). **اختر هذا** إن لم تكن متأكداً.
   - `pomodoro-vX.Y.Z-arm32.apk` — للأجهزة القديمة (32 بت).
   - `SHA256SUMS.txt` — بصمة الملفين، اختيارية للتحقق قبل التثبيت.
3. عند فتح الملف، سيطلب أندرويد السماح بالتثبيت من هذا المصدر — اسمح به
   (الإعدادات ← تطبيقات ← التطبيق ← التثبيت من مصادر غير معروفة).
4. ثبّت وافتح التطبيق.

**المتطلبات:** أندرويد MIN_ANDROID_PLACEHOLDER، معمارية `arm64-v8a` أو
`armeabi-v7a`. لا يوجد بناء x86 — للمحاكيات ابنِ من المصدر.

> **قبل التحديث:** إن كان لديك `v0.1.0` مثبّتاً فأزله أولاً. ذاك الإصدار كان
> موقّعاً بمفتاح debug، وأندرويد يرفض التحديث فوق توقيع مختلف
> (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`). التحديثات من `v0.1.1` فما بعد تُثبّت
> فوق بعضها بلا مشاكل.

**لماذا ملفان؟** كل ملف يحتوي مكتبات المعمارية الخاصة به فقط، بدل حزمة واحدة
تحمل الاثنتين. النتيجة: حجم كل ملف أقل بنحو النصف. إن ثبّت الملف الخطأ،
سيرفض أندرويد التثبيت — نزّل الملف الآخر.

> الإصدارات موقّعة بمفتاح الإصدار الخاص بالتطبيق (شهادة `CN=Pomodoro`)، لا
> بمفتاح debug. للتحقق:
> `apksigner verify --print-certs <file>.apk` و`sha256sum -c SHA256SUMS.txt`.

### البناء من المصدر

```bash
git clone https://github.com/hassanaljerk/pomodoro.git
cd pomodoro

flutter pub get
flutter analyze
flutter test

# إنشاء مجلد android/ ثم البناء
flutter create --platforms=android --project-name pomodoro .
flutter build apk --release --split-per-abi
# الناتج:
#   build/app/outputs/flutter-apk/app-arm64-v8a-release.apk   (64 بت)
#   build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk (32 بت)
```

مجلد `android/` غير محفوظ في المستودع (يحتوي على Gradle wrapper ثنائي ويُعاد
توليده من قالب Flutter في كل بناء). لذلك تُطبَّق إعدادات التطبيق عبر
`tool/configure_android.mjs`، وهو ما يفعله الـ workflow تلقائياً.

### التوقيع الرسمي (Release Signing)

البناء في GitHub Actions يقرأ مفتاح التوقيع من **GitHub Secrets**، ولا يوجد أي
مفتاح داخل المستودع.

**١. توليد المفتاح** (يحتاج `keytool` من JDK 17):

```bash
bash tool/generate_keystore.sh          # يُنشئ upload-keystore.jks
```

**٢. إضافة الأسرار الأربعة** في
`Settings → Secrets and variables → Actions → New repository secret`:

| السر | القيمة |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | ناتج `base64 -w 0 upload-keystore.jks` (سطر واحد) |
| `ANDROID_KEYSTORE_PASSWORD` | كلمة مرور الـ keystore |
| `ANDROID_KEY_ALIAS` | اسم المفتاح، الافتراضي `upload` |
| `ANDROID_KEY_PASSWORD` | كلمة مرور المفتاح (عادةً نفس كلمة المرور) |

أو عبر GitHub CLI:

```bash
base64 -w 0 upload-keystore.jks | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_KEYSTORE_PASSWORD --body "كلمة-المرور"
gh secret set ANDROID_KEY_ALIAS --body "upload"
gh secret set ANDROID_KEY_PASSWORD --body "كلمة-المرور"
```

**٣. البناء:** الـ workflow يفكّ ترميز المفتاح إلى `android/app/upload-keystore.jks`،
يكتب `android/key.properties`، ثم يبني APK موقّعاً. خطوة *Verify APK signature*
تطبع شهادة التوقيع في سجل البناء، وتُظهر تحذيراً واضحاً إذا كان الملف موقّعاً
بمفتاح debug.

> ⚠️ **احتفظ بالمفتاح وكلمة المروره في مكان آمن.** فقدانه يعني عدم القدرة على
> تحديث التطبيق بنفس `applicationId` إلى الأبد. لا ترفعه إلى المستودع مطلقاً —
> `*.jks` و `*.keystore` و `key.properties` مُستثناة في `.gitignore`.

### إصدار نسخة جديدة

```bash
# ارفع رقم النسخة في pubspec.yaml ثم:
git tag v0.2.0
git push origin v0.2.0
```

يبني الـ workflow الملف ويرفعه تلقائياً إلى صفحة Releases. يمكن أيضاً تشغيل
البناء يدوياً من `Actions → Build & Release → Run workflow` (دون نشر Release).

### البنية

```
lib/
├── main.dart                  نقطة الدخول (ProviderScope)
├── app.dart                   WidgetsApp والجذر
├── core/                      الثوابت، السمات، الأدوات المشتركة
└── features/
    ├── timer/                 منطق المؤقت + الواجهة
    ├── tasks/                 إدارة المهام
    ├── activity_log/          السجل والإحصائيات
    └── settings/              الإعدادات
```

كل ميزة مقسّمة إلى `data` (التخزين)، `domain` (النماذج والمنطق)،
`presentation` (الشاشات والحالة). منطق العمل لا يعتمد على واجهة Flutter.

**التقنيات:** Flutter بواجهة مبنية من نظام تصميم خاص (Material للسلوك فقط، بلا Cupertino)، إدارة الحالة عبر Riverpod، التخزين
`sqflite` (SQL علائقي مناسب لتجميع الجلسات يومياً، بلا خطوة توليد كود)،
والإشعارات عبر `flutter_local_notifications`.

### خريطة الطريق

انظر [`TASKS.md`](TASKS.md) — ١٩ مهمة مرتبة، اكتملت كلها. المتبقي هو التحقق
اليدوي على جهاز حقيقي (الإشعارات) ثم أي ميزات تالية.

---

## English

### The idea

A Pomodoro timer with one job: help you focus for 25 minutes, then rest. Most
similar apps want an account, show ads, or upload your data. This one runs
entirely on the device, stores your sessions locally, and works offline.

### Features (Phase 1)

| Feature | Description | Status |
| --- | --- | --- |
| Focus timer | 25 min focus, 5 min short break, 15 min long break after 4 sessions. Start, pause, resume, reset, skip | ✅ Ready |
| Configurable durations | Change session and break lengths from the settings sheet on the timer screen | ✅ Ready |
| Tasks | Add, edit, complete, delete; link a task to a focus session and count its pomodoros | ✅ Ready |
| Activity log | Every completed session recorded (type, duration, start/end, task) | ✅ Ready |
| Daily stats | Focus sessions and total focus minutes per day | ✅ Ready |
| Notifications | Local notification when a phase ends, with the Android 13+ permission requested on first start | ✅ Ready (needs an on-device check) |
| Custom UI | Dark interface built from the project's own design tokens — Material supplies only behaviour (sheets, dialogs, text fields) and is re-skinned to match; hand-drawn icons and controls | ✅ Ready |

> **Honest note:** `v0.2.0` covers everything in the table; sessions and tasks are
> stored in a local SQLite database. The one thing not verified on real hardware
> is the notification itself and its permission prompt — only the build and the
> automated tests have been run here.

### Download & install

1. Open the **[Releases](https://github.com/hassanaljerk/pomodoro/releases)** page.
2. Download the file matching your device's architecture from **Assets**:
   - `pomodoro-vX.Y.Z-arm64.apk` — modern 64-bit devices. **Pick this one** if unsure.
   - `pomodoro-vX.Y.Z-arm32.apk` — older 32-bit devices.
   - `SHA256SUMS.txt` — optional checksums, to verify before installing.
3. Android will ask permission to install from this source — allow it
   (Settings → Apps → the app → Install unknown apps).
4. Install and open.

**Requires:** Android MIN_ANDROID_PLACEHOLDER, `arm64-v8a` or `armeabi-v7a`.
There is no x86 build — build from source for emulators.

> **Before updating:** if `v0.1.0` is installed, uninstall it first. That build
> was debug-signed, and Android refuses an update signed with a different key
> (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`). Updates from `v0.1.1` onward install
> over each other.

**Why two files?** Each APK contains only its own architecture's native
libraries instead of one bundle carrying both, which roughly halves the download.
Android refuses to install the wrong one — grab the other file if that happens.

> Builds are signed with the app's release key (certificate `CN=Pomodoro`), not
> the debug key. Verify with `apksigner verify --print-certs <file>.apk` and
> `sha256sum -c SHA256SUMS.txt`.

### Build from source

```bash
git clone https://github.com/hassanaljerk/pomodoro.git
cd pomodoro

flutter pub get
flutter analyze
flutter test

flutter create --platforms=android --project-name pomodoro .
flutter build apk --release --split-per-abi
# → build/app/outputs/flutter-apk/app-arm64-v8a-release.apk   (64-bit)
# → build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk (32-bit)
```

`android/` is not committed (it holds a binary Gradle wrapper and is regenerated
from the Flutter template on every build), so app-level Android settings are
applied by `tool/configure_android.mjs`, which the workflow runs automatically.

### Release signing

CI reads the signing key from **GitHub Secrets**. No key material is stored in
the repository.

**1. Generate a keystore** (requires `keytool` from JDK 17):

```bash
bash tool/generate_keystore.sh          # creates upload-keystore.jks
```

**2. Add four repository secrets**
(`Settings → Secrets and variables → Actions → New repository secret`):

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | output of `base64 -w 0 upload-keystore.jks` (one line) |
| `ANDROID_KEYSTORE_PASSWORD` | the keystore password |
| `ANDROID_KEY_ALIAS` | key alias, default `upload` |
| `ANDROID_KEY_PASSWORD` | key password (usually the same) |

Or with the GitHub CLI:

```bash
base64 -w 0 upload-keystore.jks | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_KEYSTORE_PASSWORD --body "your-password"
gh secret set ANDROID_KEY_ALIAS --body "upload"
gh secret set ANDROID_KEY_PASSWORD --body "your-password"
```

**3. Build:** the workflow decodes the keystore to
`android/app/upload-keystore.jks`, writes `android/key.properties`, and builds a
signed APK. The *Verify APK signature* step prints the signing certificate and
raises a warning if the artifact is still debug-signed.

> ⚠️ **Back up the keystore and password.** Losing them means you can never
> update this app under the same `applicationId`. Never commit them —
> `*.jks`, `*.keystore` and `key.properties` are all in `.gitignore`.

### Cutting a release

```bash
# bump `version:` in pubspec.yaml first, then:
git tag v0.2.0
git push origin v0.2.0
```

The workflow builds and attaches the APK to the Releases page. You can also run
it manually from `Actions → Build & Release → Run workflow` (artifact only, no
release).

### Architecture

```
lib/
├── main.dart                 entry point (ProviderScope)
├── app.dart                  WidgetsApp root
├── core/design/              colour, 8pt spacing and type tokens
├── core/widgets/             pressable, panel, button, pill nav, text field,
│                             progress ring, path-drawn icons
└── features/
    ├── timer/                timer logic + UI
    ├── tasks/                task management
    ├── activity_log/         history + statistics
    └── settings/             preferences
```

Each feature is split into `data` (storage), `domain` (models and logic) and
`presentation` (screens and state). Business logic never imports Flutter widgets,
so the UI can be replaced.

**Stack:** Flutter with a UI built from the project's own design system (Material used for behaviour only, no Cupertino), Riverpod for state, `sqflite` for storage
(relational SQL suits daily aggregation and needs no code generation), and
`flutter_local_notifications` for phase-end alerts.

### Roadmap

See [`TASKS.md`](TASKS.md) — 18 ordered tasks, all complete. What remains is a
manual on-device check (notifications) and whatever comes next.

---

## License

MIT — see [LICENSE](LICENSE).
