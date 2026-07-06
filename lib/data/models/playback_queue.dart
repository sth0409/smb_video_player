import 'package:hive/hive.dart';

class PlaybackQueue extends HiveObject {
  PlaybackQueue({
    required this.id,
    required this.name,
    required this.videoIds,
    required this.currentIndex,
    this.updatedAt,
  });

  String id;
  String name;
  List<String> videoIds;
  int currentIndex;
  DateTime? updatedAt;
}

class PlaybackQueueAdapter extends TypeAdapter<PlaybackQueue> {
  @override
  final int typeId = 4;

  @override
  PlaybackQueue read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final length = reader.readByte();
    for (var i = 0; i < length; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return PlaybackQueue(
      id: fields[0] as String,
      name: fields[1] as String,
      videoIds: (fields[2] as List).cast<String>(),
      currentIndex: fields[3] as int,
      updatedAt: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, PlaybackQueue obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.videoIds)
      ..writeByte(3)
      ..write(obj.currentIndex)
      ..writeByte(4)
      ..write(obj.updatedAt);
  }
}
