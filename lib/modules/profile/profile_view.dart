import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../app/controllers/auth_controller.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool isEditMode = false;
  final Map<String, TextEditingController> _controllers = {};
  String? selectedGender;

  @override
  void initState() {
    super.initState();
    final user = Get.find<AuthController>().user.value;
    if (user != null) {
      _controllers['full_name'] = TextEditingController(text: user.fullName);
      _controllers['username'] = TextEditingController(text: user.username);
      _controllers['phone_number'] = TextEditingController(
        text: user.phoneNumber ?? '',
      );
      _controllers['birth_date'] = TextEditingController(
        text: user.birthDate ?? '',
      );
      selectedGender = user.gender ?? 'male';
      _controllers['country'] = TextEditingController(text: user.country ?? '');
      _controllers['city'] = TextEditingController(text: user.city ?? '');
      _controllers['address'] = TextEditingController(text: user.address ?? '');
    }
  }

  void _showPhotoOptions(BuildContext context, AuthController c) {
    final u = c.user.value;
    final isDefault =
        u?.profilePicture?.contains('default_profile.png') ?? true;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      backgroundColor: const Color(0xFF141218),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image, color: Colors.white),
              title: Text(
                isDefault ? 'Tambahkan Foto Profil' : 'Ubah Foto Profil',
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () async {
                Get.back();
                await c.uploadProfilePicture();
                setState(() {});
              },
            ),
            if (!isDefault)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.redAccent),
                title: const Text(
                  'Hapus Foto Profil',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () async {
                  Get.back();
                  await c.deleteProfilePicture();
                  setState(() {});
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectedBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 17)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) {
      setState(() {
        _controllers['birth_date']!.text = DateFormat(
          'dd-MM-yyyy',
        ).format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AuthController>();
    final u = c.user.value;

    if (u == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(
            icon: Icon(isEditMode ? Icons.close : Icons.edit),
            onPressed: () => setState(() => isEditMode = !isEditMode),
          ),
          IconButton(onPressed: c.logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => _showPhotoOptions(context, c),
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(u.profilePicture),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  u.fullName,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                Text(
                  '@${u.username}',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),

          _buildEditableTile('Nama Lengkap', 'full_name'),
          _buildEditableTile('Username', 'username'),
          _buildEditableTile('No. HP', 'phone_number'),

          //Tanggal lahir make datepicker
          isEditMode
              ? TextField(
                  controller: _controllers['birth_date'],
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Lahir',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: _selectedBirthDate,
                    ),
                    filled: true,
                    fillColor: Colors.white10,
                    border: const OutlineInputBorder(),
                  ),
                  style: const TextStyle(color: Colors.white),
                )
              : ListTile(
                  title: const Text('Tanggal Lahir'),
                  subtitle: Text(
                    _controllers['birth_date']!.text.isEmpty
                        ? '-'
                        : _controllers['birth_date']!.text,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

          isEditMode
              ? DropdownButtonFormField<String>(
                  value: selectedGender,
                  dropdownColor: const Color(0xFF1E1C24),
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Laki-laki')),
                    DropdownMenuItem(value: 'female', child: Text('Perempuan')),
                    DropdownMenuItem(value: 'other', child: Text('Lainnya')),
                  ],
                  onChanged: (v) => setState(() => selectedGender = v),
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                )
              : ListTile(
                  title: const Text('Gender'),
                  subtitle: Text(
                    selectedGender ?? '-',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

          _buildEditableTile('Negara', 'country'),
          _buildEditableTile('Kota', 'city'),
          _buildEditableTile('Alamat', 'address'),

          const SizedBox(height: 20),
          if (isEditMode)
            ElevatedButton.icon(
              onPressed: () async {
                final dataText = _controllers['birth_date']?.text.trim();
                DateTime? parsedDate;
                if (dataText != null && dataText.isNotEmpty) {
                  parsedDate = DateFormat('dd-MM-yyyy').parse(dataText);
                }

                final data = {
                  'full_name': _controllers['full_name']?.text.trim(),
                  'username': _controllers['username']?.text.trim(),
                  'phone_number': _controllers['phone_number']?.text.trim(),
                  'birth_date': parsedDate != null
                      ? DateFormat('yyyy-MM-dd').format(parsedDate)
                      : null,
                  'gender': _controllers['gender']?.text.trim().toLowerCase(),
                  'country': _controllers['country']?.text.trim(),
                  'city': _controllers['city']?.text.trim(),
                  'address': _controllers['address']?.text.trim(),
                };

                data.removeWhere((key, value) => value == null || value == '');

                try {
                  await c.updateProfile(data);
                  setState(() => isEditMode = false);
                } catch (_) {
                  final u = c.user.value;
                  if (u != null) {
                    setState(() {
                      _controllers['full_name']?.text = u.fullName;
                      _controllers['username']?.text = u.username;
                      _controllers['phone_number']?.text = u.phoneNumber ?? '';
                      _controllers['birth_date']?.text = u.birthDate ?? '';
                      selectedGender = u.gender ?? 'male';
                      _controllers['country']?.text = u.country ?? '';
                      _controllers['city']?.text = u.city ?? '';
                      _controllers['address']?.text = u.address ?? '';
                      isEditMode = false;
                    });
                  }
                }
              },
              icon: const Icon(Icons.save),
              label: const Text('Simpan Perubahan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

          const Divider(),
          SwitchListTile(
            value: u.isPremium,
            onChanged: null,
            title: const Text('Premium'),
            subtitle: Text(
              u.subscriptionUntil == null
                  ? '-'
                  : 'Hingga ${u.subscriptionUntilFormatted}',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableTile(String label, String key) {
    final controller = _controllers[key]!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: isEditMode
          ? TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white10,
              ),
              style: const TextStyle(color: Colors.white),
            )
          : ListTile(
              title: Text(label),
              subtitle: Text(
                controller.text.isEmpty ? '-' : controller.text,
                style: const TextStyle(color: Colors.white),
              ),
            ),
    );
  }
}
