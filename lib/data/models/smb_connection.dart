import 'package:hive/hive.dart';

class SmbConnection extends HiveObject {
  SmbConnection({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.shareName,
    required this.folderPath,
    required this.anonymous,
    this.username,
    this.passwordRef,
    this.domain,
    this.lastConnectedAt,
    this.lastScanAt,
  });

  String id;
  String name;
  String host;
  int port;
  String shareName;
  String folderPath;
  bool anonymous;
  String? username;
  String? passwordRef;
  String? domain;
  DateTime? lastConnectedAt;
  DateTime? lastScanAt;

  SmbConnection copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? shareName,
    String? folderPath,
    bool? anonymous,
    String? username,
    String? passwordRef,
    String? domain,
    DateTime? lastConnectedAt,
    DateTime? lastScanAt,
  }) {
    return SmbConnection(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      shareName: shareName ?? this.shareName,
      folderPath: folderPath ?? this.folderPath,
      anonymous: anonymous ?? this.anonymous,
      username: username ?? this.username,
      passwordRef: passwordRef ?? this.passwordRef,
      domain: domain ?? this.domain,
      lastConnectedAt: lastConnectedAt ?? this.lastConnectedAt,
      lastScanAt: lastScanAt ?? this.lastScanAt,
    );
  }
}

class SmbConnectionAdapter extends TypeAdapter<SmbConnection> {
  @override
  final int typeId = 1;

  @override
  SmbConnection read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final length = reader.readByte();
    for (var i = 0; i < length; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return SmbConnection(
      id: fields[0] as String,
      name: fields[1] as String,
      host: fields[2] as String,
      port: fields[3] as int,
      shareName: fields[4] as String,
      folderPath: fields[5] as String,
      anonymous: fields[6] as bool,
      username: fields[7] as String?,
      passwordRef: fields[8] as String?,
      domain: fields[9] as String?,
      lastConnectedAt: fields[10] as DateTime?,
      lastScanAt: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, SmbConnection obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.host)
      ..writeByte(3)
      ..write(obj.port)
      ..writeByte(4)
      ..write(obj.shareName)
      ..writeByte(5)
      ..write(obj.folderPath)
      ..writeByte(6)
      ..write(obj.anonymous)
      ..writeByte(7)
      ..write(obj.username)
      ..writeByte(8)
      ..write(obj.passwordRef)
      ..writeByte(9)
      ..write(obj.domain)
      ..writeByte(10)
      ..write(obj.lastConnectedAt)
      ..writeByte(11)
      ..write(obj.lastScanAt);
  }
}
