// lib/screens/my_profile_screen.dart
import 'package:flutter/material.dart';
import '/main.dart'; // Ganti 'kede_app' dengan nama proyek Anda
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kTextColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Profile',
          style: TextStyle(color: kTextColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Gambar Profil
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: const DecorationImage(
                  // Pastikan file ini ada di assets/images/
                  image: AssetImage('assets/images/profile_picture.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Nama dan Pekerjaan
            const Text(
              'Richard Brownlee',
              style: TextStyle(
                color: kTextColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Engineer',
              style: TextStyle(color: kTextLightColor, fontSize: 16),
            ),
            const SizedBox(height: 24),
            // Deskripsi
            const Text(
              'Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kTextLightColor,
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            // Daftar Info
            _buildProfileInfoRow('Full Name', 'Richard Brownlee'),
            _buildProfileInfoRow('User Name', 'RichBrown'),
            _buildProfileInfoRow('Phone', '(+91) 123 456 7890'),
            _buildProfileInfoRow('Email Address', 'info@example.com'),
            _buildProfileInfoRow('Shipping Address', 'Marmora Road City'),
            _buildProfileInfoRow('Total Order', '05', showDivider: false),
          ],
        ),
      ),
    );
  }

  // Widget helper untuk baris info
  Widget _buildProfileInfoRow(String title, String value, {bool showDivider = true}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: kTextLightColor,
                  fontSize: 16,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: kTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: Colors.black12),
      ],
    );
  }
}