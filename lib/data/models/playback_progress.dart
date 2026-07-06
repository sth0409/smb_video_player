import 'package:hive/hive.dart';

class PlaybackProgress extends HiveObject {
  PlaybackProgress({
    required this.videoId,
    required this.positionMs,
    required this.durationMs,
    required this.completed,
    this.lastPlayedAt,
  });

  String videoId;
  int positionMs;
  int durationMs;
  bool completed;
  DateTime? lastPlayedAt;
}

class PlaybackProgressAdapter extends TypeAdapter<PlaybackProgress> {
  @override
  final int typeId = 3;

  @override
  PlaybackProgress read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final length = reader.readByte();
    for (var i = 0; i < length; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return PlaybackProgress(
      videoId: fields[0] as String,
      positionMs: fields[1] as int,
      durationMs: fields[2] as int,
      completed: fields[3] as bool,
      lastPlayedAt: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, PlaybackProgress obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.videoId)
      ..writeByte(1)
      ..write(obj.positionMs)
      ..writeByte(2)
      ..write(obj.durationMs)
      ..writeByte(3)
      ..write(obj.completed)
      ..writeByte(4)
      ..write(obj.lastPlayedAt);
  }
}
