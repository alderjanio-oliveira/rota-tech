import 'package:app_tracking/core/config/storage_keys.dart';
import 'package:get_storage/get_storage.dart';

class NoticationConfigService {
  final _box = GetStorage();

  Map<String, dynamic>? getNotificationConfig() {
    final res = _box.read(StorageKeys.notificationConfig);
    return res;
  }

  void saveNotificationConfig(config) {
    _box.write(StorageKeys.notificationConfig, config);
  }
}
