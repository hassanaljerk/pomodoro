## QIMMAH v{{VERSION}}

مؤقت تركيز ومهام ومراجعة متباعدة، يعمل بالكامل على جهازك — بلا حساب، بلا
إعلانات، بلا إنترنت.

### أي ملف أنزّل؟

| الملف | لمن |
| --- | --- |
| `qimmah-v{{VERSION}}-arm64.apk` | أجهزة 64 بت (arm64-v8a) — **اختر هذا إن لم تكن متأكداً** |
| `qimmah-v{{VERSION}}-arm32.apk` | أجهزة 32 بت (armeabi-v7a) |
| `SHA256SUMS.txt` | بصمتا الملفين للتحقق قبل التثبيت |

الملفان موقّعان بمفتاح الإصدار نفسه (شهادة `CN=Pomodoro`)، ويحملان معرّف الحزمة
نفسه، لذا يُثبَّت هذا الإصدار فوق Pomodoro 0.3.0 ويحتفظ ببياناتك.

### الجديد في هذا الإصدار

- **المراجعة المتباعدة:** إكمال المهمة يسجّلها في جدول ١، ٣، ٧، ١٤، ٣٠ يومًا،
  وإتقان بعد المراجعة الخامسة. صف واحد لكل مهمة، بلا تكرار.
- **مؤقت مراجعة ذكي:** ٣٠٪ من زمن الدراسة الأصلي، بحد أدنى ٥ دقائق، قابل
  للتعديل.
- **تبويب المراجعة:** المستحق والآتي والمتقن، مع خط زمني للمراحل.
- **داخل المؤقت:** المراجعة طور تركيز بعلامة مراجعة؛ لا تتقدّم المرحلة إلا عند
  وصول العدّ إلى الصفر.
- **واجهة FocusFlow:** الصفحة البنفسجية المتدرجة، البطاقات البيضاء بحواف ٢٢، الأزرار المتدرجة، شريط التنقل العائم، وحلقة المؤقت ٢٥٠ — بالعربية والإنجليزية، فاتحة وداكنة.
- **هوية QIMMAH:** الاسم والشعار الرسمي كأيقونة تشغيل وشاشة بداية.
- المشاهد الثمانية عشر خرجت من التطبيق إلى حزمة تطوير مستقلة، ولم تُشحن في هذا
  الإصدار.

### التثبيت

1. نزّل الملف المناسب من قسم **Assets** أسفل الصفحة.
2. عند فتحه سيطلب أندرويد السماح بالتثبيت من هذا المصدر — اسمح به.
3. ثبّت وافتح التطبيق.

**المتطلبات:** Android {{MIN_ANDROID}}، معمارية `arm64-v8a` أو `armeabi-v7a`.
لا يوجد بناء x86 — للمحاكيات ابنِ من المصدر.

### التحقق (اختياري)

```bash
sha256sum -c SHA256SUMS.txt
apksigner verify --print-certs qimmah-v{{VERSION}}-arm64.apk
```

---

## English

A focus timer, task list and spaced-repetition review that runs entirely on
your device — no account, no ads, no network.

### Which file do I need?

| File | Device |
| --- | --- |
| `qimmah-v{{VERSION}}-arm64.apk` | 64-bit devices (arm64-v8a) — **pick this if unsure** |
| `qimmah-v{{VERSION}}-arm32.apk` | 32-bit devices (armeabi-v7a) |
| `SHA256SUMS.txt` | Checksums for both files |

Both are signed with the app's release key (certificate `CN=Pomodoro`) and keep
the same application id, so this release installs over Pomodoro 0.3.0 and keeps
your data.

### What is new

- **Spaced repetition:** completing a task schedules reviews at 1, 3, 7, 14 and
  30 days, with mastery after the fifth. One row per task, no duplicates.
- **Smart review timer:** 30% of the original study time, a five-minute floor,
  and adjustable.
- **Review tab:** due, upcoming and mastered, with a timeline of the stages.
- **Inside the timer:** a review is a focus phase carrying a review flag; the
  stage advances only when the countdown reaches zero.
- **The FocusFlow interface:** the lavender gradient page, white 22dp cards,
  gradient actions, the floating nav and the 250dp timer ring, in both
  languages and both brightnesses.
- **QIMMAH identity:** the name and the official logo as launcher icon and
  splash.
- The eighteen scenes moved out of the app into a separate development package
  and do not ship in this release.

### Install

1. Download the matching file from **Assets** below.
2. Allow Android to install from this source when asked.
3. Install and open.

**Requires:** Android {{MIN_ANDROID}}, `arm64-v8a` or `armeabi-v7a`. There is no
x86 build — build from source for emulators.

### Verify (optional)

```bash
sha256sum -c SHA256SUMS.txt
apksigner verify --print-certs qimmah-v{{VERSION}}-arm64.apk
```
