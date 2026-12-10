# QIMMAH · قمة

<p align="center">
  <b>مؤقت تركيز، مهام، ومراجعة متباعدة — كل شيء على جهازك، بلا حساب ولا إعلانات.</b><br>
  <b>A focus timer, a task list and spaced repetition — local-first, no account, no ads.</b>
</p>

<p align="center">
  <a href="https://github.com/hassanaljerk/pomodoro/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/hassanaljerk/pomodoro?label=release"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-custom%20UI-02569B">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-green">
  <img alt="Status" src="https://img.shields.io/badge/status-0.4.0-blue">
</p>

---

## العربية

### الفكرة

QIMMAH (قمة) تطبيق واحد لثلاث حاجات مترابطة: أن تركّز، أن تعرف ما عليك
فعله، وأن تعود إلى ما تعلّمته قبل أن تنساه. كل شيء يعمل على الجهاز: لا حساب،
لا إعلانات، لا شبكة. الجلسات والمهام والمراجعات في قاعدة SQLite محلية،
والإعدادات في تخزين الجهاز.

### المميزات

| الميزة | الوصف | الحالة |
| --- | --- | --- |
| مؤقت التركيز | ٢٥ دقيقة تركيز، ٥ راحة قصيرة، ١٥ راحة طويلة بعد كل ٤ جلسات. تشغيل، إيقاف، استئناف، إعادة ضبط، تخطي | ✅ |
| مدة قابلة للتعديل | أطوال الجلسات والفواصل من شاشة الإعدادات | ✅ |
| المهام | إضافة، تعديل، إكمال، حذف، جدولة يوم ووقت ومدة، وربط مهمة بالجلسة | ✅ |
| **المراجعة المتباعدة** | عند إكمال مهمة تُسجَّل تلقائيًا في جدول: ١، ٣، ٧، ١٤، ٣٠ يومًا، ثم إتقان بعد المراجعة الخامسة. صف واحد لكل مهمة، فلا تتكرر ولا تُنشئ مهمة ثانية | ✅ |
| **مؤقت مراجعة ذكي** | ٣٠٪ من زمن الدراسة الأصلي، بحد أدنى ٥ دقائق، وقابل للتعديل من ٥ إلى ٩٠ | ✅ |
| **المراجعة داخل المؤقت** | زر «ابدأ المراجعة» يسلّم المؤقت طور تركيز بعلامة مراجعة ومرحلة؛ لا تتقدّم المرحلة إلا إذا وصل العدّ إلى الصفر | ✅ |
| **خط زمني للمراجعة** | في تبويب المراجعة: الإكمال، ثم المراحل الخمس، ثم الإتقان، مع حالة كل خطوة | ✅ |
| مهام اليوم | شريط «مراجعات مستحقة» داخل تبويب مهام اليوم، دون إنشاء مهمة منفصلة | ✅ |
| سجل النشاط | كل جلسة مكتملة (النوع، المدة، البداية والنهاية، المهمة)، مع فصل جلسات المراجعة عن التركيز | ✅ |
| إحصائيات | دقائق اليوم، إجمالي الجلسات، أفضل يوم، السلسلة، ومخطط ٧ أيام بخط قياسي | ✅ |
| إشعارات | إشعار عند انتهاء الطور، وعدّاد صامت في شريط الإشعارات أثناء العمل، مع طلب إذن أندرويد ١٣+ | ✅ (يحتاج تحققًا على الجهاز) |
| عربي وإنجليزي | كل نص ظاهر مترجم، مع RTL كامل. الأرقام تبقى LTR وجدولية | ✅ |
| فاتح وداكن | وضعان كاملان يتبعان النظام أو يُختاران، مع انتقال ناعم للون الطور | ✅ |
| خمس سمات | Industrial (هوية QIMMAH وواجهة FocusFlow)، Paper، Glass، Neon، Block | ✅ |
| استعادة المؤقت | إن أُغلق التطبيق تُستعاد الجلسة من وقت انتهائها، وتُسجَّل مرة واحدة إن انتهت أثناء الإغلاق | ✅ |
| مسح البيانات | «مسح كل البيانات» بعد تأكيد: المهام والجلسات والمراجعات والإعدادات، مع إبقاء اللغة | ✅ |
| هوية QIMMAH | الشعار الرسمي ١٠٨٠×١٠٨٠ كما هو: أيقونة تشغيل (adaptive)، أيقونة مستديرة، شاشة بداية، وشعار صغير في «حول» | ✅ |

> **ملاحظة صريحة:** هذه نسخة `0.4.0`. التحقق المتاح هو CI: `flutter analyze` ثم
> `flutter test` ثم بناء APK موقّع. لا يوجد جهاز أندرويد في بيئة التطوير، لذا
> **لم** يُختبر ظهور الإشعار وطلب الإذن، ولا إحساس الحركة على ٦٠ هرتز. لا تدّعي
> هذه الصفحة غير ذلك.

