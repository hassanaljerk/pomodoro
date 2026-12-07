## Pomodoro v{{VERSION}}

مؤقت بومودورو يعمل بالكامل على جهازك — بلا حساب، بلا إعلانات، بلا إنترنت.

### أي ملف أنزّل؟

| الملف | لمن |
| --- | --- |
| `pomodoro-v{{VERSION}}-arm64.apk` | أجهزة 64 بت (arm64-v8a) — **اختر هذا إن لم تكن متأكداً** |
| `pomodoro-v{{VERSION}}-arm32.apk` | أجهزة 32 بت (armeabi-v7a) |
| `SHA256SUMS.txt` | بصمتا الملفين للتحقق قبل التثبيت |

الملفان موقّعان بمفتاح الإصدار نفسه (شهادة `CN=Pomodoro`).

### التثبيت

1. نزّل الملف المناسب من قسم **Assets** أسفل الصفحة.
2. عند فتحه سيطلب أندرويد السماح بالتثبيت من هذا المصدر — اسمح به.
3. ثبّت وافتح التطبيق.

> **قبل التحديث:** إن كان لديك `v0.1.0` مثبّتاً فأزله أولاً — ذاك الإصدار كان
> موقّعاً بمفتاح debug، وأندرويد يرفض التحديث فوق توقيع مختلف. التحديثات من
> `v0.1.1` فما بعد تُثبّت فوق بعضها.

**المتطلبات:** Android {{MIN_ANDROID}}، معمارية `arm64-v8a` أو `armeabi-v7a`.
لا يوجد بناء x86 — للمحاكيات ابنِ من المصدر.

### التحقق (اختياري)

```bash
sha256sum -c SHA256SUMS.txt
apksigner verify --print-certs pomodoro-v{{VERSION}}-arm64.apk
```

---

## English

A Pomodoro timer that runs entirely on your device — no account, no ads, no
network.

### Which file do I need?

| File | Device |
| --- | --- |
| `pomodoro-v{{VERSION}}-arm64.apk` | 64-bit devices (arm64-v8a) — **pick this if unsure** |
| `pomodoro-v{{VERSION}}-arm32.apk` | 32-bit devices (armeabi-v7a) |
| `SHA256SUMS.txt` | Checksums for both files |

Both are signed with the app's release key (certificate `CN=Pomodoro`).

### Install

1. Download the matching file from **Assets** below.
2. Allow Android to install from this source when asked.
3. Install and open.

> **Before updating:** if `v0.1.0` is installed, uninstall it first — that build
> was debug-signed and Android refuses an update signed with a different key.
> Updates from `v0.1.1` onward install over each other.

**Requires:** Android {{MIN_ANDROID}}, `arm64-v8a` or `armeabi-v7a`. There is no
x86 build — build from source for emulators.

### Verify (optional)

```bash
sha256sum -c SHA256SUMS.txt
apksigner verify --print-certs pomodoro-v{{VERSION}}-arm64.apk
```
