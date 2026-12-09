# جرد التأثيرات — Effects inventory

آخر تحديث: 2026-12-09. المصدر: `tool/generate_effect_docs.mjs`؛ لا تُحرَّر
هذه الصفحة يدويًا.

**العدد:** 18 مشهدًا قابلًا للاختيار + مشهد احتياطي واحد. جميعها محفوظة
بسلوكها الأصلي، وغير موصولة بتطبيق QIMMAH، وتصميمها البصري غير معتمد بعد.

| # | الاسم العربي | English | المعرّف | التوثيق |
| --- | --- | --- | --- | --- |
| 1 | الجليد الذائب | Melting ice | `melting_ice` | [توثيق](effects/01_melting_ice.md) |
| 2 | رحلة الشمس | Sun journey | `sun_journey` | [توثيق](effects/02_sun_journey.md) |
| 3 | الشمعة | Burning candle | `burning_candle` | [توثيق](effects/03_burning_candle.md) |
| 4 | النبتة | Growing plant | `growing_plant` | [توثيق](effects/04_growing_plant.md) |
| 5 | المد | Rising tide | `rising_tide` | [توثيق](effects/05_rising_tide.md) |
| 6 | ليل القمر | Moon night | `moon_night` | [توثيق](effects/06_moon_night.md) |
| 7 | انحسار المطر | Rain clearing | `rain_clearing` | [توثيق](effects/07_rain_clearing.md) |
| 8 | الساعة الرملية | Hourglass | `hourglass` | [توثيق](effects/08_hourglass.md) |
| 9 | القرية الثلجية | Snowy village | `snowy_village` | [توثيق](effects/09_snowy_village.md) |
| 10 | القهوة | Cooling coffee | `cooling_coffee` | [توثيق](effects/10_cooling_coffee.md) |
| 11 | الصاروخ | Rocket launch | `rocket_launch` | [توثيق](effects/11_rocket_launch.md) |
| 12 | تسلق الجبل | Mountain hike | `mountain_hike` | [توثيق](effects/12_mountain_hike.md) |
| 13 | اليراعات | Fireflies in a jar | `fireflies_jar` | [توثيق](effects/13_fireflies_jar.md) |
| 14 | الخط العربي | Calligraphy | `calligraphy` | [توثيق](effects/14_calligraphy.md) |
| 15 | الكسوف | Solar eclipse | `solar_eclipse` | [توثيق](effects/15_solar_eclipse.md) |
| 16 | القطار | Train journey | `train_journey` | [توثيق](effects/16_train_journey.md) |
| 17 | الشفق القطبي | Aurora | `aurora` | [توثيق](effects/17_aurora.md) |
| 18 | الكأس | Filling glass | `filling_glass` | [توثيق](effects/18_filling_glass.md) |
| — | المشهد الاحتياطي | Placeholder | `placeholder` | [توثيق](effects/00_placeholder.md) |

## حالات مشتركة

| البند | الحالة |
| --- | --- |
| الرسم | يعمل؛ كل مشهد يُرسم في اختبار الحزمة عند خمس قيم تقدّم، ثلاثة أطوار، سطوعين |
| الألوان | مشتقة من `SceneTokens` (حبر، لون طور، خلفية، سطح، باهت) |
| الاتجاه | معظم المشاهد محايدة؛ الشمس والقطار والخط والمدّ تحتاج قرار RTL |
| الحركة المخفّضة | تطبيق جزئي: `moon_night` يقرأ `reduceMotion` صراحة، والباقي يعتمد على إيقاف الـ ticker |
| الصور الذهبية | غير موجودة |
| الربط بالتطبيق | غير موجود؛ لا استيراد من التطبيق ولا إليه |
