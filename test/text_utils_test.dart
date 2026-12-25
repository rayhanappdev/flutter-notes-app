import 'package:flutter_notes_app/utils/text_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextUtils', () {
    test('wordCount handles empty and multi-space text', () {
      expect(TextUtils.wordCount(''), 0);
      expect(TextUtils.wordCount('  hello   world  '), 2);
      expect(TextUtils.wordCount('এক দুই তিন'), 3);
    });

    test('readingMinutes rounds up with a minimum of 1', () {
      expect(TextUtils.readingMinutes(''), 0);
      expect(TextUtils.readingMinutes('hello'), 1);
      expect(TextUtils.readingMinutes(List.filled(401, 'word').join(' ')), 3);
    });

    test('extractTags finds, lower-cases and de-duplicates hashtags', () {
      expect(
        TextUtils.extractTags('Study #Exam and #exam plus #bazar-list'),
        ['bazar-list', 'exam'],
      );
      expect(TextUtils.extractTags('no tags here'), isEmpty);
    });

    test('normaliseTag strips hash and spaces', () {
      expect(TextUtils.normaliseTag('  #Office Work '), 'office-work');
      expect(TextUtils.normaliseTag('Exam'), 'exam');
    });

    test('preview flattens whitespace and truncates', () {
      expect(TextUtils.preview('a\n\nb'), 'a b');
      expect(TextUtils.preview('x' * 200, maxChars: 10), '${'x' * 10}…');
    });

    test('matchesQuery is case-insensitive', () {
      expect(TextUtils.matchesQuery('Dhaka Bazar', 'bazar'), isTrue);
      expect(TextUtils.matchesQuery('Dhaka', ''), isTrue);
      expect(TextUtils.matchesQuery('Dhaka', 'khulna'), isFalse);
    });
  });
}
