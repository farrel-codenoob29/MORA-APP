import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../services/session_service.dart';

class AuthGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final session = Get.find<SessionService>();
    if (!session.isLoggedIn) {
      return const RouteSettings(name: '/login');
    }
    return null;
  }
}
