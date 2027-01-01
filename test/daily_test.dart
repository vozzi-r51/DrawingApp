import 'package:flutter_test/flutter_test.dart';
import 'package:kids_drawing/app_state.dart';
import 'package:kids_drawing/daily.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group("today's job", () {
    test('is the same all day and changes from day to day', () {
      final morning = dailyTaskFor(DateTime(2027, 3, 9, 6));
      final night = dailyTaskFor(DateTime(2027, 3, 9, 23, 59));
      expect(morning.titleEn, night.titleEn);
      expect(morning.kind, night.kind);

      final sections = <String>{};
      for (var day = 1; day <= 14; day++) {
        sections.add(dailyTaskFor(DateTime(2027, 3, day)).section);
      }
      expect(sections.length, greaterThanOrEqualTo(3),
          reason: 'the job should move around the app over two weeks');
    });

    test('every day of a whole year has a real, bilingual task', () {
      for (var day = 0; day < 365; day++) {
        final date = DateTime(2027, 1, 1).add(Duration(days: day));
        final task = dailyTaskFor(date);
        expect(task.titleEn.trim(), isNotEmpty, reason: '$date');
        expect(task.titleUr.trim(), isNotEmpty, reason: '$date');
        expect(task.hintEn.trim(), isNotEmpty, reason: '$date');
        expect(task.hintUr.trim(), isNotEmpty, reason: '$date');
        expect(task.emoji.trim(), isNotEmpty, reason: '$date');
        expect(
          ['designs', 'stories', 'skills', 'games', 'draw'],
          contains(task.section),
        );
        if (task.kind == 'page') {
          expect(task.page, isNotNull);
          expect(task.page!.titleEn.trim(), isNotEmpty);
        }
      }
    });

    test('the streak counts up and starting counts as finishing', () async {
      SharedPreferences.setMockInitialValues({});
      await ProgressStore.instance.load();
      final store = ProgressStore.instance;
      store.dailyDate = null;
      store.dailyStreak = 0;

      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await store.completeDaily(yesterday);
      expect(store.dailyStreak, 1);
      expect(store.dailyDoneToday, isFalse);

      await store.completeDaily();
      expect(store.dailyDoneToday, isTrue);
      expect(store.dailyStreak, 2);

      // Finishing twice in one day must not inflate the streak.
      await store.completeDaily();
      expect(store.dailyStreak, 2);
    });
  });
}
