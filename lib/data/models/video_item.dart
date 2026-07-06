import 'package:hive/hive.dart';

class VideoItem extends HiveObject {
  VideoItem({
    required this.id,
    required this.connectionId,
    required this.shareName,
    required this.path,
    required this.name,
    required this.size,
    this.modifiedAt,
    this.duration,
    this.width,
    this.height,
    this.scannedAt,
  });

  String id;
  String connectionId;
  String shareName;
  String path;
  String name;
  int size;
  DateTime? modifiedAt;
  Duration? duration;
  int? width;
  int? height;
  DateTime? scannedAt;
}

class VideoItemAdapter extends TypeAdapter<VideoItem> {
  @override
  final int typeId = 2;

  @override
  VideoItem read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final length = reader.readByte();
    for (var i = 0; i < length; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return VideoItem(
      id: fields[0] as String,
      connectionId: fields[1] as String,
      shareName: fields[2] as String,
      path: fields[3] as String,
      name: fields[4] as String,
      size: fields[5] as int,
      modifiedAt: fields[6] as DateTime?,
      duration: fields[7] == null
          ? null
          : Duration(milliseconds: fields[7] as int),
      width: fields[8] as int?,
      height: fields[9] as int?,
      scannedAt: fields[10] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, VideoItem obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.connectionId)
      ..writeByte(2)
      ..write(obj.shareName)
      ..writeByte(3)
      ..write(obj.path)
      ..writeByte(4)
      ..write(obj.name)
      ..writeByte(5)
      ..write(obj.size)
      ..writeByte(6)
      ..write(obj.modifiedAt)
      ..writeByte(7)
      ..write(obj.duration?.inMilliseconds)
      ..writeByte(8)
      ..write(obj.width)
      ..writeByte(9)
      ..write(obj.height)
      ..writeByte(10)
      ..write(obj.scannedAt);
  }
}
