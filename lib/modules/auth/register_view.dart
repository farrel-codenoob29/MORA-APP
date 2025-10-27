import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/controllers/auth_controller.dart';
import '../../core/utils/validators.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _birthDate = TextEditingController();
  String? _gender; // male, female, other
  final _country = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();

  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _fullName,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                  validator: (v) => Validators.required(v, field: 'Nama lengkap'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _username,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: (v) => Validators.required(v, field: 'Username'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  decoration: const InputDecoration(labelText: 'No.HP (opsional)'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _password,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        suffixIcon: IconButton(
                          icon: Icon(_obscure1 ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => _obscure1 = !_obscure1),
                        ),
                      ),
                      obscureText: _obscure1,
                      validator: (v) => Validators.min(v, 6, field: 'Password'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child:TextFormField(
                      controller: _confirm,
                      decoration: InputDecoration(
                        labelText: 'Konfirmasi',
                        suffixIcon: IconButton(
                          icon: Icon(_obscure2 ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => _obscure2 = !_obscure2),
                        ),
                      ),
                      obscureText: _obscure2,
                      validator: (v) => Validators.min(v, 6, field: 'Konfirmasi password'),
                    ),
                  ),
                ]),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () async {
                    FocusScope.of(context).unfocus();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                      helpText: 'Pilih tanggal lahir',
                      locale: const Locale('id', 'ID'),
                    );
                    if (picked != null) {
                      _birthDate.text = picked.toIso8601String().split('T').first;
                      setState(() {});
                    }
                  },
                  child: AbsorbPointer(
                    child: TextFormField(
                      controller: _birthDate,
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Lahir',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _gender,
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Laki-laki')),
                    DropdownMenuItem(value: 'female', child: Text('Perempuan')),
                    DropdownMenuItem(value: 'other', child: Text('Lain-lain')),
                  ],
                  decoration: const InputDecoration(labelText: 'Gender (opsional)'),
                  onChanged: (v) => setState(() => _gender = v),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _country,
                  decoration: const InputDecoration(labelText: 'Negara (opsional)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _city,
                  decoration: const InputDecoration(labelText: 'Kota (opsional)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  decoration: const InputDecoration(labelText: 'Alamat (opsional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                Obx(() => FilledButton(
                  onPressed: c.isLoading.value ? null : () {
                    if (_formKey.currentState?.validate() == true) {
                      final data = {
                        'full_name': _fullName.text.trim(),
                        'username': _username.text.trim(),
                        'email': _email.text.trim(),
                        'phone_number': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
                        'password': _password.text,
                        'password_confirmation': _confirm.text,
                        'birth_date': _birthDate.text.trim().isEmpty ? null : _birthDate.text.trim(),
                        'gender': _gender,
                        'country': _country.text.trim().isEmpty ? null : _country.text.trim(),
                        'city': _city.text.trim().isEmpty ? null : _city.text.trim(),
                        'address': _address.text.trim().isEmpty ? null : _address.text.trim(),
                      };
                      c.register(data);
                    }
                  },
                  child: c.isLoading.value ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Daftar'),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}