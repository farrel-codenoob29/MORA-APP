import 'package:intl/intl.dart';

class UserModel {
  final int id;
  final String fullName;
  final String username;
  final String email;
  final String? phoneNumber;
  final String? birthDate;
  final String? gender;
  final String? country;
  final String? city;
  final String? address;
  final bool isPremium;
  final DateTime? subscriptionUntil;
  final String profilePicture;

  UserModel({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    this.phoneNumber,
    this.birthDate,
    this.gender,
    this.country,
    this.city,
    this.address,
    required this.isPremium,
    this.subscriptionUntil,
    required this.profilePicture,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j['id'] as int,
    fullName: j['full_name'] ?? '',
    username: j['username'] ?? '',
    email: j['email'] ?? '',
    phoneNumber: j['phone_number'],
    birthDate: j['birth_date'],
    gender: j['gender'],
    country: j['country'],
    city: j['city'],
    address: j['address'],
    isPremium: (j['is_premium'] ?? false) == true,
    subscriptionUntil: j['subscription_until'] != null
        ? DateTime.parse(j['subscription_until'])
        : null,
    profilePicture: j['profile_picture'] != null
        ? 'http://127.0.0.1:8000/api/image/${j['profile_picture']}'
        : 'http://127.0.0.1:8000/api/image/images/default_profile.png',
  );

  String get subscriptionUntilFormatted {
    if (subscriptionUntil == null) return '-';
    final locale = 'id_ID';
    return DateFormat('d MMMM yyyy', locale).format(subscriptionUntil!);
  }
}


