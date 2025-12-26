// lib/screens/category_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../main.dart';
import '../models/category.dart';
import '../services/api_service.dart'; // Import API Service
import 'category_detail_screen.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  // 1. Gunakan API Service
  final ApiService _apiService = ApiService();
  late Future<List<Category>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    // 2. Ambil data dari Laravel saat layar dibuka
    _categoriesFuture = _apiService.fetchCategories();
  }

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
          'Categories',
          style: TextStyle(color: kTextColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
      ),
      // 3. Gunakan FutureBuilder untuk menunggu data API
      body: FutureBuilder<List<Category>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No categories found.'));
          }

          final categories = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(20.0),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return _buildCategoryCard(context, categories[index]);
            },
            separatorBuilder: (context, index) => const SizedBox(height: 16),
          );
        },
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, Category category) {
    // Cek apakah icon berupa SVG asset atau URL Network
    bool isSvg = category.iconPath.toLowerCase().endsWith('.svg');
    bool isNetwork = category.iconPath.startsWith('http');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CategoryDetailScreen(
              categoryId: category.id!, // 4. SOLUSI ERROR: Kirim ID Kategori
              categoryName: category.name,
              iconPath: category.iconPath,
              itemCount: category.itemCount,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20.0),
        height: 110,
        decoration: BoxDecoration(
          color: kPrimaryColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // --- BACKGROUND ICON ART ---
            // Hanya tampilkan efek background jika itu SVG Asset (agar tidak crash/aneh)
            if (isSvg && !isNetwork)
              Positioned(
                left: -20,
                bottom: -40,
                child: SvgPicture.asset(
                  category.iconPath,
                  width: 120,
                  height: 120,
                  // ignore: deprecated_member_use
                  colorFilter: ColorFilter.mode(
                    Colors.white.withOpacity(0.1), // Warning opacity diabaikan dulu
                    BlendMode.srcIn,
                  ),
                ),
              ),

            // --- CONTENT UTAMA ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${category.itemCount} Items',
                      style: TextStyle(
                        // ignore: deprecated_member_use
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                
                // --- ICON KANAN ---
                _buildIcon(category.iconPath),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper agar aman membaca SVG vs PNG/URL
  Widget _buildIcon(String path) {
    bool isNetwork = path.startsWith('http');
    bool isSvg = path.toLowerCase().endsWith('.svg');

    if (isNetwork) {
      if (isSvg) {
        return SvgPicture.network(
          path,
          width: 50,
          height: 50,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        );
      } else {
        // Jika PNG dari Internet
        return Image.network(
          path,
          width: 50,
          height: 50,
          fit: BoxFit.contain,
        );
      }
    } else {
      if (isSvg) {
        return SvgPicture.asset(
          path,
          width: 50,
          height: 50,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        );
      } else {
        return Image.asset(
          path,
          width: 50,
          height: 50,
          fit: BoxFit.contain,
        );
      }
    }
  }
}