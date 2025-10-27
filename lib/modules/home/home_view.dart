import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/controllers/auth_controller.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool _isProfileMenuOpen = false;
  bool _isMoreMenuOpen = false;

  @override
  void initState() {
    super.initState();
    Get.find<AuthController>().fetchMe();
  }

  void _closeAllMenus() {
    setState(() {
      _isProfileMenuOpen = false;
      _isMoreMenuOpen = false;
    }); 
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeAllMenus,
        child: Obx(() {
          final u = c.user.value;
          if (u == null) {
            return const Center(child: CircularProgressIndicator());
          }

        return SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 60,
                left: 16,
                right: 16,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person, size: 30, color: Colors.black54),
                          const SizedBox(width: 10),
                          Text(
                            '"Hello, ${u.username}"',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ClipPath(
                      clipper: TriangleClipper(),
                      child: Container(
                        width: 20,
                        height: 10,
                        color: Colors.grey[300],
                      ),
                    ),
                  ],
                ),
              ),

              // profile button
              Positioned(
                top: 35,
                left: 25,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isProfileMenuOpen = !_isProfileMenuOpen;
                      _isMoreMenuOpen = false;
                    });
                  },
                  child: CircleAvatar(
                    radius: 26,
                    backgroundImage: NetworkImage(u.profilePicture),
                  ),
                ),
              ),

              // profile dropdown
              if (_isProfileMenuOpen)
                Positioned(
                  top: 80,
                  left: 25,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _dropdownItem(Icons.person, 'Profil Settings', () {
                          Get.toNamed('/profile');
                          setState(() => _isProfileMenuOpen = false);
                        }),
                        _dropdownItem(Icons.settings, 'Settings', () {}),
                        _dropdownItem(Icons.star, 'Premium', () {}),
                      ],
                    ),
                  ),
                ),

              // Bottom navbar
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildBottomNavbar(context),
              ),

              // lain lain
              if (_isMoreMenuOpen)
                Positioned(
                  bottom: 100,
                  right: 25,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          // ignore: deprecated_member_use
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _dropdownItem(Icons.list_alt, 'Management Habit', () {}),
                        _dropdownItem(Icons.label, 'Management Tags', () {}),
                        _dropdownItem(Icons.bar_chart, 'My Statistic', () {}),
                        _dropdownItem(Icons.workspace_premium, 'Premium', () {}),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _buildBottomNavbar(context),
                ),
            ],
          ),
        );
      }),
    ));
  }

  Widget _buildBottomNavbar(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navButton(Icons.home, 'Home', () {}),
          _navButton(Icons.emoji_events, 'Achievement', () {}),
          _centerAddButton(),
          _navButton(Icons.favorite, 'Habit Tracker', () {}),
          _navButton(Icons.more_horiz, 'Lain-lain', () {
            setState(() {
              _isMoreMenuOpen = !_isMoreMenuOpen;
              _isProfileMenuOpen = false;
            });
          }),
        ],
      ),
    );
  }
}

Widget _navButton(IconData icon, String label, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 26, color: Colors.black87),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    ),
  );
}

Widget _centerAddButton() {
  return GestureDetector(
    onTap: () => Get.snackbar('Tambah Jurnal', 'Fitur ini coming soon'),
    child: Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[700],
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Icon(Icons.add, color: Colors.white, size: 32),
      ),
    ),
  );
}

Widget _dropdownItem(IconData icon, String label, VoidCallback onTap) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.black),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    ),
  );
}

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(TriangleClipper oldClipper) => false;
}
