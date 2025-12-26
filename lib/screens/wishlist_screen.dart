import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../main.dart'; // kPrimaryColor
import 'product_detail_screen.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<Product> _wishlistProducts = [];

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  void _loadWishlist() async {
    setState(() => _isLoading = true);
    try {
      final data = await _apiService.fetchWishlist();
      // data wishlist dari API strukturnya: { id: 1, product: {...} }
      // Kita ambil object product-nya saja
      setState(() {
        _wishlistProducts = data.map((item) => Product.fromJson(item['product'])).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print(e);
    }
  }

  void _removeFromWishlist(int productId) async {
    await _apiService.toggleWishlist(productId);
    _loadWishlist(); // Refresh
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Wishlist', style: TextStyle(color: Colors.black)), backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.black)),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : _wishlistProducts.isEmpty
            ? const Center(child: Text('Wishlist is empty'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _wishlistProducts.length,
                itemBuilder: (context, index) {
                  final product = _wishlistProducts[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      leading: Image.network(product.imagePath, width: 60, height: 60, fit: BoxFit.cover),
                      title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('\$${product.price}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeFromWishlist(product.id!),
                      ),
                      onTap: () {
                         Navigator.push(context, MaterialPageRoute(builder: (c) => ProductDetailScreen(product: product)));
                      },
                    ),
                  );
                },
              ),
    );
  }
}