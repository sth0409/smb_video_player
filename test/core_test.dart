import 'package:flutter_test/flutter_test.dart';
import 'package:smb_video_player/core/natural_sort.dart';
import 'package:smb_video_player/core/video_extensions.dart';

void main() {
  group('naturalCompare', () {
    test('sorts plain numbers naturally', () {
      final values = ['10.mp4', '1.mp4', '2.mp4']..sort(naturalCompare);
      expect(values, ['1.mp4', '2.mp4', '10.mp4']);
    });

    test('sorts season episode names naturally', () {
      final values = ['S01E10.mkv', 'S01E01.mkv', 'S01E02.mkv']
        ..sort(naturalCompare);
      expect(values, ['S01E01.mkv', 'S01E02.mkv', 'S01E10.mkv']);
    });

    test('sorts chinese episode names naturally', () {
      final values = ['第12集.mkv', '第1集.mkv', '第2集.mkv']..sort(naturalCompare);
      expect(values, ['第1集.mkv', '第2集.mkv', '第12集.mkv']);
    });
  });

  group('isVideoFile', () {
    test('accepts MVP video extensions case-insensitively', () {
      expect(isVideoFile('movie.MP4'), isTrue);
      expect(isVideoFile('episode.mkv'), isTrue);
      expect(isVideoFile('subtitle.srt'), isFalse);
    });
  });
}
