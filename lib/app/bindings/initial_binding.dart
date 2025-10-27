import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../services/session_service.dart';
import '../data/providers/api_client.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.putAsync(() async {
      await GetStorage.init();
      return GetStorage();
    });

    final api = ApiClient();
    api.init();

    Get.put(SessionService());
  }
}