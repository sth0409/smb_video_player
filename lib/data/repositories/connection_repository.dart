import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../hive/hive_boxes.dart';
import '../models/smb_connection.dart';

class ConnectionRepository {
  ValueListenable get listenable => HiveBoxes.connectionBox.listenable();

  List<SmbConnection> all() =>
      HiveBoxes.connectionBox.values.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  SmbConnection? get(String id) => HiveBoxes.connectionBox.get(id);

  Future<void> save(SmbConnection connection) {
    return HiveBoxes.connectionBox.put(connection.id, connection);
  }

  Future<void> delete(String id) {
    return HiveBoxes.connectionBox.delete(id);
  }
}
