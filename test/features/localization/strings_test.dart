import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/l10n/l10n.dart';

void main() {
  group('Arabic', () {
    final AppLocalizations ar = AppLocalizations.forLocale(const Locale('ar'));

    test('uses the six plural categories', () {
      expect(ar.sessionsCount(0), 'لا جلسات');
      expect(ar.sessionsCount(1), 'جلسة واحدة');
      expect(ar.sessionsCount(2), 'جلستان');
      expect(ar.sessionsCount(3), '3 جلسات');
      expect(ar.sessionsCount(11), '11 جلسة');
      expect(ar.sessionsCount(100), '100 جلسة');
    });

    test('minutes and streaks read naturally', () {
      expect(ar.minutesCount(2), 'دقيقتان');
      expect(ar.minutesCount(5), '5 دقائق');
      expect(ar.minutesCount(25), '25 دقيقة');
      expect(ar.streakDays(1), 'يوم واحد');
      expect(ar.streakDays(3), '3 أيام');
      expect(ar.openTasks(2), 'مهمتان مفتوحتان');
    });

    test('the required terms match the brief', () {
      expect(ar.home, 'الرئيسية');
      expect(ar.timer, 'المؤقت');
      expect(ar.tasks, 'المهام');
      expect(ar.review, 'المراجعة');
      expect(ar.history, 'السجل');
      expect(ar.focus, 'تركيز');
      expect(ar.start, 'ابدأ');
      expect(ar.noTaskSelected, 'لا توجد مهمة محددة');
      expect(ar.whatFocusing, 'على ماذا ستركّز؟');
      expect(ar.yourFocusHistory, 'سجل تركيزك');
      expect(ar.personalRecord, 'الرقم القياسي');
      expect(ar.reduceMotion, 'تقليل الحركة');
    });
  });

  group('English', () {
    final AppLocalizations en = AppLocalizations.forLocale(const Locale('en'));

    test('the four tabs are named', () {
      expect(en.home, 'Home');
      expect(en.tasks, 'Tasks');
      expect(en.review, 'Review');
      expect(en.history, 'History');
    });

    test('keeps singular and plural apart', () {
      expect(en.sessionsCount(0), 'No sessions');
      expect(en.sessionsCount(1), '1 session');
      expect(en.sessionsCount(4), '4 sessions');
      expect(en.minutesCount(1), '1 minute');
      expect(en.streakDays(0), 'No streak yet');
    });
  });

  test('language resolution falls back to English', () {
    expect(resolveLocale(AppLanguage.arabic).languageCode, 'ar');
    expect(resolveLocale(AppLanguage.english).languageCode, 'en');
    expect(
      resolveLocale(AppLanguage.system).languageCode,
      isIn(<String>['en', 'ar']),
    );
  });
}