### ما الجديد في 0.4.0

- دمج منطق Pomodoro العامل (المؤقت، المهام، الجلسات، السجل) مع واجهة FocusFlow.
- نظام مراجعة متباعدة كامل: جدول `reviews`، تسجيل تلقائي، منع تكرار، إتقان.
- طور مراجعة داخل المؤقت نفسه، لا مؤقت ثانٍ.
- تبويب رابع «المراجعة»، وشريط تنقل بأربعة أقسام: الرئيسية، المهام، المراجعة، السجل.
- هوية QIMMAH: الاسم، الشعار، الأيقونة، شاشة البداية، وألوان السمة الافتراضية.
- واجهة FocusFlow كما في مستودعها: خلفية بنفسجية متدرجة، بطاقات بيضاء بحواف ٢٢، أزرار متدرجة، شريط تنقل عائم وحلقة مؤقت ٢٥٠.
- عزل المشاهد الثمانية عشر في حزمة `visual_effects/` بدل شحنها داخل التطبيق.

### التحميل والتثبيت

1. افتح صفحة **[Releases](https://github.com/hassanaljerk/pomodoro/releases)**.
2. نزّل الملف المناسب من **Assets**:
   - `qimmah-vX.Y.Z-arm64.apk` — أجهزة ٦٤ بت. **اختر هذا** إن لم تكن متأكدًا.
   - `qimmah-vX.Y.Z-arm32.apk` — أجهزة ٣٢ بت.
   - `SHA256SUMS.txt` — بصمة الملفين للتحقق.
3. اسمح لأندرويد بالتثبيت من هذا المصدر عند الطلب.
4. ثبّت وافتح.

**المتطلبات:** أندرويد ٧.٠ (API 24)، `arm64-v8a` أو `armeabi-v7a`. لا يوجد
بناء x86.

> **الاسم والحزمة:** الاسم الظاهر تغيّر إلى QIMMAH، لكن معرّف الحزمة بقي كما هو
> (`com.aljerk.pomodoro`) والتوقيع لم يتغيّر، لذلك **يُثبَّت 0.4.0 فوق Pomodoro
> 0.3.0** ويحتفظ ببياناتك. الشهادة ما زالت `CN=Pomodoro`؛ تغييرها كان سيمنع
> التحديث فوق النسخ المثبّتة.

### البناء من المصدر

```bash
git clone https://github.com/hassanaljerk/pomodoro.git
cd pomodoro

flutter pub get
flutter analyze
flutter test

node tool/branding/generate_branding.mjs          # أيقونة + splash من الشعار الرسمي
flutter create --platforms=android --project-name pomodoro .
node tool/configure_android.mjs                   # الاسم، الصلاحيات، التوقيع، التصغير
flutter build apk --release --split-per-abi
```

مجلد `android/` غير محفوظ في المستودع (يُعاد توليده من قالب Flutter في كل
بناء)، وكل إعداداته تُطبَّق من `tool/configure_android.mjs`، وهو ما يفعله
الـ workflow تلقائيًا.

### الهوية والشعار

- **النسخة الرئيسية:** `branding/original/qimmah_logo_1080.png` — ١٠٨٠×١٠٨٠،
  للقراءة فقط، ولا يُعاد رسمها أو قصّها.
- **التوليد:** `tool/branding/generate_branding.mjs` ينتج مقاسات الأيقونة
  (48–192)، وطبقة الـ adaptive foreground (432 بكسل)، وشاشة البداية (512)،
  وأيقونة المتجر (512)، وملفات `res/` اللازمة.
- **التركيب:** `tool/configure_android.mjs` ينسخ `branding/android/res` إلى
  مشروع أندرويد، ويستخدم `@string/app_name` (عربي/إنجليزي)، ويضيف `roundIcon`.
- **شاشة البداية:** `windowSplashScreenAnimatedIcon` على API 31+، و
  `launch_background` لما قبله.

### التوقيع الرسمي

البناء في GitHub Actions يقرأ المفتاح من **GitHub Secrets**، ولا يوجد أي مفتاح
داخل المستودع. الأسرار الأربعة: `ANDROID_KEYSTORE_BASE64`،
`ANDROID_KEYSTORE_PASSWORD`، `ANDROID_KEY_ALIAS`، `ANDROID_KEY_PASSWORD`.
بدونها يُبنى APK بمفتاح debug حتى تعمل النسخ المتفرّعة.

> ⚠️ **احتفظ بالمفتاح وكلمة مروره.** فقدانه يعني عدم القدرة على تحديث التطبيق
> بنفس `applicationId` أبدًا. `*.jks` و `*.keystore` و `*.p12` و
> `key.properties` مستثناة في `.gitignore`.

### إصدار نسخة جديدة

```bash
# ارفع version في pubspec.yaml و AppConstants.appVersion ثم:
git tag v0.4.0
git push origin v0.4.0
```

الوسم ينشر Release؛ التشغيل اليدوي من `Actions → Build & Release → Run
workflow` ينتج artifact فقط.

### البنية

```
lib/
├── main.dart                  نقطة الدخول (ProviderScope)
├── app.dart                   الجذر، السمة، اللغة، الاتجاه
├── core/                      الثوابت، الساعة، قاعدة البيانات، الإشعارات، التصميم
└── features/
    ├── timer/                 محرك خالص + متحكم + القرص
    ├── tasks/                 المهام والجدولة
    ├── review/                الجدول، التخزين، المتحكم، الشاشة
    ├── activity_log/          السجل والإحصائيات
    ├── settings/              الإعدادات والسمات ومسح البيانات
    └── shell/                 أربعة تبويبات وشريط سفلي

visual_effects/                حزمة مستقلة: 18 مشهدًا معزولًا (غير مشحونة)
branding/                      الشعار الرسمي والأصول المولّدة
tool/                          توليد الترجمة، إعداد أندرويد، توليد الهوية
design_source/focusflow/       مرجع التصميم الأصلي (غير مُترجم)
```

كل ميزة مقسّمة إلى `data` و`domain` و`presentation`، ومنطق العمل لا يستورد
`flutter/material.dart`. الحالة عبر Riverpod 2 بلا توليد كود، والتخزين
`sqflite`، والإشعارات `flutter_local_notifications`.

### المشاهد الثمانية عشر

كانت داخل التطبيق، والآن في [`visual_effects/`](visual_effects/) كحزمة مستقلة
بلا اعتماد على التطبيق. **لا تُشحن مع 0.4.0** ولا يوجد منتقي مشاهد؛ السبب أن
تصميمها البصري لم يكتمل. كل مشهد موثّق على حدة في
[`visual_effects/documentation/effects/`](visual_effects/documentation/effects/)،
والجرد في [`inventory.md`](visual_effects/documentation/inventory.md).

---

## English

### The idea

QIMMAH is one app for three connected things: focus, know what to do, and come
back to what you learned before it fades. Everything runs on the device — no
account, no ads, no network. Sessions, tasks and reviews live in a local SQLite
database; settings live in device storage.

### Features

| Feature | Description | Status |
| --- | --- | --- |
| Focus timer | 25 min focus, 5 min short break, 15 min long break after 4 sessions. Start, pause, resume, reset, skip | ✅ |
| Configurable durations | Session and break lengths in Settings | ✅ |
| Tasks | Add, edit, complete, delete, schedule a day/time/length, link a task to a session | ✅ |
| **Spaced repetition** | Completing a task enrolls it automatically: 1, 3, 7, 14, 30 days, mastered after the fifth review. One row per task — no duplicates, no second task | ✅ |
| **Smart review timer** | 30% of the original study time, five-minute floor, adjustable 5–90 | ✅ |
| **Review inside the timer** | "Start review" hands the existing timer a focus phase carrying a review flag and stage; the stage advances only when the countdown reaches zero | ✅ |
| **Review timeline** | In the Review tab: completion, the five stages, mastery, each with its state | ✅ |
| Today's reviews | A "reviews due" strip inside Today, without creating a second task | ✅ |
| Activity log | Every completed session (type, duration, start/end, task), with reviews counted separately from focus | ✅ |
| Stats | Today's minutes, all-time sessions, best day, streak, 7-day chart with a record line | ✅ |
| Notifications | Phase-end alert and a silent ongoing countdown, with the Android 13+ permission prompt | ✅ (needs an on-device check) |
| Arabic + English | Every visible string localised, full RTL; digits stay LTR and tabular | ✅ |
| Light + dark | Two complete modes, following the system or chosen by hand | ✅ |
| Five skins | Industrial (the QIMMAH identity), Paper, Glass, Neon, Block | ✅ |
| Timer that survives | A closed app restores the phase from its end instant; a phase that ended while closed is logged once | ✅ |
| Reset all data | Confirmed wipe of tasks, sessions, reviews and settings, keeping the language | ✅ |
| QIMMAH identity | The official 1080×1080 logo, unchanged: adaptive launcher icon, round icon, splash | ✅ |

> **Honest note:** this is `0.4.0`. The only
> verification available is CI: `flutter analyze`, `flutter test`, then a signed
> APK build. There is no Android device in the development environment, so the
> notification, its permission prompt and how the motion feels at 60 Hz have
> **not** been checked. This page does not claim otherwise.

### What is new in 0.4.0

- The working Pomodoro logic (timer, tasks, sessions, history) merged into the
  FocusFlow interface.
- A complete spaced-repetition system: a `reviews` table, automatic enrolment,
  duplicate protection, mastery.
- Review mode inside the existing timer, not a second timer.
- A fourth tab, Review, and a four-section nav: Home, Tasks, Review, History.
- The QIMMAH identity: name, logo, launcher icon, splash, default skin colours.
- The FocusFlow interface as its repository draws it: lavender gradient page,
  white 22dp cards, gradient buttons, a floating nav and the 250dp timer ring.
- The eighteen scenes isolated into `visual_effects/` instead of shipping.

### Download & install

1. Open the **[Releases](https://github.com/hassanaljerk/pomodoro/releases)** page.
2. Download from **Assets**:
   - `qimmah-vX.Y.Z-arm64.apk` — 64-bit devices. **Pick this** if unsure.
   - `qimmah-vX.Y.Z-arm32.apk` — 32-bit devices.
   - `SHA256SUMS.txt` — checksums for both.
3. Allow Android to install from this source when asked.
4. Install and open.

**Requires:** Android 7.0 (API 24), `arm64-v8a` or `armeabi-v7a`. There is no
x86 build.

> **Name and package:** the visible name is now QIMMAH, but the application id
> is unchanged (`com.aljerk.pomodoro`) and so is the signing key, so **0.4.0
> installs over Pomodoro 0.3.0** and keeps your data. The certificate still
> reads `CN=Pomodoro`; changing it would block updates over installed builds.

### Build from source

```bash
git clone https://github.com/hassanaljerk/pomodoro.git
cd pomodoro

flutter pub get
flutter analyze
flutter test

node tool/branding/generate_branding.mjs
flutter create --platforms=android --project-name pomodoro .
node tool/configure_android.mjs
flutter build apk --release --split-per-abi
```

`android/` is not committed; it is regenerated from the Flutter template on
every build, and `tool/configure_android.mjs` applies the label, permissions,
signing config and shrinking rules. The workflow does the same.

### Identity and logo

- **Master:** `branding/original/qimmah_logo_1080.png` — 1080×1080, read-only,
  never redrawn or cropped.
- **Generated:** `tool/branding/generate_branding.mjs` emits launcher sizes
  48–192, the 432 px adaptive foreground, the 512 px splash, the 512 px store
  icon and the required `res/` files.
- **Applied:** `tool/configure_android.mjs` copies `branding/android/res` into
  the Android project, uses `@string/app_name` (Arabic/English) and adds
  `roundIcon`.
- **Splash:** `windowSplashScreenAnimatedIcon` on API 31+, `launch_background`
  below it.

### Release signing

CI reads the key from **GitHub Secrets**; no key material is stored in the
repository. The four secrets are `ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD`.
Without them the APK is debug-signed so forks still build.

> ⚠️ **Back up the keystore and password.** Losing them means never updating
> under the same `applicationId` again. `*.jks`, `*.keystore`, `*.p12` and
> `key.properties` are gitignored.

### Cutting a release

```bash
# bump version in pubspec.yaml and AppConstants.appVersion, then:
git tag v0.4.0
git push origin v0.4.0
```

A tag publishes a release; `workflow_dispatch` produces an artifact only.

### Architecture

```
lib/
├── main.dart                 entry point (ProviderScope)
├── app.dart                  root: theme, locale, direction
├── core/                     constants, clock, database, notifications, design
└── features/
    ├── timer/                pure engine + controller + FocusFlow ring
    ├── tasks/                tasks and scheduling
    ├── review/               schedule, storage, controller, screen
    ├── activity_log/         history and statistics
    ├── settings/             preferences, skins, reset
    └── shell/                four tabs and the floating FocusFlow bar

visual_effects/               separate package: 18 isolated scenes (not shipped)
branding/                     the official logo and generated assets
tool/                         l10n generator, Android config, branding
design_source/focusflow/      the original design reference (not compiled)
```

Each feature is split into `data`, `domain` and `presentation`; business logic
never imports `flutter/material.dart`. State is Riverpod 2 without codegen,
storage is `sqflite`, notifications use `flutter_local_notifications`.

### The eighteen scenes

They used to live in the app and now live in
[`visual_effects/`](visual_effects/) as a standalone package with no dependency
on the app. **They do not ship in 0.4.0** and there is no scene picker; their
visual design is unfinished. Each scene is documented on its own in
[`visual_effects/documentation/effects/`](visual_effects/documentation/effects/),
with the inventory in [`inventory.md`](visual_effects/documentation/inventory.md).

---

## License

MIT — see [LICENSE](LICENSE).
