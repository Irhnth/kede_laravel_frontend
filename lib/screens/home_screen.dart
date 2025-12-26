// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../models/category.dart';
import '../models/product.dart';
import 'category_list_screen.dart';
import 'category_detail_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart'; // PENTING: Import Profile Screen

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  
  late Future<List<Product>> _productsFuture;
  late Future<List<Category>> _categoriesFuture;
  String _userName = 'User'; 

  @override
  void initState() {
    super.initState();
    _productsFuture = _apiService.fetchProducts();
    _categoriesFuture = _apiService.fetchCategories();
    _loadUserName();
  }

  // Fungsi memuat nama user dari Shared Preferences
  void _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'Guest';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(), // Header dengan fitur klik profil
              const SizedBox(height: 24),
              _buildRecipeCard(),
              const SizedBox(height: 32),
              
              _buildSectionHeader(
                title: 'Categories',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CategoryListScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildCategoryList(context),
              
              const SizedBox(height: 32),

              _buildSectionHeader(
                title: 'Trending Deals', 
                onPressed: () {
                   // Bisa diarahkan ke halaman All Products
                   Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CategoryDetailScreen(
                        categoryId: 0, 
                        categoryName: 'All Products', 
                        iconPath: 'assets/icons/grapes.svg', 
                        itemCount: 0, 
                      ),
                    ),
                  );
                }
              ),
              const SizedBox(height: 16),
              _buildTrendingList(context), 
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // --- 1. GESTURE DETECTOR UNTUK MASUK KE PROFIL ---
        GestureDetector(
          onTap: () async {
            // Navigasi ke halaman Profile
            await Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const ProfileScreen())
            );
            // Saat kembali, refresh nama (jika user mengedit profil)
            _loadUserName();
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good Morning',
                  style: TextStyle(color: kTextLightColor, fontSize: 16)),
              Text(_userName, 
                  style: TextStyle(
                      color: kTextColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_outlined,
              color: kTextColor, size: 28),
        ),
      ],
    );
  }

  Widget _buildRecipeCard() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage('assets/images/recipe_banner.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.black.withOpacity(0.6), Colors.transparent],
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recomended Recipe\nToday',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      {required String title, required VoidCallback onPressed}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(
                color: kTextColor, fontSize: 20, fontWeight: FontWeight.bold)),
        IconButton(
          onPressed: onPressed,
          icon: const Icon(Icons.arrow_forward, color: kPrimaryColor),
        ),
      ],
    );
  }

  Widget _buildCategoryList(BuildContext context) {
    return FutureBuilder<List<Category>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No categories found.');
        }

        final categories = snapshot.data!;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((category) {
              return _buildCategoryItem(
                context, 
                category.id!, // ID Kategori dikirim
                category.name, 
                category.iconPath,
                category.itemCount
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildCategoryItem(BuildContext context, int id, String name, String iconPath, int itemCount) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: GestureDetector(
        onTap: () {
          // Navigasi ke Detail Kategori membawa ID
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CategoryDetailScreen(
                categoryId: id, 
                categoryName: name,
                iconPath: iconPath,
                itemCount: itemCount,
              ),
            ),
          );
        },
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: kPrimaryColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: _buildIcon(iconPath),
          ),
        ),
      ),
    );
  }

  // Helper untuk Icon (Support SVG & Network Image)
  Widget _buildIcon(String path) {
    bool isNetwork = path.startsWith('http');
    bool isSvg = path.toLowerCase().endsWith('.svg');

    if (isNetwork) {
      if (isSvg) {
        return SvgPicture.network(
          path,
          height: 40,
          width: 40,
          colorFilter: const ColorFilter.mode(kPrimaryColor, BlendMode.srcIn),
          placeholderBuilder: (context) => const Padding(
            padding: EdgeInsets.all(10.0),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      } else {
        return Image.network(
          path,
          height: 40,
          width: 40,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.broken_image, color: Colors.grey),
        );
      }
    } else {
      if (isSvg) {
        return SvgPicture.asset(
          path,
          height: 40,
          width: 40,
          colorFilter: const ColorFilter.mode(kPrimaryColor, BlendMode.srcIn),
        );
      } else {
        return Image.asset(
          path,
          height: 40,
          width: 40,
          fit: BoxFit.contain,
        );
      }
    }
  }

  Widget _buildTrendingList(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 200, 
            child: Center(child: CircularProgressIndicator())
          );
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No trending products.'));
        }

        final products = snapshot.data!;

        return Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: products.map((product) {
                  return _buildProductItem(context, product);
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Tombol Load More -> Buka semua produk
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryDetailScreen(
                      categoryId: 0, // 0 = Semua Produk
                      categoryName: 'All Products', 
                      iconPath: 'assets/icons/grapes.svg', 
                      itemCount: products.length, 
                    ),
                  ),
                );
              },
              child: const Text('LOAD MORE'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductItem(BuildContext context, Product product) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(product: product),
            ),
          );
        },
        child: SizedBox(
          width: 150,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: product.imagePath.startsWith('http')
                        ? NetworkImage(product.imagePath)
                        : AssetImage(product.imagePath) as ImageProvider,
                    fit: BoxFit.cover,
                    onError: (exception, stackTrace) {},
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Icon(
                      product.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: product.isFavorite ? Colors.red : Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                style: const TextStyle(
                  color: kTextColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '\$${product.price}',
                style: const TextStyle(
                  color: kTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}