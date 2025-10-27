import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../data/providers/auth_provider.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthProvider());
    Get.lazyPut(() => AuthController(Get.find()));
  }
}