class Validators {
  static String? required(String? v, {String field = 'Field'}) {
    if (v == null || v.trim().isEmpty) return '$field Wajib diisi';
    return null;
  }
  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^.+@.+\..+$').hasMatch(v.trim());
    if (!ok) return 'Format email tidak valid';
    return null;
  }
  static String? min(String? v, int n, {String field = 'Field'}) {
    if (v == null || v.length < n) return '$field minimal $n karakter';
    return null;
  }
}