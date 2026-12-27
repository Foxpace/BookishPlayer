import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bookish_player/features/importing/repos/implementations/iso_bmff_m4b_chapter_parser.dart';
import 'package:bookish_player/features/library/models/library_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Iso bmff m4b chapter parser', () {
    test('Given the iso bmff m4b chapter parser, When its behavior is exercised, Then parses embedded chpl chapters without reading media payloads', () async {
      // GIVEN
      final temporary = await Directory.systemTemp.createTemp(
        'bookish_m4b_test_',
      );
      // WHEN
      final file = File('${temporary.path}/sample.m4b');
      // THEN
      try {
        final chapterPayload = <int>[
          0, 0, 0, 0, // version and flags
          0, 0, 0, 0, // reserved
          2,
          ..._u64(0),
          ..._title('Opening'),
          ..._u64(900 * 10000000),
          ..._title('The Journey'),
        ];
        final bytes = _box('moov', _box('udta', _box('chpl', chapterPayload)));
        await file.writeAsBytes(bytes);

        final chapters = await IsoBmffM4bChapterParser().parse(file.path);

        expect(chapters, hasLength(2));
        expect(chapters.first.title, 'Opening');
        expect(chapters.first.startMs, 0);
        expect(chapters.last.title, 'The Journey');
        expect(chapters.last.startMs, 900000);
      } finally {
        await temporary.delete(recursive: true);
      }
    });

    test('Given the iso bmff m4b chapter parser, When its behavior is exercised, Then ignores non-M4B files', () async {
      // THEN
      expect(
        await IsoBmffM4bChapterParser().parse('/does/not/exist.mp3'),
        isEmpty,
      );
    });

    test('Given the iso bmff m4b chapter parser, When its behavior is exercised, Then uses the custom ID3 CHAP fallback for MP3 chapters', () async {
      // GIVEN
      final temporary = await Directory.systemTemp.createTemp(
        'bookish_id3_chapter_test_',
      );
      // WHEN
      final file = File('${temporary.path}/sample.mp3');
      // THEN
      try {
        final titlePayload = [0, ...latin1.encode('Opening')];
        final titleFrame = [
          ...ascii.encode('TIT2'),
          ..._u32(titlePayload.length),
          0,
          0,
          ...titlePayload,
        ];
        final chapterPayload = [
          ...ascii.encode('chapter-1'),
          0,
          ..._u32(12000),
          ..._u32(30000),
          ..._u32(0xffffffff),
          ..._u32(0xffffffff),
          ...titleFrame,
        ];
        final chapterFrame = [
          ...ascii.encode('CHAP'),
          ..._u32(chapterPayload.length),
          0,
          0,
          ...chapterPayload,
        ];
        await file.writeAsBytes([
          ...ascii.encode('ID3'),
          3,
          0,
          0,
          ..._synchsafe(chapterFrame.length),
          ...chapterFrame,
        ]);

        final report = await IsoBmffM4bChapterParser().analyze(file.path);

        expect(report.chapters, [
          const AudioChapter(title: 'Opening', startMs: 12000),
        ]);
        expect(
          report.diagnostics,
          contains('Custom metadata fallback found 1 chapters.'),
        );
      } finally {
        await temporary.delete(recursive: true);
      }
    });

    test('Given an M4B with a QuickTime text track, When analyzed, Then all chapters retain their titles and start times in order', () async {
      // GIVEN
      // Silent AAC with only QuickTime chapters (FFmpeg -movflags +disable_chpl).
      const sample = 'test/assets/quicktime_chapters.m4b';

      // WHEN
      final report = await IsoBmffM4bChapterParser().analyze(sample);

      // THEN
      expect(report.warnings, isEmpty);
      expect(
        report.diagnostics,
        contains('Native ISO-BMFF parser found 21 chapters.'),
      );
      expect(report.chapters, const [
        AudioChapter(title: 'The Map', startMs: 0),
        AudioChapter(title: 'A Missing Key', startMs: 3017),
        AudioChapter(title: 'At the Station', startMs: 6000),
        AudioChapter(title: 'The Last Train', startMs: 9500),
        AudioChapter(title: 'Northbound', startMs: 12000),
        AudioChapter(title: 'Into the Woods', startMs: 15000),
        AudioChapter(title: 'A Light', startMs: 18000),
        AudioChapter(title: 'The Bridge', startMs: 21000),
        AudioChapter(title: 'Rain', startMs: 24500),
        AudioChapter(title: 'The Inn', startMs: 27000),
        AudioChapter(title: 'Café at Dawn', startMs: 30000),
        AudioChapter(title: 'A Letter', startMs: 33000),
        AudioChapter(title: 'The River', startMs: 36000),
        AudioChapter(title: 'Crossing', startMs: 39000),
        AudioChapter(title: 'A Narrow Path', startMs: 42000),
        AudioChapter(title: 'The Gate', startMs: 45000),
        AudioChapter(title: 'Footprints', startMs: 48000),
        AudioChapter(title: 'The Tower', startMs: 51000),
        AudioChapter(title: 'An Open Door', startMs: 54000),
        AudioChapter(title: 'The Lost Room', startMs: 57000),
        AudioChapter(title: 'Home', startMs: 60016),
      ]);
    });
  });
}

List<int> _title(String value) {
  final bytes = utf8.encode(value);
  return [bytes.length, ...bytes];
}

List<int> _box(String type, List<int> payload) => [
  ..._u32(payload.length + 8),
  ...ascii.encode(type),
  ...payload,
];

List<int> _u32(int value) {
  final data = ByteData(4)..setUint32(0, value);
  return data.buffer.asUint8List();
}

List<int> _u64(int value) {
  final data = ByteData(8)..setUint64(0, value);
  return data.buffer.asUint8List();
}

List<int> _synchsafe(int value) => [
  (value >> 21) & 0x7f,
  (value >> 14) & 0x7f,
  (value >> 7) & 0x7f,
  value & 0x7f,
];
