import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../data/models/user.dart';

class SessionService extends GetxService {
  final _box = GetStorage();
  final user = Rx<UserModel?>(null);

  String? get token => _box.read<String>('token');
  bool get isLoggedIn => (token ?? '').isNotEmpty;

  Future<void> saveToken(String token) async {
    await _box.write('token', token);
  }

  Future<void> clear() async {
    await _box.remove('token');
    user.value = null;
  }
}